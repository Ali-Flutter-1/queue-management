import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/realtime/realtime_client.dart';

const _branch = FakeBackend.demoBranchId;
const _haircut = 'svc-haircut';

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  late FakeBackend backend;
  var clock = DateTime(2026, 11, 27, 10);
  var keySeq = 0;
  String key() => 'k${keySeq++}';

  setUp(() {
    clock = DateTime(2026, 11, 27, 10);
    backend = FakeBackend(clock: () => clock);
  });
  tearDown(() => backend.dispose());

  Future<void> signIn(String phone) => backend.verifyOtp(phone, fakeOtpCode);

  test('wrong OTP is rejected', () {
    expect(backend.verifyOtp('03001234567', '000000'), _failsWith(AppErrorCode.invalidOtp));
  });

  test('token numbers increase per branch per day and reset next day', () async {
    await signIn('03001111111');
    final a = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key());
    expect(a.tokenNo, 3); // two seeded walk-ins

    clock = DateTime(2026, 11, 28, 9);
    await signIn(fakeStaffPhone);
    final b = await backend.addWalkIn(
        branchId: _branch, serviceId: _haircut, name: 'Tomorrow', idempotencyKey: key());
    expect(b.tokenNo, 1);
  });

  test('one active ticket per customer per business (FR-12)', () async {
    await signIn('03001111111');
    await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key());
    expect(
      backend.joinQueue(branchId: _branch, serviceId: 'svc-beard', idempotencyKey: key()),
      _failsWith(AppErrorCode.alreadyHasActiveTicket),
    );
  });

  test('same idempotency key returns the same ticket', () async {
    await signIn('03001111111');
    final a = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: 'same');
    final b = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: 'same');
    expect(b.id, a.id);
  });

  test('call next follows order, blocks a busy counter, reports empty', () async {
    await signIn(fakeStaffPhone);
    final first = await backend.callNext('ctr-1', idempotencyKey: key());
    expect(first.tokenNo, 1);
    expect(first.status, TicketStatus.called);

    expect(backend.callNext('ctr-1', idempotencyKey: key()), _failsWith(AppErrorCode.counterBusy));

    await backend.act(first.id, TicketAction.start, idempotencyKey: key());
    await backend.act(first.id, TicketAction.complete, idempotencyKey: key());
    final second = await backend.callNext('ctr-1', idempotencyKey: key());
    expect(second.tokenNo, 2);
    await backend.act(second.id, TicketAction.noShow, idempotencyKey: key());

    expect(backend.callNext('ctr-1', idempotencyKey: key()), _failsWith(AppErrorCode.queueEmpty));
  });

  test('two counters never get the same ticket', () async {
    await signIn(fakeStaffPhone);
    await backend.setCounterStatus('ctr-2', CounterStatus.open, idempotencyKey: key());
    final results = await Future.wait([
      backend.callNext('ctr-1', idempotencyKey: key()),
      backend.callNext('ctr-2', idempotencyKey: key()),
    ]);
    expect(results.map((t) => t.id).toSet(), hasLength(2));
  });

  test('triage priority jumps the line (hospital only)', () async {
    await signIn(fakeHospitalStaffPhone);
    final late = await backend.addWalkIn(
        branchId: FakeBackend.hospitalBranchId, serviceId: 'svc-er', name: 'Critical', idempotencyKey: key());
    await backend.setPriority(late.id, 1, idempotencyKey: key());
    final called = await backend.callNext('ctr-er-1', idempotencyKey: key());
    expect(called.id, late.id);

    // A barber has no triage module.
    await signIn(fakeStaffPhone);
    final walkIn = (await backend.board(_branch)).first.ticket;
    expect(backend.setPriority(walkIn.id, 1, idempotencyKey: key()), _failsWith(AppErrorCode.forbidden));
  });

  test('invalid action is rejected', () async {
    await signIn(fakeStaffPhone);
    final board = await backend.board(_branch);
    expect(
      backend.act(board.first.ticket.id, TicketAction.complete, idempotencyKey: key()),
      _failsWith(AppErrorCode.invalidTransition),
    );
  });

  test('customers cannot use staff operations or see others\' tickets', () async {
    await signIn(fakeStaffPhone);
    final walkIn = (await backend.board(_branch)).first.ticket;
    await signIn('03002222222');
    expect(backend.board(_branch), _failsWith(AppErrorCode.forbidden));
    expect(backend.callNext('ctr-1', idempotencyKey: key()), _failsWith(AppErrorCode.forbidden));
    expect(backend.position(walkIn.id), _failsWith(AppErrorCode.forbidden));
  });

  test('position and estimate for a customer', () async {
    await signIn('03001111111');
    final t = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key());
    final pos = await backend.position(t.id);
    expect(pos.peopleAhead, 2);
    // 2 × 20 min ÷ 1 open counter = 40 → 32–48
    expect(pos.estimate.minMinutes, 32);
    expect(pos.estimate.maxMinutes, 48);
  });

  test('changes emit realtime events with increasing versions', () async {
    final events = <BranchEvent>[];
    final sub = backend.watchBranch(_branch).listen(events.add);
    await signIn(fakeStaffPhone);
    await backend.callNext('ctr-1', idempotencyKey: key());
    await Future<void>.delayed(Duration.zero);
    await sub.cancel();

    expect(events.whereType<QueueUpdated>(), isNotEmpty);
    expect(events.whereType<TicketCalled>().single.tokenLabel, '001');
    final versions = events.map((e) => e.version).toList();
    expect(versions, orderedEquals([...versions]..sort()));
  });
}
