import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/notifications.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _branch = FakeBackend.demoBranchId;

void main() {
  late FakeBackend backend;
  var n = 0;
  String key() => 'k${n++}';
  var now = DateTime(2026, 11, 25, 12);

  setUp(() {
    now = DateTime(2026, 11, 25, 12);
    backend = FakeBackend(clock: () => now);
  });
  tearDown(() => backend.dispose());

  List<OutboundMessage> to(String ticketId) => backend.outbox.where((m) => m.ticketId == ticketId).toList();

  Future<void> settings({NotifyChannel? channel, int? nearTurnAt}) => backend.actAs(
      fakeStaffPhone,
      () => backend.saveBranchSettings(_branch,
          requireCheckIn: false, noShowMinutes: 10, notifyChannel: channel, nearTurnAt: nearTurnAt, idempotencyKey: key()));

  /// Chair 1 calls, serves and finishes whoever is next.
  Future<void> serveOne() => backend.actAs(fakeStaffPhone, () async {
        final t = await backend.callNext('ctr-1', idempotencyKey: key());
        await backend.act(t.id, TicketAction.start, idempotencyKey: key());
        await backend.act(t.id, TicketAction.complete, idempotencyKey: key());
      });

  test('web guest: confirmed → N ahead → your turn, each once, on WhatsApp', () async {
    await settings(nearTurnAt: 1);
    final g = await backend.joinAsGuest(
        branchId: _branch, serviceId: 'svc-haircut', name: 'Usman', phone: '0311 1111111', idempotencyKey: key());
    expect(to(g.ticket.id).map((m) => m.type), [MessageType.confirmed]);
    final confirmed = to(g.ticket.id).single;
    expect(confirmed.channel, MessageChannel.whatsapp);
    expect(confirmed.to, '03111111111');
    expect(confirmed.tokenLabel, g.ticket.tokenLabel);
    expect(confirmed.peopleAhead, greaterThan(1));

    var guard = 0;
    while ((await backend.guestPosition(g.ticket.id, g.accessToken)).peopleAhead > 1 && guard++ < 10) {
      await serveOne();
    }
    expect(to(g.ticket.id).map((m) => m.type), [MessageType.confirmed, MessageType.nearTurn]);
    expect(to(g.ticket.id).last.peopleAhead, 1);

    while (backend.tickets[g.ticket.id]!.status == TicketStatus.waiting && guard++ < 10) {
      await serveOne();
    }
    final types = to(g.ticket.id).map((m) => m.type).toList();
    expect(types, [MessageType.confirmed, MessageType.nearTurn, MessageType.yourTurn]);
    expect(to(g.ticket.id).last.counterName, 'Chair 1');
  });

  test('joining a short line: just "confirmed", no "N ahead"', () async {
    final g = await backend.joinAsGuest(
        branchId: _branch, serviceId: 'svc-haircut', name: 'A', phone: '03112222222', idempotencyKey: key());
    await serveOne();
    expect(to(g.ticket.id).map((m) => m.type), [MessageType.confirmed]);
  });

  test('app users get push; guests without a phone or with messaging off get nothing', () async {
    await backend.verifyOtp('03001234567', fakeOtpCode);
    final mine = await backend.joinQueue(branchId: _branch, serviceId: 'svc-haircut', idempotencyKey: key());
    expect(to(mine.id).single.channel, MessageChannel.push);
    expect(to(mine.id).single.to, isNull);

    final noPhone =
        await backend.joinAsGuest(branchId: _branch, serviceId: 'svc-haircut', name: 'B', idempotencyKey: key());
    expect(to(noPhone.ticket.id), isEmpty);

    await settings(channel: NotifyChannel.off);
    final off = await backend.joinAsGuest(
        branchId: _branch, serviceId: 'svc-beard', name: 'C', phone: '03113333333', idempotencyKey: key());
    expect(to(off.ticket.id), isEmpty);

    // Turning it on later doesn't send a stale "confirmed".
    await settings(channel: NotifyChannel.sms);
    expect(to(off.ticket.id), isEmpty);
  });

  test('message log: admins only, newest first; nearTurnAt validated', () async {
    await backend.joinAsGuest(
        branchId: _branch, serviceId: 'svc-haircut', name: 'A', phone: '03114444444', idempotencyKey: key());
    await backend.joinAsGuest(
        branchId: _branch, serviceId: 'svc-beard', name: 'B', phone: '03115555555', idempotencyKey: key());
    final from = DateTime(2026, 11, 25), until = DateTime(2026, 11, 26);
    final log = await backend.actAs(fakeStaffPhone, () => backend.messageLog(_branch, from: from, to: until));
    expect(log.map((m) => m.to), ['03115555555', '03114444444']);

    await backend.verifyOtp('03001234567', fakeOtpCode);
    expect(backend.messageLog(_branch, from: from, to: until),
        throwsA(isA<AppFailure>().having((f) => f.code, 'code', AppErrorCode.forbidden)));
    expect(settings(nearTurnAt: 4), throwsA(isA<AppFailure>().having((f) => f.code, 'code', AppErrorCode.invalidInput)));
  });

  test('"delayed" when nobody is served long past the promise, once, with the new estimate', () async {
    final g = await backend.joinAsGuest(
        branchId: _branch, serviceId: 'svc-haircut', name: 'A', phone: '03116666666', idempotencyKey: key());
    now = now.add(const Duration(minutes: 5));
    backend.sweepNoShows();
    expect(to(g.ticket.id).map((m) => m.type), [MessageType.confirmed], reason: 'late, but within the margin');

    now = now.add(const Duration(minutes: 90));
    backend.sweepNoShows();
    backend.sweepNoShows();
    final msgs = to(g.ticket.id);
    expect(msgs.map((m) => m.type), [MessageType.confirmed, MessageType.delayed]);
    expect(msgs.last.estimate, isNotNull);
    expect(msgs.last.channel, MessageChannel.whatsapp);
  });
}
