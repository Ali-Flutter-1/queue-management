import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

Matcher _fails(AppErrorCode code) => throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  var n = 0;
  String key() => 'k${n++}';

  test('pushback: skipped for 5 minutes, keeps place, once only, own ticket', () async {
    var now = DateTime(2026, 11, 25, 12);
    final backend = FakeBackend(clock: () => now);
    addTearDown(backend.dispose);
    await backend.verifyOtp('03001111111', fakeOtpCode);
    // Fade Barbers has 2 seeded walk-ins on ctr-1's services; join behind them.
    final mine = await backend.joinQueue(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-haircut', idempotencyKey: key());

    await backend.actAs('03002222222', () async {
      await expectLater(backend.pushBack(mine.id, idempotencyKey: key()), _fails(AppErrorCode.forbidden));
    });

    final k = key();
    final held = await backend.pushBack(mine.id, idempotencyKey: k);
    expect(held.heldUntil, now.add(const Duration(minutes: 5)));
    expect((await backend.pushBack(mine.id, idempotencyKey: k)).heldUntil, held.heldUntil, reason: 'retry');
    await expectLater(backend.pushBack(mine.id, idempotencyKey: key()), _fails(AppErrorCode.invalidTransition));
    expect((await backend.position(mine.id)).estimate.minMinutes, greaterThanOrEqualTo(5));

    // Staff call everyone else first; with only the held ticket left, nothing to call.
    await backend.actAs(fakeStaffPhone, () async {
      while (true) {
        try {
          final t = await backend.callNext('ctr-1', idempotencyKey: key());
          expect(t.id, isNot(mine.id));
          await backend.act(t.id, TicketAction.start, idempotencyKey: key());
          await backend.act(t.id, TicketAction.complete, idempotencyKey: key());
        } on AppFailure catch (e) {
          expect(e.code, AppErrorCode.queueEmpty);
          break;
        }
      }
    });
    expect(backend.tickets[mine.id]!.status, TicketStatus.waiting);

    // Hold over: called next.
    now = now.add(const Duration(minutes: 6));
    backend.sweepNoShows();
    await backend.actAs(fakeStaffPhone, () async {
      expect((await backend.callNext('ctr-1', idempotencyKey: key())).id, mine.id);
    });
  });

  test('web guest pushback with the link secret', () async {
    final backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12));
    addTearDown(backend.dispose);
    final g = await backend.joinAsGuest(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-haircut', name: 'G', idempotencyKey: key());
    await expectLater(backend.guestPushBack(g.ticket.id, 'bad', idempotencyKey: key()), throwsA(isA<AppFailure>()));
    final t = await backend.guestPushBack(g.ticket.id, g.accessToken, idempotencyKey: key());
    expect(t.heldUntil, isNotNull);
  });
}
