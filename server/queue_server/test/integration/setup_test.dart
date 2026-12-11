import 'package:queue_domain/schedule.dart' as d;
import 'package:queue_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('setup: register, approve, services, hours, staff, display', (sb, endpoints) {
    setUpAll(initAuth);
    var n = 0;
    String key() => 's${n++}-${DateTime.now().microsecondsSinceEpoch}';

    test('registration is pending until the platform admin approves it', () async {
      await seed(sb);
      final owner = await signedIn(sb, '03045555555');
      final biz = await endpoints.setup
          .registerBusiness(owner, 'Sharp Cuts', 'barber', 'DHA', 'Phase 5, Lahore', 31.47, 74.41, key());
      expect(biz.status, 'pending');
      expect(biz.slug, 'sharp-cuts');
      expect(await endpoints.discovery.search(sb, 'sharp', null), isEmpty);
      expect((await endpoints.account.me(owner)).memberships.single.role, 'business_admin');

      await expectLater(endpoints.admin.overview(owner), failsWith('FORBIDDEN'));
      final admin = await signedIn(sb, '03000000009');
      final pending = await endpoints.admin.businesses(admin, 'pending');
      expect(pending.single.ownerPhone, '03045555555');
      expect(pending.single.address, 'Phase 5, Lahore');
      await endpoints.admin.setBusinessStatus(admin, biz.id!, 'approved', key());
      expect((await endpoints.discovery.search(sb, 'sharp', null)).single.business.name, 'Sharp Cuts');
      final overview = await endpoints.admin.overview(admin);
      expect(overview.approvedBusinesses, 4);
      expect(overview.businessesByType['barber'], 2);
    });

    test('services, counters, hours and settings; closed branches refuse joins', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final admin = await signedIn(sb, '03000000001');
      final ali = await signedIn(sb, '03011111111');

      final svc = await endpoints.setup.saveService(
          admin,
          Service(businessId: 0, branchId: demo.branch.id!, name: 'Shave', avgMinutes: 15, price: 300),
          key());
      expect(svc.businessId, demo.branch.businessId, reason: 'server sets the tenant');
      final c = await endpoints.setup.saveCounter(admin, null, demo.branch.id!, 'Chair 3', 'chair', [svc.id!], key());
      expect(c.status, 'closed');
      await expectLater(
          endpoints.setup.saveCounter(admin, null, demo.branch.id!, 'X', 'chair', [999999], key()), failsWith('INVALID_INPUT'));
      await expectLater(endpoints.setup.servicesOf(ali, demo.branch.id!), failsWith('FORBIDDEN'));

      final closed = d.BranchSchedule(week: [for (var w = 1; w <= 7; w++) d.DayHours(weekday: w)]);
      await endpoints.setup.saveSchedule(admin, demo.branch.id!, d.encodeSchedule(closed), key());
      expect((await endpoints.discovery.branchDetails(sb, demo.branch.id!)).isOpenNow, isFalse);
      await expectLater(endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key()),
          failsWith('BRANCH_CLOSED'));
      // Staff may still add walk-ins.
      await endpoints.staffQueue.addWalkIn(admin, demo.branch.id!, demo.haircut.id!, 'Zain', null, null, key());

      final b = await endpoints.setup.saveBranchSettings(admin, demo.branch.id!, true, 7, true, 'auto', 'sms', 2, key());
      expect([b.requireCheckIn, b.noShowMinutes, b.customerChoosesStaff, b.assignmentMode, b.notifyChannel, b.nearTurnAt],
          [true, 7, true, 'auto', 'sms', 2]);
      await expectLater(endpoints.setup.saveBranchSettings(admin, demo.branch.id!, true, 7, null, null, null, 4, key()),
          failsWith('INVALID_INPUT'));
    });

    test('staff invites, last admin, public link, display board', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final admin = await signedIn(sb, '03000000001');
      final bizId = demo.branch.businessId;

      await endpoints.setup.inviteStaff(admin, bizId, '+92 333 1234567', 'staff', null, false, key());
      var staff = await endpoints.setup.staffOf(admin, bizId);
      final invited = staff.firstWhere((m) => m.phone == '03331234567');
      expect(invited.isPending, isTrue);
      await expectLater(endpoints.setup.removeStaff(admin, bizId, '03000000001', key()), failsWith('LAST_ADMIN'));
      final barber = await signedIn(sb, '03331234567');
      expect((await endpoints.staffQueue.myBranches(barber)).single.role, 'staff');
      await expectLater(endpoints.setup.staffOf(barber, bizId), failsWith('FORBIDDEN'));
      await endpoints.setup.removeStaff(admin, bizId, '03331234567', key());
      expect(await endpoints.staffQueue.myBranches(barber), isEmpty);

      await expectLater(endpoints.setup.savePublicProfile(admin, bizId, 'city-clinic', true, key()), failsWith('SLUG_TAKEN'));
      await endpoints.setup.savePublicProfile(admin, bizId, 'fade-lahore', false, key());
      expect((await endpoints.discovery.businessPage(sb, 'fade-lahore')).branch.id, demo.branch.id);
      expect(await endpoints.discovery.search(sb, 'fade', null), isEmpty, reason: 'unlisted');

      final ali = await signedIn(sb, '03011111111');
      await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key());
      final token = await endpoints.setup.displayToken(admin, demo.branch.id!);
      expect(await endpoints.setup.displayToken(admin, demo.branch.id!), token);
      final board = await endpoints.guest.displayBoard(sb, demo.branch.id!, token);
      expect(board.upNext, [1]);
      expect(board.waitingCount, 1);
      final rotated = await endpoints.setup.rotateDisplayToken(admin, demo.branch.id!, key());
      await expectLater(endpoints.guest.displayBoard(sb, demo.branch.id!, token), failsWith('FORBIDDEN'));
      expect((await endpoints.guest.displayBoard(sb, demo.branch.id!, rotated)).businessName, 'Fade Barbers');
    });
  });
}
