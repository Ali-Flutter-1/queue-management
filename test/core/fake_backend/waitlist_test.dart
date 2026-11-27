import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/bed_status.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _br = FakeBackend.hospitalBranchId;

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  late FakeBackend backend;
  var n = 0;
  String key() => 'k${n++}';

  setUp(() async {
    backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12));
    await backend.verifyOtp(fakeHospitalStaffPhone, fakeOtpCode);
  });
  tearDown(() => backend.dispose());

  Future<Ticket> patient(String name, int level) async {
    final t = await backend.addWalkIn(branchId: _br, serviceId: 'svc-er', name: name, idempotencyKey: key());
    await backend.setPriority(t.id, level, idempotencyKey: key());
    return backend.tickets[t.id]!;
  }

  Future<List<String>> waitlistNames() async =>
      (await backend.bedBoard(_br)).firstWhere((w) => w.ward.id == 'ward-gen').waitlist.map((e) => e.name).toList();

  /// General Ward: G-2 occupied, G-5 cleaning, the rest out of service → full.
  Future<void> fillGeneralWard() async {
    for (final id in ['bed-g1', 'bed-g3', 'bed-g4', 'bed-g6']) {
      await backend.setBedMaintenance(id, true, idempotencyKey: key());
    }
  }

  test('full ward: waitlist by triage; freed beds go to the next patient', () async {
    await fillGeneralWard();
    final a = await patient('A', 3), b = await patient('B', 1), c = await patient('C', 2);
    for (final p in [a, b, c]) {
      await backend.addToWaitlist('ward-gen', p.id, idempotencyKey: key());
    }
    expect(await waitlistNames(), ['B', 'C', 'A']);

    // G-5 cleaned → held for B (most urgent).
    final g5 = await backend.markBedCleaned('bed-g5', idempotencyKey: key());
    expect(g5.status, BedStatus.reserved);
    final board = await backend.bedBoard(_br);
    expect(board.first.beds[4].reservedForName, 'B');
    expect(board.first.waitlist.first.offeredBedLabel, 'G-5');

    // Held for B: nobody else gets it.
    expect(backend.assignBed('bed-g5', a.id, idempotencyKey: key()), _failsWith(AppErrorCode.bedTaken));
    await backend.assignBed('bed-g5', b.id, idempotencyKey: key());
    expect(await waitlistNames(), ['C', 'A']);

    // Nadia discharged from G-2 → cleaned → held for C.
    await backend.releaseBed('bed-g2', idempotencyKey: key());
    await backend.markBedCleaned('bed-g2', idempotencyKey: key());
    expect((await backend.bedBoard(_br)).first.beds[1].reservedForName, 'C');

    // C no longer needs it → hold released, A gets it.
    await backend.cancelReservation('bed-g2', idempotencyKey: key());
    expect(await waitlistNames(), ['A']);
    expect((await backend.bedBoard(_br)).first.beds[1].reservedForName, 'A');

    // A taken off the list → bed is simply available.
    final entry = (await backend.bedBoard(_br)).first.waitlist.single;
    await backend.removeFromWaitlist(entry.entryId, idempotencyKey: key());
    expect(backend.beds['bed-g2']!.status, BedStatus.available);
    expect(await waitlistNames(), isEmpty);
  });

  test('re-triage reorders the waitlist live', () async {
    await fillGeneralWard();
    final a = await patient('A', 3), b = await patient('B', 3);
    await backend.addToWaitlist('ward-gen', a.id, idempotencyKey: key());
    await backend.addToWaitlist('ward-gen', b.id, idempotencyKey: key());
    expect(await waitlistNames(), ['A', 'B']);
    await backend.setPriority(b.id, 1, idempotencyKey: key());
    expect(await waitlistNames(), ['B', 'A']);
  });

  test('adding when a bed is free holds it at once', () async {
    final p = await patient('Now', 3);
    await backend.addToWaitlist('ward-icu', p.id, idempotencyKey: key());
    final icu = (await backend.bedBoard(_br)).firstWhere((w) => w.ward.id == 'ward-icu');
    expect(icu.beds.first.bed.status, BedStatus.reserved);
    expect(icu.beds.first.reservedForName, 'Now');
  });

  test('one waitlist per patient; patients with a bed cannot wait', () async {
    await fillGeneralWard();
    final p = await patient('P', 3);
    await backend.addToWaitlist('ward-gen', p.id, idempotencyKey: key());
    expect(backend.addToWaitlist('ward-icu', p.id, idempotencyKey: key()), _failsWith(AppErrorCode.invalidInput));
    expect(backend.addToWaitlist('ward-gen', 'tkt-nadia', idempotencyKey: key()), _failsWith(AppErrorCode.invalidInput));
  });

  test('a cancelled ticket leaves the waitlist; its held bed goes to the next patient', () async {
    await fillGeneralWard();
    final p = await patient('Gone', 2), q = await patient('Next', 3);
    await backend.addToWaitlist('ward-gen', p.id, idempotencyKey: key());
    await backend.addToWaitlist('ward-gen', q.id, idempotencyKey: key());
    await backend.markBedCleaned('bed-g5', idempotencyKey: key()); // held for Gone
    await backend.act(p.id, TicketAction.cancel, idempotencyKey: key());

    final board = await backend.bedBoard(_br);
    expect(board.first.waitlist.map((e) => e.name), ['Next']);
    expect(board.first.waitlist.single.offeredBedLabel, 'G-5');
    expect(board.first.beds[4].reservedForName, 'Next');
  });

  test('manual hold; admitting elsewhere releases the hold to the next patient', () async {
    final p = await patient('Held', 3);
    await backend.reserveBed('bed-icu1', p.id, idempotencyKey: key());
    final other = await patient('Other', 3);
    expect(backend.assignBed('bed-icu1', other.id, idempotencyKey: key()), _failsWith(AppErrorCode.bedTaken));
    expect(backend.reserveBed('bed-icu2', p.id, idempotencyKey: key()), _failsWith(AppErrorCode.invalidInput));

    // Other waits for ICU (gets ICU-2 held); Held is admitted to G-1 instead.
    await backend.addToWaitlist('ward-icu', other.id, idempotencyKey: key());
    await backend.assignBed('bed-g1', p.id, idempotencyKey: key());
    expect(backend.beds['bed-icu1']!.status, BedStatus.available, reason: 'hold released');
  });

  test('report includes bed occupancy for hospitals only', () async {
    final today = DateTime(2026, 11, 25);
    final r = await backend.branchReport(_br, from: today, to: today);
    expect(r.beds, isNotNull);
    expect(r.beds!.bedCount, 9);
    expect(r.beds!.occupiedNow, 1);
    expect(r.beds!.admissions, 1);
    // Nadia: 10:00–12:00 = 2 bed-hours of 9 beds × 12 h.
    expect(r.beds!.occupancyRate, closeTo(2 / 108, 1e-6));

    await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
    final barber = await backend.branchReport(FakeBackend.demoBranchId, from: today, to: today);
    expect(barber.beds, isNull);
  });
}
