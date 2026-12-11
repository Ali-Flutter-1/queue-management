import 'package:queue_server/src/business/branch_ctx.dart';
import 'package:queue_server/src/business/core.dart';
import 'package:queue_server/src/generated/protocol.dart';
import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('tickets: staff actions, guests, appointments, jobs', (sb, endpoints) {
    setUpAll(initAuth);
    final realClock = serverClock;
    tearDown(() => serverClock = realClock);
    var n = 0;
    String key() => 't${n++}-${DateTime.now().microsecondsSinceEpoch}';

    Future<Branch> branchOf(String slug) async {
      final s = sb.build();
      final b = (await Business.db.findFirstRow(s, where: (t) => t.slug.equals(slug)))!;
      return (await Branch.db.findFirstRow(s, where: (t) => t.businessId.equals(b.id!)))!;
    }

    test('walk-ins, manual call, transfer, counter totals', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final staff = await signedIn(sb, '03000000001');
      final beard = (await endpoints.staffQueue.services(staff, demo.branch.id!)).firstWhere((x) => x.name == 'Beard trim');

      final a = await endpoints.staffQueue.addWalkIn(staff, demo.branch.id!, demo.haircut.id!, 'Bilal', null, null, key());
      final b = await endpoints.staffQueue.addWalkIn(staff, demo.branch.id!, demo.haircut.id!, 'Sara', null, demo.chair2.id, key());
      expect(a.source, 'staff');
      expect((await endpoints.staffQueue.board(staff, demo.branch.id!)).last.preferredCounterName, 'Chair 2');
      await expectLater(endpoints.staffQueue.callTicket(staff, demo.chair1.id!, b.id!, key()), failsWith('WRONG_COUNTER'));

      await endpoints.staffQueue.callTicket(staff, demo.chair1.id!, a.id!, key());
      await endpoints.staffQueue.act(staff, a.id!, 'start', key());
      final moved = await endpoints.staffQueue.transfer(staff, a.id!, beard.id!, key());
      expect(moved.serviceId, beard.id);
      expect(moved.status, 'WAITING');
      final called = await endpoints.staffQueue.callTicket(staff, demo.chair1.id!, a.id!, key());
      expect(called.status, 'CALLED');
      await endpoints.staffQueue.act(staff, a.id!, 'start', key());
      await endpoints.staffQueue.act(staff, a.id!, 'complete', key());
      final day = await endpoints.staffQueue.counterToday(staff, demo.chair1.id!);
      expect(day.served, 1);
      expect(day.revenue, 400);
      await expectLater(endpoints.staffQueue.setPriority(staff, b.id!, 1, key()), failsWith('FORBIDDEN'),
          reason: 'triage is hospital-only');
    });

    test('hospital triage and urgent flag; held tickets are skipped', () async {
      await seed(sb);
      final hospital = await branchOf('green-valley-hospital');
      final s = sb.build();
      final er = (await Service.db.findFirstRow(s, where: (t) => t.name.equals('Emergency')))!;
      final bay = (await Counter.db.findFirstRow(s, where: (t) => t.name.equals('ER Bay 1')))!;
      final doc = await signedIn(sb, '03000000003');
      final p1 = await signedIn(sb, '03011111111');
      final p2 = await signedIn(sb, '03022222222');
      final t1 = await endpoints.queue.joinQueue(p1, hospital.id!, er.id!, null, key());
      final t2 = await endpoints.queue.joinQueue(p2, hospital.id!, er.id!, null, key());
      expect((await endpoints.queue.position(p2, t2.id!)).triageEnabled, isTrue);
      expect((await endpoints.queue.flagUrgent(p2, t2.id!, key())).urgentFlag, isTrue);
      await endpoints.staffQueue.setPriority(doc, t2.id!, 1, key());
      expect((await endpoints.staffQueue.callNext(doc, bay.id!, key())).id, t2.id, reason: 'most urgent first');
      await endpoints.staffQueue.act(doc, t2.id!, 'no_show', key());

      final held = await endpoints.queue.pushBack(p1, t1.id!, key());
      expect(held.heldUntil, isNotNull);
      await expectLater(endpoints.queue.pushBack(p1, t1.id!, key()), failsWith('INVALID_TRANSITION'), reason: 'once only');
      await expectLater(endpoints.staffQueue.callNext(doc, bay.id!, key()), failsWith('QUEUE_EMPTY'));
    });

    test('check-in codes, guests by link, issue reports, history, saved places', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final admin = await signedIn(sb, '03000000001');
      await endpoints.setup.saveBranchSettings(admin, demo.branch.id!, true, 10, null, null, null, null, key());
      final ali = await signedIn(sb, '03011111111');
      final t = await endpoints.queue.joinQueue(ali, demo.branch.id!, demo.haircut.id!, null, key());
      expect((await endpoints.queue.position(ali, t.id!)).requiresCheckIn, isTrue);
      await expectLater(endpoints.staffQueue.callNext(admin, demo.chair1.id!, key()), failsWith('QUEUE_EMPTY'));
      await expectLater(endpoints.queue.checkIn(ali, t.id!, 'ZZZZZZ', key()), failsWith('INVALID_CHECK_IN_CODE'));
      final display = await endpoints.guest.displayBoard(
          sb, demo.branch.id!, await endpoints.setup.displayToken(admin, demo.branch.id!));
      final checked = await endpoints.queue.checkIn(ali, t.id!, display.checkInPayload!, key());
      expect(checked.checkedInAt, isNotNull);

      // Guest without the app (FR-25).
      final g = await endpoints.guest.join(sb, demo.branch.id!, demo.haircut.id!, 'Hina', '0300 7654321', null, key());
      expect(g.ticket.source, 'web');
      expect((await endpoints.guest.position(sb, g.ticket.id!, g.accessToken)).peopleAhead, 1);
      await expectLater(endpoints.guest.position(sb, g.ticket.id!, 'wrong'), failsWith('FORBIDDEN'));
      await expectLater(
          endpoints.guest.join(sb, demo.branch.id!, demo.haircut.id!, 'Hina', '03007654321', null, key()),
          failsWith('ALREADY_HAS_ACTIVE_TICKET'));
      await endpoints.guest.reportIssue(sb, g.ticket.id!, g.accessToken, 'WRONG_WAIT', 'too slow', key());
      await expectLater(endpoints.guest.reportIssue(sb, g.ticket.id!, g.accessToken, 'OTHER', null, key()),
          failsWith('ALREADY_REPORTED'));
      final cancelled = await endpoints.guest.cancel(sb, g.ticket.id!, g.accessToken, key());
      expect(cancelled.status, 'CANCELLED');
      final today = DateTime.now();
      final reports = await endpoints.report.customerReports(admin, demo.branch.id!, today, today);
      expect(reports.single.note, 'too slow');

      await endpoints.queue.cancel(ali, t.id!, key());
      final history = await endpoints.queue.myHistory(ali, 10);
      expect(history.single.serviceName, 'Haircut');
      expect(history.single.businessName, 'Fade Barbers');

      await endpoints.queue.setSaved(ali, demo.branch.id!, true);
      await endpoints.queue.setSaved(ali, demo.branch.id!, true);
      expect((await endpoints.queue.savedPlaces(ali)).single.branch.id, demo.branch.id);
      await endpoints.queue.setSaved(ali, demo.branch.id!, false);
      expect(await endpoints.queue.savedPlaces(ali), isEmpty);
      await expectLater(endpoints.queue.setSaved(ali, 999999, true), failsWith('NOT_FOUND'));
    });

    test('auto assignment and the message outbox', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final admin = await signedIn(sb, '03000000001');
      await endpoints.setup.saveBranchSettings(admin, demo.branch.id!, false, 10, null, 'auto', 'whatsapp', null, key());
      final w = await endpoints.staffQueue.addWalkIn(admin, demo.branch.id!, demo.haircut.id!, 'Bilal', '03001112222', null, key());
      final row = (await endpoints.staffQueue.board(admin, demo.branch.id!)).single;
      expect(row.ticket.id, w.id);
      expect(row.ticket.status, 'CALLED', reason: 'the free open chair got them at once');
      final log = await endpoints.setup.messageLog(
          admin, demo.branch.id!, DateTime.now().subtract(const Duration(hours: 1)), DateTime.now().add(const Duration(hours: 1)));
      // Called at once, so "confirmed" was never due (same as the demo backend).
      expect(log.map((m) => m.type).toSet(), {'YOUR_TURN'});
      expect(log.first.channel, 'WHATSAPP');
      expect(log.first.to, '0300•••22', reason: 'masked');
    });

    test('appointments: slots, book, reschedule; timed job activates and no-shows', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final ali = await signedIn(sb, '03011111111');
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final day = DateTime(tomorrow.year, tomorrow.month, tomorrow.day);
      final slots = await endpoints.queue.slots(ali, demo.branch.id!, demo.haircut.id!, day);
      expect(slots, isNotEmpty);
      expect(slots.first.remaining, 1);
      final booked = await endpoints.queue.bookAppointment(ali, demo.branch.id!, demo.haircut.id!, slots[20].start, key());
      expect(booked.status, 'BOOKED');
      expect(booked.tokenNo, 1);
      final again = await endpoints.queue.slots(ali, demo.branch.id!, demo.haircut.id!, day);
      expect(again[20].remaining, 0);
      final bob = await signedIn(sb, '03022222222');
      await expectLater(endpoints.queue.bookAppointment(bob, demo.branch.id!, demo.haircut.id!, slots[20].start, key()),
          failsWith('SLOT_UNAVAILABLE'));
      final moved = await endpoints.queue.reschedule(ali, booked.id!, slots[22].start, key());
      expect(moved.slotTime, slots[22].start);

      // Jump to 10 minutes before the slot: the job puts it in today's line.
      serverClock = () => slots[22].start.subtract(const Duration(minutes: 10));
      await runTimedJobs(sb.build());
      var t = (await Ticket.db.findById(sb.build(), booked.id!))!;
      expect(t.status, 'WAITING');
      final staff = await signedIn(sb, '03000000001');
      final called = await endpoints.staffQueue.callNext(staff, demo.chair1.id!, key());
      expect(called.id, booked.id);
      // Not served within the no-show minutes: the job marks it NO_SHOW.
      serverClock = () => slots[22].start.add(const Duration(minutes: 30));
      await runTimedJobs(sb.build());
      t = (await Ticket.db.findById(sb.build(), booked.id!))!;
      expect(t.status, 'NO_SHOW');
    });

    test('report data has no names or phones', () async {
      await seed(sb);
      final demo = await Demo.load(sb);
      final admin = await signedIn(sb, '03000000001');
      await endpoints.staffQueue.addWalkIn(admin, demo.branch.id!, demo.haircut.id!, 'Bilal', '03001112222', null, key());
      final now = DateTime.now();
      final data = await endpoints.report.reportData(admin, demo.branch.id!, now.subtract(const Duration(days: 6)), now);
      expect(data.tickets.single.walkInName, '-');
      expect(data.tickets.single.walkInPhone, isNull);
      expect(data.services.length, 2);
      expect(data.hasBeds, isFalse);
      await expectLater(
          endpoints.report.reportData(admin, demo.branch.id!, now.subtract(const Duration(days: 200)), now),
          failsWith('INVALID_INPUT'));
      await expectLater(endpoints.report.reportData(await signedIn(sb, '03011111111'), demo.branch.id!, now, now),
          failsWith('FORBIDDEN'));
    });
  });
}
