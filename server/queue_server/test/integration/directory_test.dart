import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('directory: me, search, branch page, staff lookups', (sb, endpoints) {
    setUpAll(initAuth);
    var n = 0;
    String key() => 'd${n++}-${DateTime.now().microsecondsSinceEpoch}';

    test('me lists memberships; customers have none', () async {
      await seed(sb);
      final admin = await endpoints.account.me(await signedIn(sb, '03000000001'));
      expect(admin.phone, '03000000001');
      expect(admin.memberships.single.role, 'business_admin');
      final customer = await endpoints.account.me(await signedIn(sb, '03011111111'));
      expect(customer.memberships, isEmpty);
      expect(customer.isPlatformAdmin, isFalse);
      expect((await endpoints.account.me(await signedIn(sb, '03000000009'))).isPlatformAdmin, isTrue);
    });

    test('search and branch page show counts, never other customers', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final ali = await signedIn(sb, '03011111111');
      await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key());

      final all = await endpoints.discovery.search(sb, null, null);
      expect(all.map((c) => c.business.slug), containsAll(['fade-barbers', 'city-clinic']));
      final fade = all.firstWhere((c) => c.business.slug == 'fade-barbers');
      expect(fade.waitingCount, 1);
      expect(fade.branch.address, isNotEmpty);
      expect(fade.estimateMaxMinutes, greaterThan(0));
      expect((await endpoints.discovery.search(sb, 'clinic', null)).single.business.slug, 'city-clinic');
      expect((await endpoints.discovery.search(sb, null, 'hospital')).single.business.slug, 'green-valley-hospital');
      expect(await endpoints.discovery.search(sb, null, 'bank'), isEmpty);

      final page = await endpoints.discovery.branchDetails(sb, demo.branch.id!);
      final haircut = page.services.firstWhere((x) => x.service.id == demo.haircut.id);
      expect(haircut.waitingCount, 1);
      expect(haircut.openCounters, 1);
      await expectLater(endpoints.discovery.branchDetails(sb, 999999), failsWith('NOT_FOUND'));
    });

    test('staff see their branches; board names are masked phones', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final staff = await signedIn(sb, '03000000001');
      final ali = await signedIn(sb, '03011111111');
      await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key());

      final mine = await endpoints.staffQueue.myBranches(staff);
      expect(mine.single.branch.id, demo.branch.id);
      expect(mine.single.role, 'business_admin');
      expect(await endpoints.staffQueue.myBranches(ali), isEmpty);
      expect((await endpoints.staffQueue.services(staff, demo.branch.id!)).length, 2);
      expect((await endpoints.staffQueue.counters(staff, demo.branch.id!)).length, 2);
      await expectLater(endpoints.staffQueue.counters(ali, demo.branch.id!), failsWith('FORBIDDEN'));

      final row = (await endpoints.staffQueue.board(staff, demo.branch.id!)).single;
      expect(row.displayName, '0301•••11');
      expect(row.serviceName, 'Haircut');

      final paused = await endpoints.staffQueue.setCounterStatus(staff, demo.chair1.id!, 'paused', key());
      expect(paused.status, 'paused');
      await expectLater(endpoints.staffQueue.setCounterStatus(ali, demo.chair1.id!, 'open', key()), failsWith('FORBIDDEN'));
      await endpoints.staffQueue.setCounterStatus(staff, demo.chair1.id!, 'open', key());
    });
  });
}
