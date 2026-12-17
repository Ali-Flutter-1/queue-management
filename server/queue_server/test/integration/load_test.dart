import 'package:queue_server/src/business/db_guards.dart';
import 'package:queue_server/src/generated/protocol.dart';
import 'package:serverpod/serverpod.dart';
import 'package:test/test.dart';

import 'helpers.dart';
import 'test_tools/serverpod_test_tools.dart';

/// Load and race tests (ADR-048). Real transactions (no rollback wrapper) so
/// row locks and unique indexes actually contend. Each test cleans up the rows
/// it made.
void main() {
  withServerpod('load and races (FLOW.md §5, FR-12, FR-20)', rollbackDatabase: RollbackDatabase.disabled,
      (sb, endpoints) {
    setUpAll(initAuth);
    var n = 0;
    String key() => 'l${n++}-${DateTime.now().microsecondsSinceEpoch}';

    /// Deletes tickets (and what hangs off them) in [branchIds].
    Future<void> wipeTickets(Set<int> branchIds) async {
      final s = sb.build();
      final ids = {
        for (final t in await Ticket.db.find(s, where: (t) => t.branchId.inSet(branchIds))) t.id!,
      };
      await IdempotencyRecord.db.deleteWhere(s, where: (t) => Constant.bool(true));
      if (ids.isEmpty) return;
      await BedWaitlistEntry.db.deleteWhere(s, where: (t) => t.ticketId.inSet(ids));
      await BedAllocation.db.deleteWhere(s, where: (t) => t.ticketId.inSet(ids));
      await OutboundMessage.db.deleteWhere(s, where: (t) => t.ticketId.inSet(ids));
      await IssueReport.db.deleteWhere(s, where: (t) => t.ticketId.inSet(ids));
      await TicketEvent.db.deleteWhere(s, where: (t) => t.ticketId.inSet(ids));
      await Ticket.db.deleteWhere(s, where: (t) => t.id.inSet(ids));
    }

    late Demo demo;
    setUp(() async {
      await seed(sb);
      demo = await Demo.load(sb);
      await wipeTickets({demo.branch.id!});
    });
    tearDown(() async {
      await wipeTickets({demo.branch.id!});
      await Counter.db.updateRow(sb.build(), (await Demo.load(sb)).chair2.copyWith(status: 'closed'));
    });

    test('guards exist in the database', () async {
      expect(await ensureDbGuards(sb.build()), isEmpty, reason: 'every guard created (or already there)');
      final rows = await sb.build().db.unsafeQuery("SELECT indexname FROM pg_indexes WHERE indexname LIKE '%one_%'");
      expect(rows.map((r) => r[0]).toSet(), containsAll(dbGuards.map((g) => g.$1)));
    });

    test('the database refuses a second active ticket even if code skipped the check', () async {
      final p = await signedIn(sb, '03140001000');
      final t = await endpoints.queue.joinQueue(p, demo.branch.id!, demo.haircut.id!, null, key());
      final copy = t.copyWith(id: null, tokenNo: t.tokenNo + 100);
      await expectLater(
        Ticket.db.insertRow(sb.build(), copy),
        throwsA(isA<DatabaseQueryException>()
            .having((e) => e.constraintName, 'constraint', 'ticket_one_active_per_customer')),
      );
    });

    test('one customer joining two branches of one business at once gets one ticket (FR-12)', () async {
      final s = sb.build();
      final second = await Branch.db.insertRow(s, demo.branch.copyWith(id: null, name: 'Load test branch'));
      final cut2 = await Service.db.insertRow(s, demo.haircut.copyWith(id: null, branchId: second.id!));
      addTearDown(() async {
        await wipeTickets({second.id!});
        await Service.db.deleteRow(sb.build(), cut2);
        await Branch.db.deleteRow(sb.build(), second);
      });

      for (var round = 0; round < 5; round++) {
        final p = await signedIn(sb, '0315000${1000 + round}');
        final results = await Future.wait([
          endpoints.queue.joinQueue(p, demo.branch.id!, demo.haircut.id!, null, key()).then<Object>((t) => t,
              onError: (Object e) => e),
          endpoints.queue.joinQueue(p, second.id!, cut2.id!, null, key()).then<Object>((t) => t,
              onError: (Object e) => e),
        ]);
        expect(results.whereType<Ticket>(), hasLength(1), reason: 'round $round: $results');
        expect(results.whereType<AppException>().single.code, 'ALREADY_HAS_ACTIVE_TICKET');
      }
    });

    test('two staff putting two patients in one bed at once: one wins, one gets BED_TAKEN', () async {
      final s = sb.build();
      final biz = (await Business.db.findFirstRow(s, where: (t) => t.slug.equals('green-valley-hospital')))!;
      final br = (await Branch.db.findFirstRow(s, where: (t) => t.businessId.equals(biz.id!)))!;
      final er = (await Service.db.findFirstRow(s, where: (t) => t.name.equals('Emergency')))!;
      final ward = await Ward.db.insertRow(s, Ward(businessId: biz.id!, branchId: br.id!, name: 'Load ward', type: 'general'));
      final bed = await Bed.db.insertRow(s, Bed(businessId: biz.id!, wardId: ward.id!, label: 'LT-1', status: 'AVAILABLE'));
      final before = {for (final t in await Ticket.db.find(s, where: (t) => t.branchId.equals(br.id!))) t.id!};
      addTearDown(() async {
        final s = sb.build();
        final mine = {
          for (final t in await Ticket.db.find(s, where: (t) => t.branchId.equals(br.id!)))
            if (!before.contains(t.id)) t.id!,
        };
        if (mine.isNotEmpty) {
          await BedAllocation.db.deleteWhere(s, where: (t) => t.ticketId.inSet(mine));
          await TicketEvent.db.deleteWhere(s, where: (t) => t.ticketId.inSet(mine));
          await OutboundMessage.db.deleteWhere(s, where: (t) => t.ticketId.inSet(mine));
          await Ticket.db.deleteWhere(s, where: (t) => t.id.inSet(mine));
        }
        await Bed.db.deleteWhere(s, where: (t) => t.wardId.equals(ward.id!));
        await Ward.db.deleteRow(s, ward);
      });

      final doc1 = await signedIn(sb, '03000000003');
      final doc2 = await signedIn(sb, '03000000003');
      final a = await endpoints.staffQueue.addWalkIn(doc1, br.id!, er.id!, 'Load A', null, null, key());
      final b = await endpoints.staffQueue.addWalkIn(doc1, br.id!, er.id!, 'Load B', null, null, key());
      final results = await Future.wait([
        endpoints.bed.assignBed(doc1, bed.id!, a.id!, key()).then<Object>((x) => x, onError: (Object e) => e),
        endpoints.bed.assignBed(doc2, bed.id!, b.id!, key()).then<Object>((x) => x, onError: (Object e) => e),
      ]);
      expect(results.whereType<Bed>(), hasLength(1), reason: '$results');
      expect(results.whereType<AppException>().single.code, 'BED_TAKEN');
      final open = await BedAllocation.db.find(sb.build(), where: (t) => t.bedId.equals(bed.id!) & t.endedAt.equals(null));
      expect(open, hasLength(1));
    });

    test('busy morning: 40 joins while two counters call and serve; the queue stays consistent', () async {
      await Counter.db.updateRow(sb.build(), demo.chair2.copyWith(status: 'open'));
      // The demo caps Haircut at 30 waiting; this test wants 40 in the door.
      await Service.db.updateRow(sb.build(), demo.haircut.copyWith(maxQueue: null));
      addTearDown(() => Service.db.updateRow(sb.build(), demo.haircut));
      final staff1 = await signedIn(sb, '03000000001');
      final staff2 = await signedIn(sb, '03000000001');
      final people = [for (var i = 0; i < 40; i++) await signedIn(sb, '0316000${1000 + i}')];

      final served = <int, List<int>>{demo.chair1.id!: [], demo.chair2.id!: []};
      var joining = true;
      Future<void> counterLoop(TestSessionBuilder staff, int counterId) async {
        var idle = 0;
        while (joining || idle < 3) {
          try {
            final t = await endpoints.staffQueue.callNext(staff, counterId, key());
            idle = 0;
            await endpoints.staffQueue.act(staff, t.id!, 'start', key());
            await endpoints.staffQueue.act(staff, t.id!, 'complete', key());
            served[counterId]!.add(t.id!);
          } on AppException catch (e) {
            if (e.code != 'QUEUE_EMPTY') rethrow;
            idle++;
            await Future<void>.delayed(const Duration(milliseconds: 20));
          }
        }
      }

      final sw = Stopwatch()..start();
      final counters = [counterLoop(staff1, demo.chair1.id!), counterLoop(staff2, demo.chair2.id!)];
      final joined = await Future.wait([
        for (final p in people) endpoints.queue.joinQueue(p, demo.branch.id!, demo.haircut.id!, null, key()),
      ]);
      joining = false;
      await Future.wait(counters);
      sw.stop();

      // Every join got its own token, 1..40.
      expect(joined.map((t) => t.tokenNo).toSet(), {for (var i = 1; i <= 40; i++) i});
      // Everyone was served exactly once, by exactly one counter.
      final all = [...served[demo.chair1.id!]!, ...served[demo.chair2.id!]!];
      expect(all.toSet(), joined.map((t) => t.id!).toSet());
      expect(all, hasLength(40), reason: 'nobody served twice');
      // Stored state agrees, and every step left an audit row.
      final rows = await Ticket.db.find(sb.build(), where: (t) => t.branchId.equals(demo.branch.id!));
      expect(rows.every((t) => t.status == 'COMPLETED'), isTrue);
      for (final t in rows) {
        final events = await TicketEvent.db.find(sb.build(), where: (e) => e.ticketId.equals(t.id!));
        expect(events.map((e) => e.action).toSet(), containsAll(['join', 'call', 'start', 'complete']),
            reason: 'ticket ${t.tokenNo}');
      }
      // ignore: avoid_print
      print('busy morning: 40 joins + 120 staff actions in ${sw.elapsedMilliseconds} ms '
          '(chair 1 served ${served[demo.chair1.id!]!.length}, chair 2 ${served[demo.chair2.id!]!.length})');
    });
  });
}
