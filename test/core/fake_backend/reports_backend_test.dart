import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/reports.dart';
import 'package:queue/core/domain/roles.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _branch = FakeBackend.demoBranchId;

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  final today = DateTime(2026, 11, 25);
  late FakeBackend backend;
  setUp(() => backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12), seedHistory: true));
  tearDown(() => backend.dispose());

  test('admin gets history for the last 7 days', () async {
    await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
    final r = await backend.branchReport(_branch, from: today.subtract(const Duration(days: 6)), to: today);
    expect(r.byDay, hasLength(7));
    expect(r.served, greaterThan(20));
    expect(r.noShowRate, inInclusiveRange(0.0, 0.3));
    expect(r.peakHour, isNotNull);
    expect(r.byService.map((s) => s.serviceName), containsAll(['Haircut', 'Beard trim']));
  });

  test('today reflects live actions', () async {
    await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
    var r = await backend.branchReport(_branch, from: today, to: today);
    expect(r.served, 0);
    expect(r.totalTickets, 2, reason: 'two seeded walk-ins waiting');

    final t = await backend.callNext('ctr-1', idempotencyKey: 'a');
    await backend.act(t.id, TicketAction.start, idempotencyKey: 'b');
    await backend.act(t.id, TicketAction.complete, idempotencyKey: 'c');
    r = await backend.branchReport(_branch, from: today, to: today);
    expect(r.served, 1);
    expect(r.avgWait, isNotNull);
  });

  test('history feeds counter speed (ADR-034), not the service averages', () async {
    await backend.verifyOtp('03001111111', fakeOtpCode);
    final t = await backend.joinQueue(branchId: _branch, serviceId: 'svc-haircut', idempotencyKey: 'j');
    final pos = await backend.position(t.id);
    // Without history: 2 haircuts × 20 min on Chair 1 → 32–48. Chair 1 was a
    // little faster than average in the seeded history, so the range shrinks
    // a bit — but stays in the same ballpark (service averages untouched).
    expect(pos.estimate.maxMinutes, lessThan(48));
    expect(pos.estimate.maxMinutes, greaterThan(30));
  });

  test('staff table, revenue and walk-aways come from history', () async {
    await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
    final r = await backend.branchReport(_branch, from: today.subtract(const Duration(days: 6)), to: today);
    expect(r.byCounter.map((c) => c.counterName).toSet(), {'Chair 1', 'Chair 2'});
    final chair2 = r.byCounter.firstWhere((c) => c.counterName == 'Chair 2');
    expect(chair2.speed, greaterThan(1.0), reason: 'Chair 2 is slower in the demo history');
    expect(r.revenue, greaterThan(0));
    expect(r.leftWithoutService, greaterThan(0));
    expect(r.walkAwayRate, inExclusiveRange(0.0, 0.5));
  });

  test('only business admins; range is validated', () async {
    await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
    expect(backend.branchReport(_branch, from: today, to: today.subtract(const Duration(days: 1))),
        _failsWith(AppErrorCode.invalidInput));
    expect(backend.branchReport(_branch, from: today.subtract(const Duration(days: maxReportDays)), to: today),
        _failsWith(AppErrorCode.invalidInput));
    expect(backend.branchReport(FakeBackend.clinicBranchId, from: today, to: today),
        _failsWith(AppErrorCode.forbidden), reason: 'other tenant');

    await backend.inviteStaff(
        businessId: FakeBackend.demoBusinessId, phone: '03005555555', role: StaffRole.staff, idempotencyKey: 'i');
    await backend.verifyOtp('03005555555', fakeOtpCode);
    expect(backend.branchReport(_branch, from: today, to: today), _failsWith(AppErrorCode.forbidden));
  });
}
