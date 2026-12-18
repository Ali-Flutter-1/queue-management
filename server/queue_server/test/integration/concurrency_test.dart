import 'package:queue_server/src/business/phone_auth.dart';
import 'package:queue_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Real transactions (no rollback wrapper), so row locks actually contend.
void main() {
  withServerpod('concurrency (FLOW.md §5)', rollbackDatabase: RollbackDatabase.disabled, (sb, endpoints) {
    setUpAll(initAuth);
    var n = 0;
    String key() => 'c${n++}-${DateTime.now().microsecondsSinceEpoch}';

    /// Removes Fade Barbers' tickets (this test's), keeping the other demo data.
    Future<void> wipe() async {
      final s = sb.build();
      final demo = await Demo.load(sb);
      final ids = {
        for (final t in await Ticket.db.find(s, where: (t) => t.branchId.equals(demo.branch.id!))) t.id!,
      };
      await IdempotencyRecord.db.deleteWhere(s, where: (t) => Constant.bool(true));
      if (ids.isEmpty) return;
      await OutboundMessage.db.deleteWhere(s, where: (t) => t.ticketId.inSet(ids));
      await IssueReport.db.deleteWhere(s, where: (t) => t.ticketId.inSet(ids));
      await TicketEvent.db.deleteWhere(s, where: (t) => t.ticketId.inSet(ids));
      await Ticket.db.deleteWhere(s, where: (t) => t.id.inSet(ids));
    }

    Future<void> closeChair2() async {
      final demo = await Demo.load(sb);
      await Counter.db.updateRow(sb.build(), demo.chair2.copyWith(status: 'closed'));
    }

    setUp(() async {
      await seed(sb);
      await wipe();
    });
    tearDown(() async {
      await wipe();
      await closeChair2();
    });

    test('12 people joining at once get 12 different token numbers', () async {
      final demo = await Demo.load(sb);
      final people = [for (var i = 0; i < 12; i++) await signedIn(sb, '0312000${(1000 + i)}')];
      final tickets = await Future.wait([
        for (final p in people) endpoints.queue.joinQueue(p, demo.branch.id!, demo.haircut.id!, null, key()),
      ]);
      expect(tickets.map((t) => t.tokenNo).toSet(), {for (var i = 1; i <= 12; i++) i});
    });

    test('two counters calling at the same moment get two different customers', () async {
      final demo = await Demo.load(sb);
      await Counter.db.updateRow(sb.build(), demo.chair2.copyWith(status: 'open'));
      final staff = await signedIn(sb, '03000000001');
      for (var i = 0; i < 2; i++) {
        final p = await signedIn(sb, '0313000${1000 + i}');
        await endpoints.queue.joinQueue(p, demo.branch.id!, demo.haircut.id!, null, key());
      }
      final called = await Future.wait([
        endpoints.staffQueue.callNext(staff, demo.chair1.id!, key()),
        endpoints.staffQueue.callNext(staff, demo.chair2.id!, key()),
      ]);
      expect(called[0].id, isNot(called[1].id));
    });

    test('parallel first sign-ins make one person', () async {
      final phone = '0302${DateTime.now().microsecondsSinceEpoch % 10000000}'.padRight(11, '0');
      final results = await Future.wait([
        for (var i = 0; i < 6; i++) findOrCreateUser(sb.build(), phone),
      ]);
      expect(results.map((u) => u.id).toSet(), hasLength(1));
      expect(await AppUser.db.count(sb.build(), where: (t) => t.phone.equals(phone)), 1);
    });
  });
}
