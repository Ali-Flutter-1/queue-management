import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:queue_domain/entities.dart' as d;
import 'package:queue_domain/schedule.dart' as d;
import 'package:queue_domain/ticket_status.dart' as d;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Server "now" (UTC). Tests replace it; nothing else may call DateTime.now.
DateTime Function() serverClock = () => DateTime.now().toUtc();

/// Error for clients; [code] is an AppErrorCode wire value.
AppException fail(String code, [String? message]) => AppException(code: code, message: message);

// ------------------------------------------------------------ branch time

/// Branch wall-clock time for [utc], as a local-typed DateTime with the same
/// fields, which is what queue_domain's schedule and slot rules expect
/// (ADR-012). Run servers with TZ=UTC so local-typed values have no DST gaps.
DateTime toWall(Branch b, DateTime utc) {
  final l = utc.toUtc().add(Duration(minutes: b.utcOffsetMinutes));
  return DateTime(l.year, l.month, l.day, l.hour, l.minute, l.second, l.millisecond);
}

/// The UTC instant of branch wall-clock time [wall].
DateTime toInstant(Branch b, DateTime wall) =>
    DateTime.utc(wall.year, wall.month, wall.day, wall.hour, wall.minute, wall.second, wall.millisecond)
        .subtract(Duration(minutes: b.utcOffsetMinutes));

/// Branch-local calendar date, as UTC midnight (ticket.serviceDate).
DateTime localDateOf(Branch b, DateTime utcNow) {
  final l = utcNow.toUtc().add(Duration(minutes: b.utcOffsetMinutes));
  return DateTime.utc(l.year, l.month, l.day);
}

d.BranchSchedule scheduleOf(Branch b) =>
    b.scheduleJson == null ? d.BranchSchedule.defaultHours() : d.decodeSchedule(b.scheduleJson!);

Set<d.BusinessModule> modulesOf(Business b) {
  final type = d.BusinessType.values.where((t) => t.name == b.type).firstOrNull ?? d.BusinessType.other;
  final stored = b.modules;
  if (stored == null) return d.defaultModulesFor(type);
  return {for (final m in stored) ?d.BusinessModule.values.where((x) => x.name == m).firstOrNull};
}

bool hasModule(Business b, d.BusinessModule m) => modulesOf(b).contains(m);

final activeStatuses = {
  for (final s in d.TicketStatus.values)
    if (s.isActive) s.wire,
};

final terminalStatuses = {
  for (final s in d.TicketStatus.values)
    if (s.isTerminal) s.wire,
};

// ------------------------------------------------------------- who is it

/// The signed-in person, or FORBIDDEN.
Future<AppUser> currentUser(Session s, {Transaction? tx}) async {
  final auth = s.authenticated;
  if (auth == null) throw fail('FORBIDDEN');
  final id = UuidValue.fromString(auth.userIdentifier);
  final u = await AppUser.db.findFirstRow(s, where: (t) => t.authUserId.equals(id), transaction: tx);
  if (u == null) throw fail('FORBIDDEN');
  return u;
}

/// Staff (any role) of [businessId], or FORBIDDEN. Tenant check for every
/// staff operation (AGENTS.md rule 6). With [branchId], staff limited to
/// another branch are refused too.
Future<Membership> requireStaffAt(Session s, AppUser u, int businessId, {int? branchId, Transaction? tx}) async {
  final m = await Membership.db.findFirstRow(
    s,
    where: (t) => t.userId.equals(u.id!) & t.businessId.equals(businessId),
    transaction: tx,
  );
  if (m == null || (branchId != null && m.branchId != null && m.branchId != branchId)) throw fail('FORBIDDEN');
  return m;
}

Future<Membership> requireAdminAt(Session s, AppUser u, int businessId, {Transaction? tx}) async {
  final m = await requireStaffAt(s, u, businessId, tx: tx);
  if (m.role != 'business_admin') throw fail('FORBIDDEN');
  return m;
}

void requirePlatformAdmin(AppUser u) {
  if (!u.isPlatformAdmin) throw fail('FORBIDDEN');
}

// --------------------------------------------------------------- locking

/// Serialises everything that hands out token numbers, calls someone or
/// changes beds at a branch (FLOW.md §5). Must run inside [tx].
Future<void> lockBranch(Session s, Transaction tx, int branchId) async {
  final rows = await s.db.unsafeQuery(
    'SELECT id FROM "branch" WHERE id = @id FOR UPDATE',
    parameters: QueryParameters.named({'id': branchId}),
    transaction: tx,
  );
  if (rows.isEmpty) throw fail('NOT_FOUND');
}

/// FR-12 limits span every branch of a business, so checking them under the
/// branch lock alone lets two joins at two branches both pass. Taken after
/// the branch lock (always in that order, so no deadlock). Must run in [tx].
Future<void> lockBusiness(Session s, Transaction tx, int businessId) async {
  await s.db.unsafeQuery(
    'SELECT id FROM "business" WHERE id = @id FOR UPDATE',
    parameters: QueryParameters.named({'id': businessId}),
    transaction: tx,
  );
}

/// ADR-009: one result per key. A retry returns the first result's id.
Future<int> once(
  Session s,
  Transaction tx, {
  required String key,
  required int? userId,
  required String operation,
  required Future<int> Function() run,
}) async {
  if (key.isEmpty || key.length > 100) throw fail('INVALID_INPUT', 'idempotencyKey');
  final prev = await IdempotencyRecord.db.findFirstRow(s, where: (t) => t.key.equals(key), transaction: tx);
  if (prev != null) {
    if (prev.userId != userId || prev.operation != operation) {
      throw fail('INVALID_INPUT', 'idempotencyKey reused');
    }
    return prev.resultId!;
  }
  final id = await run();
  await IdempotencyRecord.db.insertRow(
    s,
    IdempotencyRecord(key: key, userId: userId, operation: operation, resultId: id, createdAt: serverClock()),
    transaction: tx,
  );
  return id;
}

/// Tell everyone watching [branchId] to refetch. Call after commit.
Future<void> announce(Session s, int branchId) => s.messages.postMessage(
      branchChannel(branchId),
      BranchEvent(branchId: branchId, kind: 'queue_updated', at: serverClock()),
    );

String branchChannel(int branchId) => 'branch:$branchId';

// --------------------------------------------------------------- secrets

final _random = Random.secure();
const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I

String randomCode(int length) =>
    List.generate(length, (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)]).join();


/// The secret every derived code is keyed with (OTP hashes, check-in codes,
/// guest links). Outside development/test a missing pepper is a startup
/// mistake, not something to paper over with a public default.
String serverPepper(Session s) {
  final pepper = s.passwords['otpHashPepper'] ?? s.passwords['serviceSecret'] ?? '';
  if (pepper.isNotEmpty) return pepper;
  final mode = s.serverpod.runMode;
  if (mode == ServerpodRunMode.development || mode == ServerpodRunMode.test) return 'dev';
  throw fail('UNKNOWN', 'otpHashPepper not set');
}

/// Compares secrets in constant time.
bool sameSecret(String a, String b) {
  if (a.length != b.length) return false;
  var diff = 0;
  for (var i = 0; i < a.length; i++) {
    diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
  }
  return diff == 0;
}

/// Today's check-in code for a branch (ADR-024): derived, so nothing to
/// store or rotate; changes every branch-local day.
String checkInCodeFor(Session s, Branch b, DateTime utcNow) {
  final pepper = serverPepper(s);
  final day = localDateOf(b, utcNow).toIso8601String().substring(0, 10);
  final bytes = Hmac(sha256, utf8.encode(pepper)).convert(utf8.encode('checkin:${b.id}:$day')).bytes;
  return [for (var i = 0; i < 6; i++) _codeAlphabet[bytes[i] % _codeAlphabet.length]].join();
}

/// FR-25: the secret in a web guest's ticket link. Derived from the ticket id
/// with the server pepper, so a retried join returns the same link and
/// nothing secret is stored.
String guestSecretFor(Session s, int ticketId) {
  final pepper = serverPepper(s);
  final bytes = Hmac(sha256, utf8.encode(pepper)).convert(utf8.encode('guest:$ticketId')).bytes;
  return [for (var i = 0; i < 24; i++) _codeAlphabet[bytes[i] % _codeAlphabet.length]].join();
}

/// Walk-in / guest phone: digits with optional +, 10–13 long. Null if empty.
String? normalizeGuestPhone(String? phone) {
  if (phone == null) return null;
  final p = phone.replaceAll(RegExp(r'[\s-]'), '');
  if (p.isEmpty) return null;
  if (!RegExp(r'^\+?\d{10,13}$').hasMatch(p)) throw fail('INVALID_INPUT', 'phone');
  // One Pakistani number, one form: +923001234567 / 923001234567 → 03001234567,
  // so the per-phone limit can't be dodged by writing it differently.
  final pk = RegExp(r'^\+?92(3\d{9})$').firstMatch(p);
  return pk != null ? '0${pk.group(1)}' : p;
}

void requireText(String? v, {int max = 120}) {
  if (v == null || v.trim().isEmpty || v.trim().length > max) throw fail('INVALID_INPUT');
}

// ---------------------------------------------------------------- mapping

/// DB row → shared domain entity, so queue_domain rules decide order and ETA.
d.Ticket toDomain(Ticket t) => d.Ticket(
      id: '${t.id}',
      businessId: '${t.businessId}',
      branchId: '${t.branchId}',
      serviceId: '${t.serviceId}',
      kind: t.kind == 'appointment' ? d.TicketKind.appointment : d.TicketKind.queue,
      serviceDate: t.serviceDate,
      tokenNo: t.tokenNo,
      status: d.TicketStatus.fromWire(t.status),
      counterId: t.counterId?.toString(),
      customerId: t.customerId?.toString(),
      walkInName: t.walkInName ?? (t.customerId == null ? '-' : null),
      walkInPhone: t.walkInPhone,
      preferredCounterId: t.preferredCounterId?.toString(),
      etaMinAtJoin: t.etaMinAtJoin,
      etaMaxAtJoin: t.etaMaxAtJoin,
      source: d.TicketSource.values.byName(t.source),
      slotTime: t.slotTime,
      priority: t.priority,
      urgentFlag: t.urgentFlag,
      queueEnteredAt: t.queueEnteredAt,
      checkedInAt: t.checkedInAt,
      calledAt: t.calledAt,
      startedAt: t.startedAt,
      completedAt: t.completedAt,
      cancelledAt: t.cancelledAt,
      heldUntil: t.heldUntil,
    );

/// Staff board name: name, walk-in name, or a masked phone (ADR-013).
String staffDisplayName(Ticket t, AppUser? customer) {
  if (t.walkInName != null) return t.walkInName!;
  if (customer == null) return '';
  final p = customer.phone;
  return customer.name ?? (p.length > 6 ? '${p.substring(0, 4)}•••${p.substring(p.length - 2)}' : p);
}

/// What a client may see of a ticket: no link secret, no message state.
Ticket forClient(Ticket t) => t.copyWith(sentMessageTypes: null, aheadWhenConfirmed: null);

// ------------------------------------------------------------ demo mode

/// Public demo deployment (ADR-051): QUEUE_DEMO_MODE=1 accepts the fixed
/// sign-in code and seeds the demo businesses. Anyone can then sign in as
/// any number, so never turn it on for real customers.
bool get isDemoMode => Platform.environment['QUEUE_DEMO_MODE'] == '1';

// ------------------------------------------------------------ rate limits

/// Tests set this to act as a caller from one address (in-process calls have
/// no HTTP request).
String? testClientIp;

/// The caller's IP address, or null for in-process calls. Behind a proxy or
/// load balancer set QUEUE_TRUST_PROXY=1 so the address comes from the
/// proxy's X-Forwarded-For (its last entry, the one the proxy saw). Never
/// trust that header without a proxy in front: clients could fake it.
String? clientIp(Session s) {
  if (testClientIp != null) return testClientIp;
  final req = s.request;
  if (req == null) return null;
  if (Platform.environment['QUEUE_TRUST_PROXY'] == '1') {
    final forwarded = req.headers.xForwardedFor?.addresses;
    if (forwarded != null && forwarded.isNotEmpty) return forwarded.last.trim();
  }
  return req.connectionInfo.remote.address.toString();
}

/// Counts one hit for [key] in a fixed window and throws RATE_LIMITED past
/// [max]. One atomic upsert, so parallel calls are counted correctly and it
/// works with several server instances (ADR-050).
Future<void> rateLimit(Session s, String key, {required int max, required Duration window}) async {
  final now = serverClock();
  final rows = await s.db.unsafeQuery(
    'INSERT INTO "rate_bucket" ("key", "windowStart", "hits") VALUES (@key, @now, 1) '
    'ON CONFLICT ("key") DO UPDATE SET '
    '"hits" = CASE WHEN "rate_bucket"."windowStart" <= @cutoff THEN 1 ELSE "rate_bucket"."hits" + 1 END, '
    '"windowStart" = CASE WHEN "rate_bucket"."windowStart" <= @cutoff THEN @now ELSE "rate_bucket"."windowStart" END '
    'RETURNING "hits"',
    parameters: QueryParameters.named({'key': key, 'now': now, 'cutoff': now.subtract(window)}),
  );
  final hits = rows.first.first as int;
  if (hits > max) throw fail('RATE_LIMITED');
}

/// Web guest joins: per caller address per hour, and per branch per
/// 10 minutes (a flood from many addresses still can't fill a queue).
const guestJoinsPerIp = 30;
const guestJoinsPerBranch = 120;

/// Limits per caller IP; skipped for in-process calls. Generous, because
/// Pakistani mobile networks put many phones behind one address (CGNAT).
Future<void> rateLimitIp(Session s, String action, {required int max, required Duration window}) async {
  final ip = clientIp(s);
  if (ip == null) return;
  await rateLimit(s, '$action:ip:$ip', max: max, window: window);
}
