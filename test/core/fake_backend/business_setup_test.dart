import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/roles.dart';
import 'package:queue/core/domain/schedule.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

const _owner = '03111111111';
const _customer = '03222222222';
const _newStaff = '03333333333';

void main() {
  late FakeBackend backend;
  // Wednesday 12:00 — inside default hours.
  var clock = DateTime(2026, 11, 25, 12);
  var n = 0;
  String key() => 'k${n++}';

  setUp(() {
    clock = DateTime(2026, 11, 25, 12);
    backend = FakeBackend(clock: () => clock);
  });
  tearDown(() => backend.dispose());

  Future<void> signIn(String phone) => backend.verifyOtp(phone, fakeOtpCode);

  /// Registers a salon with one service and one open counter. Returns ids.
  Future<({String businessId, String branchId, String serviceId})> setUpSalon() async {
    await signIn(_owner);
    final biz = await backend.registerBusiness(
        name: 'Glow Salon', type: BusinessType.salon, branchName: 'DHA', address: 'Phase 5', idempotencyKey: key());
    final branch = (await backend.branchesOf(biz.id)).single;
    final svc = await backend.saveService(
        branchId: branch.id, name: 'Facial', avgMinutes: 30, idempotencyKey: key());
    final ctr = await backend.saveCounter(
        branchId: branch.id, name: 'Room A', kind: CounterKind.room, serviceIds: {svc.id}, idempotencyKey: key());
    await backend.setCounterStatus(ctr.id, CounterStatus.open, idempotencyKey: key());
    return (businessId: biz.id, branchId: branch.id, serviceId: svc.id);
  }

  test('registration: owner becomes admin, business is pending and hidden', () async {
    final ids = await setUpSalon();
    final session = (await backend.currentSession())!;
    expect(session.membershipFor(ids.businessId)?.role, StaffRole.businessAdmin);
    expect(backend.businessRows[ids.businessId]!.status, BusinessStatus.pending);

    await signIn(_customer);
    expect((await backend.search()).map((r) => r.business.name), isNot(contains('Glow Salon')));
    expect(
      backend.joinQueue(branchId: ids.branchId, serviceId: ids.serviceId, idempotencyKey: key()),
      _failsWith(AppErrorCode.businessNotApproved),
    );
  });

  test('registration needs name, branch and address', () async {
    await signIn(_owner);
    expect(
      backend.registerBusiness(
          name: ' ', type: BusinessType.barber, branchName: 'x', address: 'y', idempotencyKey: key()),
      _failsWith(AppErrorCode.invalidInput),
    );
  });

  test('platform admin approves; then customers can find and join', () async {
    final ids = await setUpSalon();

    await signIn(_customer);
    expect(backend.businesses(), _failsWith(AppErrorCode.forbidden));

    await signIn(fakeAdminPhone);
    final pending = await backend.businesses(status: BusinessStatus.pending);
    expect(pending.single.business.id, ids.businessId);
    expect(pending.single.ownerPhone, _owner);
    await backend.setBusinessStatus(ids.businessId, BusinessStatus.approved, idempotencyKey: key());

    await signIn(_customer);
    expect((await backend.search()).map((r) => r.business.name), contains('Glow Salon'));
    final t = await backend.joinQueue(branchId: ids.branchId, serviceId: ids.serviceId, idempotencyKey: key());
    expect(t.tokenNo, 1);
  });

  test('joining is refused outside hours, on holidays; staff can still add walk-ins', () async {
    final ids = await setUpSalon();
    await signIn(fakeAdminPhone);
    await backend.setBusinessStatus(ids.businessId, BusinessStatus.approved, idempotencyKey: key());

    clock = DateTime(2026, 11, 25, 22); // after 21:00
    await signIn(_customer);
    expect(
      backend.joinQueue(branchId: ids.branchId, serviceId: ids.serviceId, idempotencyKey: key()),
      _failsWith(AppErrorCode.branchClosed),
    );
    final details = await backend.branchDetails(ids.branchId);
    expect(details.isOpenNow, isFalse);

    await signIn(_owner);
    final walkIn = await backend.addWalkIn(
        branchId: ids.branchId, serviceId: ids.serviceId, name: 'Late', idempotencyKey: key());
    expect(walkIn.tokenNo, 1);

    clock = DateTime(2026, 11, 26, 12);
    final s = await backend.scheduleOf(ids.branchId);
    await backend.saveSchedule(ids.branchId, s.copyWith(holidays: [Holiday(date: DateTime(2026, 11, 26))]),
        idempotencyKey: key());
    await signIn(_customer);
    expect(
      backend.joinQueue(branchId: ids.branchId, serviceId: ids.serviceId, idempotencyKey: key()),
      _failsWith(AppErrorCode.branchClosed),
    );
    expect((await backend.branchDetails(ids.branchId)).isHolidayToday, isTrue);
  });

  test('invalid schedule is rejected', () async {
    final ids = await setUpSalon();
    final s = await backend.scheduleOf(ids.branchId);
    final bad = s.copyWith(week: [
      for (final d in s.week) d.weekday == 1 ? d.copyWith(open: () => const TimeRange(600, 500)) : d,
    ]);
    expect(backend.saveSchedule(ids.branchId, bad, idempotencyKey: key()), _failsWith(AppErrorCode.invalidInput));
  });

  test('invite by phone becomes a membership on sign-in', () async {
    final ids = await setUpSalon();
    await backend.inviteStaff(
        businessId: ids.businessId, phone: _newStaff, role: StaffRole.staff, idempotencyKey: key());
    final staff = await backend.staffOf(ids.businessId);
    expect(staff.firstWhere((m) => m.phone == _newStaff).isPending, isTrue);

    final session = await backend.verifyOtp(_newStaff, fakeOtpCode);
    expect(session.membershipFor(ids.businessId)?.role, StaffRole.staff);
    expect((await backend.myBranches()).single.branch.id, ids.branchId);

    // Plain staff cannot change setup.
    expect(
      backend.saveService(branchId: ids.branchId, name: 'X', avgMinutes: 5, idempotencyKey: key()),
      _failsWith(AppErrorCode.forbidden),
    );
    expect(backend.staffOf(ids.businessId), _failsWith(AppErrorCode.forbidden));
  });

  test('staff limited to one branch cannot act at another branch', () async {
    final ids = await setUpSalon();
    // A second branch of the same business (no add-branch screen yet).
    backend.branches['br-2'] =
        Branch(id: 'br-2', businessId: ids.businessId, name: 'Gulberg', address: 'Main Blvd');
    final svc2 = await backend.saveService(branchId: 'br-2', name: 'Facial', avgMinutes: 30, idempotencyKey: key());
    final ctr2 = await backend.saveCounter(
        branchId: 'br-2', name: 'Room B', kind: CounterKind.room, serviceIds: {svc2.id}, idempotencyKey: key());
    await backend.inviteStaff(
        businessId: ids.businessId,
        phone: _newStaff,
        role: StaffRole.staff,
        branchId: ids.branchId,
        idempotencyKey: key());

    await signIn(_newStaff);
    expect(
      backend.setCounterStatus(ctr2.id, CounterStatus.open, idempotencyKey: key()),
      _failsWith(AppErrorCode.forbidden),
    );
    expect(
      backend.addWalkIn(branchId: 'br-2', serviceId: svc2.id, name: 'Sara', idempotencyKey: key()),
      _failsWith(AppErrorCode.forbidden),
    );
    // Their own branch works.
    final own = backend.counterRows.values.firstWhere((c) => c.branchId == ids.branchId);
    await backend.setCounterStatus(own.id, CounterStatus.paused, idempotencyKey: key());
  });

  test('invalid phone and last admin are refused', () async {
    final ids = await setUpSalon();
    expect(
      backend.inviteStaff(businessId: ids.businessId, phone: '123', role: StaffRole.staff, idempotencyKey: key()),
      _failsWith(AppErrorCode.invalidInput),
    );
    expect(
      backend.removeStaff(businessId: ids.businessId, phone: _owner, idempotencyKey: key()),
      _failsWith(AppErrorCode.lastAdmin),
    );
  });

  test('the only admin cannot demote themselves; admins cover every branch', () async {
    final ids = await setUpSalon();
    expect(
      backend.inviteStaff(businessId: ids.businessId, phone: _owner, role: StaffRole.staff, idempotencyKey: key()),
      _failsWith(AppErrorCode.lastAdmin),
    );
    expect(
      backend.inviteStaff(
          businessId: ids.businessId,
          phone: _newStaff,
          role: StaffRole.businessAdmin,
          branchId: ids.branchId,
          idempotencyKey: key()),
      _failsWith(AppErrorCode.invalidInput),
    );
  });

  test('status moves are checked; suspending cancels waiting tickets and stops calls', () async {
    final ids = await setUpSalon();
    await signIn(fakeAdminPhone);
    await backend.setBusinessStatus(ids.businessId, BusinessStatus.approved, idempotencyKey: key());
    expect(
      backend.setBusinessStatus(ids.businessId, BusinessStatus.pending, idempotencyKey: key()),
      _failsWith(AppErrorCode.invalidTransition),
    );
    await signIn(_customer);
    final t = await backend.joinQueue(branchId: ids.branchId, serviceId: ids.serviceId, idempotencyKey: key());

    await signIn(fakeAdminPhone);
    await backend.setBusinessStatus(ids.businessId, BusinessStatus.suspended, idempotencyKey: key());
    await signIn(_customer);
    expect(await backend.myActiveTickets(), isEmpty);
    expect(backend.tickets[t.id]!.status, TicketStatus.cancelled);
  });

  test('admins of one business cannot touch another (tenant isolation)', () async {
    await setUpSalon();
    expect(
      backend.saveService(
          branchId: FakeBackend.demoBranchId, name: 'Hijack', avgMinutes: 5, idempotencyKey: key()),
      _failsWith(AppErrorCode.forbidden),
    );
    expect(backend.staffOf(FakeBackend.demoBusinessId), _failsWith(AppErrorCode.forbidden));
  });

  test('counter must serve at least one service of its own branch', () async {
    final ids = await setUpSalon();
    expect(
      backend.saveCounter(
          branchId: ids.branchId, name: 'Bad', kind: CounterKind.desk, serviceIds: {'svc-haircut'}, idempotencyKey: key()),
      _failsWith(AppErrorCode.invalidInput),
    );
  });

  test('editing a service keeps its id; inactive services are hidden from customers', () async {
    final ids = await setUpSalon();
    await backend.saveService(
        id: ids.serviceId, branchId: ids.branchId, name: 'Facial deluxe', avgMinutes: 45,
        isActive: false, idempotencyKey: key());
    final all = await backend.servicesOf(ids.branchId);
    expect(all.single.name, 'Facial deluxe');
    await signIn(fakeAdminPhone);
    await backend.setBusinessStatus(ids.businessId, BusinessStatus.approved, idempotencyKey: key());
    await signIn(_customer);
    expect((await backend.branchDetails(ids.branchId)).services, isEmpty);
  });
}
