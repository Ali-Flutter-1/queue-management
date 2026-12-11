import 'package:queue_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('beds (FR-19–21)', (sb, endpoints) {
    setUpAll(initAuth);
    var n = 0;
    String key() => 'b${n++}-${DateTime.now().microsecondsSinceEpoch}';

    test('board, admit, release, clean, waitlist auto-offer, holds', () async {
      await seed(sb);
      final s = sb.build();
      final biz = (await Business.db.findFirstRow(s, where: (t) => t.slug.equals('green-valley-hospital')))!;
      final br = (await Branch.db.findFirstRow(s, where: (t) => t.businessId.equals(biz.id!)))!;
      final er = (await Service.db.findFirstRow(s, where: (t) => t.name.equals('Emergency')))!;
      final doc = await signedIn(sb, '03000000003');

      var board = await endpoints.bed.bedBoard(doc, br.id!);
      expect(board.map((w) => w.ward.name), ['General Ward', 'ICU']);
      final general = board.first;
      Bed bed(String label) => board.expand((w) => w.beds).firstWhere((b) => b.bed.label == label).bed;
      expect(general.beds.map((b) => b.bed.label).take(3), ['G-1', 'G-2', 'G-3']);
      expect(general.beds[1].patientName, 'Nadia S.');
      expect(bed('G-5').status, 'CLEANING');

      final p1 = await endpoints.staffQueue.addWalkIn(doc, br.id!, er.id!, 'Imran', null, null, key());
      final p2 = await endpoints.staffQueue.addWalkIn(doc, br.id!, er.id!, 'Kiran', null, null, key());
      final candidates = await endpoints.bed.admissionCandidates(doc, br.id!);
      expect(candidates.map((c) => c.name), containsAll(['Imran', 'Kiran']));
      expect(candidates.map((c) => c.name), isNot(contains('Nadia S.')), reason: 'already in a bed');

      final g1 = await endpoints.bed.assignBed(doc, bed('G-1').id!, p1.id!, key());
      expect(g1.status, 'OCCUPIED');
      await expectLater(endpoints.bed.assignBed(doc, bed('G-1').id!, p2.id!, key()), failsWith('BED_TAKEN'));
      await expectLater(endpoints.bed.assignBed(doc, bed('G-3').id!, p1.id!, key()), failsWith('INVALID_INPUT'));

      // Fill the rest of the general ward, then Kiran waits for a bed.
      for (final l in ['G-3', 'G-4', 'G-6']) {
        final p = await endpoints.staffQueue.addWalkIn(doc, br.id!, er.id!, 'P$l', null, null, key());
        await endpoints.bed.assignBed(doc, bed(l).id!, p.id!, key());
      }
      await endpoints.bed.addToWaitlist(doc, general.ward.id!, p2.id!, key());
      board = await endpoints.bed.bedBoard(doc, br.id!);
      expect(board.first.waitlist.single.name, 'Kiran');
      expect(board.first.waitlist.single.offeredBedLabel, isNull);

      // G-5 cleaned → held for Kiran automatically.
      final g5 = await endpoints.bed.markBedCleaned(doc, bed('G-5').id!, key());
      expect(g5.status, 'RESERVED');
      expect(g5.reservedForTicketId, p2.id);
      final other = await endpoints.staffQueue.addWalkIn(doc, br.id!, er.id!, 'Other', null, null, key());
      await expectLater(endpoints.bed.assignBed(doc, g5.id!, other.id!, key()), failsWith('BED_TAKEN'),
          reason: 'held for Kiran');
      expect((await endpoints.bed.assignBed(doc, g5.id!, p2.id!, key())).status, 'OCCUPIED');
      board = await endpoints.bed.bedBoard(doc, br.id!);
      expect(board.first.waitlist, isEmpty);

      final released = await endpoints.bed.releaseBed(doc, bed('G-1').id!, key());
      expect(released.status, 'CLEANING');
      final t = await endpoints.bed.transferBed(doc, g5.id!, bed('ICU-1').id!, key());
      expect(t.status, 'OCCUPIED');
      expect((await Bed.db.findById(s, g5.id!))!.status, 'CLEANING');

      final maint = await endpoints.bed.setBedMaintenance(doc, bed('ICU-2').id!, true, key());
      expect(maint.status, 'MAINTENANCE');

      final ward = await endpoints.bed.saveWard(doc, null, br.id!, 'Maternity', 'maternity', key());
      final m1 = await endpoints.bed.addBed(doc, ward.id!, 'M-1', key());
      await expectLater(endpoints.bed.addBed(doc, ward.id!, 'g-1', key()), failsWith('INVALID_INPUT'));
      final p3 = await endpoints.staffQueue.addWalkIn(doc, br.id!, er.id!, 'Hira', null, null, key());
      final held = await endpoints.bed.reserveBed(doc, m1.id!, p3.id!, key());
      expect(held.status, 'RESERVED');
      expect((await endpoints.bed.cancelReservation(doc, m1.id!, key())).status, 'AVAILABLE');

      final report = await endpoints.report.reportData(doc, br.id!, DateTime.now(), DateTime.now());
      expect(report.hasBeds, isTrue);
      expect(report.stays, isNotEmpty);
    });

    test('beds need the module and the right role', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      await expectLater(endpoints.bed.bedBoard(await signedIn(sb, '03000000001'), demo.branch.id!), failsWith('FORBIDDEN'));
      final s = sb.build();
      final biz = (await Business.db.findFirstRow(s, where: (t) => t.slug.equals('green-valley-hospital')))!;
      final br = (await Branch.db.findFirstRow(s, where: (t) => t.businessId.equals(biz.id!)))!;
      final admin = await signedIn(sb, '03000000003');
      await endpoints.setup.inviteStaff(admin, biz.id!, '03334445555', 'staff', null, false, key());
      final nurse = await signedIn(sb, '03334445555');
      expect(await endpoints.bed.bedBoard(nurse, br.id!), isNotEmpty, reason: 'any staff can read');
      await expectLater(endpoints.bed.admissionCandidates(nurse, br.id!), failsWith('FORBIDDEN'));
      await endpoints.setup.inviteStaff(admin, biz.id!, '03334445555', 'staff', null, true, key());
      expect(await endpoints.bed.admissionCandidates(nurse, br.id!), isA<List>());
    });
  });
}
