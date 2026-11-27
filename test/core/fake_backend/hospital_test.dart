import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/bed_status.dart';
import 'package:queue/core/domain/hospital.dart';
import 'package:queue/core/domain/roles.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _br = FakeBackend.hospitalBranchId;
const _biz = FakeBackend.hospitalBusinessId;

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  late FakeBackend backend;
  var n = 0;
  String key() => 'k${n++}';

  setUp(() => backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12)));
  tearDown(() => backend.dispose());

  Future<void> asAdmin() => backend.verifyOtp(fakeHospitalStaffPhone, fakeOtpCode);
  String imranId() => backend.tickets.values.firstWhere((t) => t.walkInName == 'Imran K.').id;

  group('bed board (FR-19)', () {
    test('seeded wards, beds and statuses', () async {
      await asAdmin();
      final wards = await backend.bedBoard(_br);
      expect(wards.map((w) => w.ward.name), ['General Ward', 'ICU']);
      expect(wards.first.beds.map((b) => b.bed.label), ['G-1', 'G-2', 'G-3', 'G-4', 'G-5', 'G-6']);
      final g2 = wards.first.beds[1];
      expect(g2.bed.status, BedStatus.occupied);
      expect(g2.patientName, 'Nadia S.');
      expect(wards.first.beds[4].bed.status, BedStatus.cleaning);
      expect(wards[1].beds[2].bed.status, BedStatus.maintenance);
    });

    test('admin adds a ward and beds; labels are unique per branch', () async {
      await asAdmin();
      final w = await backend.saveWard(branchId: _br, name: 'Maternity', type: WardType.maternity, idempotencyKey: key());
      await backend.addBed(wardId: w.id, label: 'M-1', idempotencyKey: key());
      expect(backend.addBed(wardId: w.id, label: 'g-1', idempotencyKey: key()), _failsWith(AppErrorCode.invalidInput));
      final wards = await backend.bedBoard(_br);
      expect(wards.firstWhere((x) => x.ward.id == w.id).beds.single.bed.label, 'M-1');
    });

    test('no beds module → forbidden; customers cannot read the board', () async {
      await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
      expect(backend.bedBoard(FakeBackend.demoBranchId), _failsWith(AppErrorCode.forbidden));
      await backend.verifyOtp('03001111111', fakeOtpCode);
      expect(backend.bedBoard(_br), _failsWith(AppErrorCode.forbidden));
    });
  });

  group('admit / transfer / discharge (FR-20)', () {
    test('assign a candidate; they leave the candidate list', () async {
      await asAdmin();
      final before = await backend.admissionCandidates(_br);
      expect(before.map((c) => c.name), contains('Imran K.'));
      expect(before.map((c) => c.name), isNot(contains('Nadia S.')), reason: 'already has a bed');

      final bed = await backend.assignBed('bed-g1', imranId(), idempotencyKey: key());
      expect(bed.status, BedStatus.occupied);
      expect((await backend.admissionCandidates(_br)).map((c) => c.name), isNot(contains('Imran K.')));
      expect(backend.assignBed('bed-g3', imranId(), idempotencyKey: key()), _failsWith(AppErrorCode.invalidInput));
    });

    test('a bed can only be given once (BED_TAKEN), even when two nurses race', () async {
      await asAdmin();
      final other = await backend.addWalkIn(branchId: _br, serviceId: 'svc-er', name: 'Sana', idempotencyKey: key());
      final results = await Future.wait([
        backend.assignBed('bed-g1', imranId(), idempotencyKey: key()).then<Object>((_) => 'ok', onError: (Object e) => e),
        backend.assignBed('bed-g1', other.id, idempotencyKey: key()).then<Object>((_) => 'ok', onError: (Object e) => e),
      ]);
      expect(results.where((r) => r == 'ok'), hasLength(1));
      expect(results.whereType<AppFailure>().single.code, AppErrorCode.bedTaken);
      expect(backend.assignBed('bed-g5', other.id, idempotencyKey: key()), _failsWith(AppErrorCode.bedTaken),
          reason: 'cleaning bed');
    });

    test('transfer moves the stay; old bed goes to cleaning', () async {
      await asAdmin();
      await backend.transferBed('bed-g2', 'bed-icu1', idempotencyKey: key());
      final wards = await backend.bedBoard(_br);
      final g2 = wards.first.beds[1];
      final icu1 = wards[1].beds[0];
      expect(g2.bed.status, BedStatus.cleaning);
      expect(g2.patientName, isNull);
      expect(icu1.patientName, 'Nadia S.');
      expect(backend.transferBed('bed-icu1', 'bed-icu3', idempotencyKey: key()), _failsWith(AppErrorCode.bedTaken));
      // Old stay closed, new one open.
      final stays = backend.allocations.values.where((a) => a.ticketId == 'tkt-nadia').toList();
      expect(stays.where((a) => a.isOpen).single.bedId, 'bed-icu1');
      expect(stays.where((a) => !a.isOpen), hasLength(1));
    });

    test('discharge → cleaning → available; maintenance on and off', () async {
      await asAdmin();
      expect((await backend.releaseBed('bed-g2', idempotencyKey: key())).status, BedStatus.cleaning);
      expect((await backend.markBedCleaned('bed-g2', idempotencyKey: key())).status, BedStatus.available);
      expect(backend.markBedCleaned('bed-g2', idempotencyKey: key()), _failsWith(AppErrorCode.invalidTransition));
      expect(backend.releaseBed('bed-g1', idempotencyKey: key()), _failsWith(AppErrorCode.invalidTransition));
      expect((await backend.setBedMaintenance('bed-g1', true, idempotencyKey: key())).status, BedStatus.maintenance);
      expect((await backend.setBedMaintenance('bed-g1', false, idempotencyKey: key())).status, BedStatus.available);
    });

    test('plain staff can view but not change; with bed access they can', () async {
      await asAdmin();
      await backend.inviteStaff(businessId: _biz, phone: '03006000001', role: StaffRole.staff, idempotencyKey: key());
      await backend.inviteStaff(
          businessId: _biz, phone: '03006000002', role: StaffRole.staff, canManageBeds: true, idempotencyKey: key());

      await backend.verifyOtp('03006000001', fakeOtpCode);
      expect(await backend.bedBoard(_br), isNotEmpty);
      expect((await backend.myBranches()).single.mayManageBeds, isFalse);
      expect(backend.assignBed('bed-g1', imranId(), idempotencyKey: key()), _failsWith(AppErrorCode.forbidden));

      await backend.verifyOtp('03006000002', fakeOtpCode);
      expect((await backend.myBranches()).single.mayManageBeds, isTrue);
      expect((await backend.assignBed('bed-g1', imranId(), idempotencyKey: key())).status, BedStatus.occupied);
      expect(backend.saveWard(branchId: _br, name: 'X', type: WardType.other, idempotencyKey: key()),
          _failsWith(AppErrorCode.forbidden), reason: 'only admins change wards');
    });

    test('bed changes emit bed.updated events', () async {
      await asAdmin();
      final events = [];
      final sub = backend.watchBranch(_br).listen(events.add);
      await backend.markBedCleaned('bed-g5', idempotencyKey: key());
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      expect(events.map((e) => e.runtimeType.toString()), contains('BedUpdated'));
    });
  });

  group('triage (FR-18)', () {
    test('patient urgent flag alerts staff but does not reorder', () async {
      await backend.verifyOtp('03001111111', fakeOtpCode);
      final t = await backend.joinQueue(branchId: _br, serviceId: 'svc-er', idempotencyKey: key());
      expect((await backend.position(t.id)).triageEnabled, isTrue);
      final flagged = await backend.flagUrgent(t.id, idempotencyKey: key());
      expect(flagged.urgentFlag, isTrue);
      expect(flagged.priority, 3);
      expect((await backend.position(t.id)).peopleAhead, 1, reason: 'Imran (T2) still ahead');

      final barber = await backend.joinQueue(
          branchId: FakeBackend.demoBranchId, serviceId: 'svc-haircut', idempotencyKey: key());
      expect(backend.flagUrgent(barber.id, idempotencyKey: key()), _failsWith(AppErrorCode.forbidden));
      expect((await backend.position(barber.id)).triageEnabled, isFalse);
    });

    test('staff triage re-sorts the line for everyone', () async {
      await backend.verifyOtp('03001111111', fakeOtpCode);
      final t = await backend.joinQueue(branchId: _br, serviceId: 'svc-er', idempotencyKey: key());
      await backend.actAs(fakeHospitalStaffPhone, () => backend.setPriority(t.id, 1, idempotencyKey: key()));
      expect((await backend.position(t.id)).peopleAhead, 0);
    });

    test('cannot triage a finished ticket', () async {
      await asAdmin();
      expect(backend.setPriority('tkt-nadia', 1, idempotencyKey: key()), _failsWith(AppErrorCode.invalidTransition));
    });
  });
}
