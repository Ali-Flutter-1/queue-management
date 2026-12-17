import 'dart:convert';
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


/// Today's check-in code for a branch (ADR-024): derived, so nothing to
/// store or rotate; changes every branch-local day.
String checkInCodeFor(Session s, Branch b, DateTime utcNow) {
  final pepper = s.passwords['otpHashPepper'] ?? 'dev';
  final day = localDateOf(b, utcNow).toIso8601String().substring(0, 10);
  final bytes = Hmac(sha256, utf8.encode(pepper)).convert(utf8.encode('checkin:${b.id}:$day')).bytes;
  return [for (var i = 0; i < 6; i++) _codeAlphabet[bytes[i] % _codeAlphabet.length]].join();
}

/// FR-25: the secret in a web guest's ticket link. Derived from the ticket id
/// with the server pepper, so a retried join returns the same link and
/// nothing secret is stored.
String guestSecretFor(Session s, int ticketId) {
  final pepper = s.passwords['otpHashPepper'] ?? 'dev';
  final bytes = Hmac(sha256, utf8.encode(pepper)).convert(utf8.encode('guest:$ticketId')).bytes;
  return [for (var i = 0; i < 24; i++) _codeAlphabet[bytes[i] % _codeAlphabet.length]].join();
}

/// Walk-in / guest phone: digits with optional +, 10–13 long. Null if empty.
String? normalizeGuestPhone(String? phone) {
  if (phone == null) return null;
  final p = phone.replaceAll(RegExp(r'[\s-]'), '');
  if (p.isEmpty) return null;
  if (!RegExp(r'^\+?\d{10,13}$').hasMatch(p)) throw fail('INVALID_INPUT', 'phone');
  return p;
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
