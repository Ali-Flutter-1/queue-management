import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/queue_rules.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _branch = FakeBackend.demoBranchId;

void main() {
  late FakeBackend backend;
  late DateTime clock;
  var n = 0;
  String key() => 'k${n++}';

  setUp(() {
    clock = DateTime(2026, 11, 25, 12);
    backend = FakeBackend(clock: () => clock);
  });
  tearDown(() => backend.dispose());

  Future<WaitEstimate> beardEstimate() async {
    await backend.verifyOtp('03001111111', fakeOtpCode);
    final t = await backend.joinQueue(branchId: _branch, serviceId: 'svc-beard', idempotencyKey: key());
    return (await backend.position(t.id)).estimate;
  }

  test('a beard trim waits behind the haircuts on the only chair (old formula said "no wait")', () async {
    // Chair 1 (both services) is the only open chair; 2 haircuts (20 min) ahead.
    expect(await beardEstimate(), const WaitEstimate(32, 48));
  });

  test('a second chair that only cuts hair takes one haircut off the beard line', () async {
    await backend.actAs(fakeStaffPhone, () => backend.setCounterStatus('ctr-2', CounterStatus.open, idempotencyKey: key()));
    // Bilal → Chair 1 (0–20), Sara → Chair 2 (0–20); beard only on Chair 1 → 20 min.
    expect(await beardEstimate(), const WaitEstimate(16, 24));
  });

  test('time already spent on the current customer is taken off', () async {
    await backend.actAs(fakeStaffPhone, () async {
      final t = await backend.callNext('ctr-1', idempotencyKey: key());
      await backend.act(t.id, TicketAction.start, idempotencyKey: key());
    });
    clock = clock.add(const Duration(minutes: 15));
    // Bilal has ~5 min left, then Sara 20 → 25 min.
    expect(await beardEstimate(), const WaitEstimate(20, 30));
  });

  test('a counter that has been faster lately gets shorter estimates', () async {
    // Five 10-minute haircuts (average 20) at Chair 1 → speed 0.5.
    for (var i = 0; i < 5; i++) {
      backend.tickets['h$i'] = Ticket(
        id: 'h$i',
        businessId: FakeBackend.demoBusinessId,
        branchId: _branch,
        serviceId: 'svc-haircut',
        kind: TicketKind.queue,
        serviceDate: DateTime(2026, 11, 24),
        tokenNo: 100 + i,
        status: TicketStatus.completed,
        walkInName: 'past',
        counterId: 'ctr-1',
        startedAt: DateTime(2026, 11, 24, 10 + i),
        completedAt: DateTime(2026, 11, 24, 10 + i, 10),
      );
    }
    expect(await beardEstimate(), const WaitEstimate(16, 24));
  });

  test('reports score estimates: within range and mean error', () async {
    await backend.verifyOtp('03001111111', fakeOtpCode);
    final t = await backend.joinQueue(branchId: _branch, serviceId: 'svc-beard', idempotencyKey: key());
    expect((t.etaMinAtJoin, t.etaMaxAtJoin), (32, 48));
    await backend.actAs(fakeStaffPhone, () async {
      for (final e in await backend.board(_branch)) {
        if (e.ticket.id != t.id) await backend.act(e.ticket.id, TicketAction.cancel, idempotencyKey: key());
      }
    });
    clock = clock.add(const Duration(minutes: 41));
    await backend.actAs(fakeStaffPhone, () => backend.callNext('ctr-1', idempotencyKey: key()));

    final r = await backend.actAs(fakeStaffPhone,
        () => backend.branchReport(_branch, from: DateTime(2026, 11, 25), to: DateTime(2026, 11, 25)));
    expect(r.etaSamples, 1);
    expect(r.etaWithinRange, 1.0);
    expect(r.etaMeanAbsError, const Duration(minutes: 1), reason: '|41 − 40|');
  });

  test('search shows each business\'s shortest wait; closed businesses have none', () async {
    await backend.verifyOtp('03001111111', fakeOtpCode);
    final results = await backend.search();
    final fade = results.firstWhere((r) => r.business.id == FakeBackend.demoBusinessId);
    final clinic = results.firstWhere((r) => r.business.id == FakeBackend.clinicBusinessId);
    expect(fade.shortestWait, const WaitEstimate(32, 48));
    expect(clinic.shortestWait!.isNow, isTrue);

    await backend.actAs(fakeStaffPhone, () => backend.setCounterStatus('ctr-1', CounterStatus.closed, idempotencyKey: key()));
    final again = (await backend.search()).firstWhere((r) => r.business.id == FakeBackend.demoBusinessId);
    expect(again.shortestWait, isNull, reason: 'no open counter');
  });
}
