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

  test('history does not change live wait estimates', () async {
    await backend.verifyOtp('03001111111', fakeOtpCode);
    final t = await backend.joinQueue(branchId: _branch, serviceId: 'svc-haircut', idempotencyKey: 'j');
    final pos = await backend.position(t.id);
    expect((pos.estimate.minMinutes, pos.estimate.maxMinutes), (32, 48));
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
