import 'dart:convert';

import 'package:queue_server/src/business/core.dart';
import 'package:queue_server/src/business/phone_auth.dart' show otpMaxRequestsPerIp;
import 'package:queue_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Rules added by the platform / business admin / customer review (ADR-049).
void main() {
  withServerpod('review fixes', (sb, endpoints) {
    setUpAll(initAuth);
    var n = 0;
    String key() => 'r${n++}-${DateTime.now().microsecondsSinceEpoch}';

    test('public search never sends the display token or the owner id', () async {
      await seed(sb);
      final cards = await endpoints.discovery.search(sb, 'fade', null);
      final json = jsonEncode(cards.single.toJsonForProtocol());
      expect(json, isNot(contains('displayToken')));
      expect(json, isNot(contains('ownerUserId')));
    });

    test('only the platform admin changes business status; invalid moves refused; audited', () async {
      await seed(sb);
      final owner = await signedIn(sb, '03046666666');
      final biz = await endpoints.setup
          .registerBusiness(owner, 'Trim Hub', 'barber', 'Gulberg', 'Main Blvd, Lahore', 31.5, 74.3, key());
      await expectLater(endpoints.admin.businesses(owner, 'pending'), failsWith('FORBIDDEN'));
      await expectLater(endpoints.admin.setBusinessStatus(owner, biz.id!, 'approved', key()), failsWith('FORBIDDEN'));

      final admin = await signedIn(sb, '03000000009');
      await endpoints.admin.setBusinessStatus(admin, biz.id!, 'approved', key());
      await expectLater(endpoints.admin.setBusinessStatus(admin, biz.id!, 'pending', key()),
          failsWith('INVALID_TRANSITION'));
      final rows = await AdminAuditEvent.db.find(sb.build(), where: (t) => t.businessId.equals(biz.id!));
      expect(rows.map((r) => '${r.fromValue}>${r.toValue}'), ['pending>approved']);
    });

    test('suspending a business cancels waiting tickets; staff cannot call next', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final customer = await signedIn(sb, '03017777777');
      final t = await endpoints.queue.joinQueue(customer, demo.branch.id!, demo.haircut.id!, null, key());

      final admin = await signedIn(sb, '03000000009');
      await endpoints.admin.setBusinessStatus(admin, demo.branch.businessId, 'suspended', key());
      final after = (await Ticket.db.findById(sb.build(), t.id!))!;
      expect(after.status, 'CANCELLED');
      expect(await endpoints.queue.myActiveTickets(customer), isEmpty);
      final staff = await signedIn(sb, '03000000001');
      await expectLater(endpoints.staffQueue.callNext(staff, demo.chair1.id!, key()), failsWith('BUSINESS_NOT_APPROVED'));
    });

    test('the only admin cannot remove or demote themselves', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final admin = await signedIn(sb, '03000000001');
      final bizId = demo.branch.businessId;
      await expectLater(endpoints.setup.removeStaff(admin, bizId, '03000000001', key()), failsWith('LAST_ADMIN'));
      await expectLater(endpoints.setup.inviteStaff(admin, bizId, '03000000001', 'staff', null, false, key()),
          failsWith('LAST_ADMIN'));
      // A branch-limited admin is not allowed.
      await expectLater(
          endpoints.setup.inviteStaff(admin, bizId, '03018888888', 'business_admin', demo.branch.id, false, key()),
          failsWith('INVALID_INPUT'));
      // With a second admin, the first can step down.
      await endpoints.setup.inviteStaff(admin, bizId, '03018888888', 'business_admin', null, false, key());
      await endpoints.setup.inviteStaff(admin, bizId, '03000000001', 'staff', null, false, key());
    });
    test('overview counts come from the database, per branch local day', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final a = await signedIn(sb, '03019990001');
      final b = await signedIn(sb, '03019990002');
      await endpoints.queue.joinQueue(a, demo.branch.id!, demo.haircut.id!, null, key());
      await endpoints.queue.joinQueue(b, demo.branch.id!, demo.haircut.id!, null, key());
      final admin = await signedIn(sb, '03000000009');
      final o = await endpoints.admin.overview(admin);
      final fade = o.venues.firstWhere((v) => v.branch.id == demo.branch.id);
      expect(fade.waiting, 2);
      expect(fade.totalCounters, 2);
      expect(fade.openCounters, 1);
      expect(o.waitingNow, greaterThanOrEqualTo(2));
      expect(o.pendingApprovals, 0);
    });

    test('guest joins and code requests are limited per address', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      // No queue cap, so only the address limit can refuse.
      await Service.db.updateRow(sb.build(), demo.haircut.copyWith(maxQueue: null));
      testClientIp = '203.0.113.7';
      addTearDown(() => testClientIp = null);
      for (var i = 0; i < guestJoinsPerIp; i++) {
        final g = await endpoints.guest.join(sb, demo.branch.id!, demo.haircut.id!, 'G$i', null, null, key());
        expect(g.ticket.id, isNotNull);
      }
      await expectLater(endpoints.guest.join(sb, demo.branch.id!, demo.haircut.id!, 'Over', null, null, key()),
          failsWith('RATE_LIMITED'));
      // Another address is not affected.
      testClientIp = '203.0.113.8';
      await endpoints.guest.join(sb, demo.branch.id!, demo.haircut.id!, 'Other', null, null, key());

      testClientIp = '198.51.100.1';
      for (var i = 0; i < otpMaxRequestsPerIp; i++) {
        final phone = '0302${(1000000 + i).toString()}';
        await endpoints.phoneAuth.requestCode(sb, phone);
      }
      await expectLater(endpoints.phoneAuth.requestCode(sb, '03029999999'), failsWith('RATE_LIMITED'));
    });

  });
}
