import 'package:queue_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('queue: join, call next, act', (sb, endpoints) {
    setUpAll(initAuth);
    var n = 0;
    String key() => 'k${n++}-${DateTime.now().microsecondsSinceEpoch}';

    test('customers join with increasing tokens; staff call in order and serve', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final ali = await signedIn(sb, '03011111111');
      final sara = await signedIn(sb, '03022222222');
      final staff = await signedIn(sb, '03000000001');

      final joinKey = key();
      final a = await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, joinKey);
      expect(a.status, 'WAITING');
      expect(a.tokenNo, 1);
      expect(a.etaMinAtJoin, isNotNull);
      final again = await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, joinKey);
      expect(again.id, a.id, reason: 'idempotent retry');
      await expectLater(
        endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key()),
        failsWith('ALREADY_HAS_ACTIVE_TICKET'),
      );
      final b = await endpoints.queue.joinQueue(sara, demo.branch.id!, demo.haircut.id!, null, key());
      expect(b.tokenNo, 2);

      final pos = await endpoints.queue.position(sara, b.id!);
      expect(pos.peopleAhead, 1);
      expect(pos.estimateMaxMinutes, greaterThan(0));
      await expectLater(endpoints.queue.position(ali, b.id!), failsWith('FORBIDDEN'));

      // Customers can't call; staff can.
      await expectLater(endpoints.staffQueue.callNext(ali, demo.chair1.id!, key()), failsWith('FORBIDDEN'));
      final called = await endpoints.staffQueue.callNext(staff, demo.chair1.id!, key());
      expect(called.id, a.id);
      expect(called.status, 'CALLED');
      await expectLater(endpoints.staffQueue.callNext(staff, demo.chair1.id!, key()), failsWith('COUNTER_BUSY'));
      await expectLater(endpoints.staffQueue.callNext(staff, demo.chair2.id!, key()), failsWith('INVALID_TRANSITION'));

      await endpoints.staffQueue.act(staff, a.id!, 'start', key());
      final done = await endpoints.staffQueue.act(staff, a.id!, 'complete', key());
      expect(done.status, 'COMPLETED');
      await expectLater(endpoints.staffQueue.act(staff, a.id!, 'start', key()), failsWith('INVALID_TRANSITION'));

      expect((await endpoints.staffQueue.callNext(staff, demo.chair1.id!, key())).id, b.id);
      expect((await endpoints.queue.myActiveTickets(ali)), isEmpty);

      // Every change left an audit row.
      final events = await TicketEvent.db.find(sb.build(), where: (t) => t.ticketId.equals(a.id!), orderBy: (t) => t.id);
      expect(events.map((e) => e.action), ['join', 'call', 'start', 'complete']);
    });

    test('other businesses cannot touch the queue (tenant check)', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final ali = await signedIn(sb, '03011111111');
      final clinicAdmin = await signedIn(sb, '03000000002');
      final t = await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key());
      await expectLater(endpoints.staffQueue.callNext(clinicAdmin, demo.chair1.id!, key()), failsWith('FORBIDDEN'));
      await expectLater(endpoints.staffQueue.act(clinicAdmin, t.id!, 'no_show', key()), failsWith('FORBIDDEN'));
      await expectLater(endpoints.staffQueue.board(clinicAdmin, demo.branch.id!), failsWith('FORBIDDEN'));
    });

    test('a held ticket (Need 5 more minutes) is not called, even alone', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final ali = await signedIn(sb, '03011111111');
      final staff = await signedIn(sb, '03000000001');
      final t = await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key());
      await Ticket.db.updateRow(sb.build(), t.copyWith(heldUntil: DateTime.now().toUtc().add(const Duration(minutes: 5))));
      await expectLater(endpoints.staffQueue.callNext(staff, demo.chair1.id!, key()), failsWith('QUEUE_EMPTY'));
    });

    test('customers cancel only their own ticket', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final ali = await signedIn(sb, '03011111111');
      final sara = await signedIn(sb, '03022222222');
      final t = await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key());
      await expectLater(endpoints.queue.cancel(sara, t.id!, key()), failsWith('FORBIDDEN'));
      expect((await endpoints.queue.cancel(ali, t.id!, key())).status, 'CANCELLED');
    });

    test('signed-out calls are refused', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      await expectLater(
        endpoints.queue.joinQueue(sb, demo.branch.id!, demo.haircut.id!, null, key()),
        throwsA(anything),
      );
    });
  });
}
