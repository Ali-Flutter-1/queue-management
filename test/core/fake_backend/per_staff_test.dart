import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _branch = FakeBackend.demoBranchId;
const _customer = '03001111111';

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  late FakeBackend backend;
  var n = 0;
  String key() => 'k${n++}';

  setUp(() => backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12)));
  tearDown(() => backend.dispose());

  Future<void> settings({bool choose = true, AssignmentMode mode = AssignmentMode.manual}) =>
      backend.actAs(fakeStaffPhone, () async {
        await backend.saveBranchSettings(_branch,
            requireCheckIn: false, noShowMinutes: 10, customerChoosesStaff: choose, assignmentMode: mode,
            idempotencyKey: key());
        await backend.setCounterStatus('ctr-2', CounterStatus.open, idempotencyKey: key());
      });

  Future<Ticket> joinFor(String? counterId, {String phone = _customer}) async {
    await backend.verifyOtp(phone, fakeOtpCode);
    return backend.joinQueue(
        branchId: _branch, serviceId: 'svc-haircut', preferredCounterId: counterId, idempotencyKey: key());
  }

  group('customer chooses staff (FR-29)', () {
    test('only when the branch allows it', () async {
      expect(joinFor('ctr-2'), _failsWith(AppErrorCode.invalidInput));
      await settings();
      final t = await joinFor('ctr-2');
      expect(t.preferredCounterId, 'ctr-2');
      expect(joinFor('ctr-x', phone: '03002222222'), _failsWith(AppErrorCode.invalidInput), reason: 'unknown counter');
    });

    test('branch page lists who serves the service, with each wait', () async {
      await settings();
      final d = await backend.branchDetails(_branch);
      final haircut = d.services.firstWhere((s) => s.service.id == 'svc-haircut');
      expect(haircut.providers.map((p) => p.name), ['Chair 1', 'Chair 2']);
      // Two seeded walk-ins (anyone) are ahead for both chairs.
      expect(haircut.providers.first.estimate.maxMinutes, greaterThan(0));
      final beard = d.services.firstWhere((s) => s.service.id == 'svc-beard');
      expect(beard.providers.map((p) => p.name), ['Chair 1'], reason: 'only Chair 1 does beards');
    });

    test('a ticket for Chair 2 is never called by Chair 1', () async {
      await settings();
      final mine = await joinFor('ctr-2');
      final pos = await backend.position(mine.id);
      expect(pos.preferredCounterName, 'Chair 2');
      expect(pos.peopleAhead, 2);

      await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
      for (var i = 0; i < 2; i++) {
        final t = await backend.callNext('ctr-1', idempotencyKey: key());
        expect(t.id, isNot(mine.id));
        await backend.act(t.id, TicketAction.start, idempotencyKey: key());
        await backend.act(t.id, TicketAction.complete, idempotencyKey: key());
      }
      expect(backend.callNext('ctr-1', idempotencyKey: key()), _failsWith(AppErrorCode.queueEmpty));
      expect((await backend.callNext('ctr-2', idempotencyKey: key())).id, mine.id);
    });

    test('staff can put a walk-in in a specific line even when customers cannot choose', () async {
      await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
      final w = await backend.addWalkIn(
          branchId: _branch, serviceId: 'svc-haircut', name: 'Regular', preferredCounterId: 'ctr-1',
          idempotencyKey: key());
      expect(w.preferredCounterId, 'ctr-1');
      final board = await backend.board(_branch);
      expect(board.firstWhere((e) => e.ticket.id == w.id).preferredCounterName, 'Chair 1');
    });

    test('web guests can choose too', () async {
      await settings();
      final g = await backend.joinAsGuest(
          branchId: _branch, serviceId: 'svc-haircut', name: 'G', preferredCounterId: 'ctr-2', idempotencyKey: key());
      expect(g.ticket.preferredCounterId, 'ctr-2');
    });
  });

  group('manual assignment', () {
    test('staff call a specific customer; wrong counter and busy are refused', () async {
      await settings();
      final forChair2 = await joinFor('ctr-2');
      await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
      final sara = backend.tickets.values.firstWhere((t) => t.walkInName == 'Walk-in Sara');

      expect(backend.callTicket('ctr-1', forChair2.id, idempotencyKey: key()), _failsWith(AppErrorCode.wrongCounter));
      final called = await backend.callTicket('ctr-1', sara.id, idempotencyKey: key());
      expect(called.id, sara.id, reason: 'staff skipped Bilal on purpose');
      expect(backend.callTicket('ctr-1', forChair2.id, idempotencyKey: key()), _failsWith(AppErrorCode.counterBusy));
      expect(backend.callTicket('ctr-2', sara.id, idempotencyKey: key()), _failsWith(AppErrorCode.invalidTransition));
    });
  });

  group('automatic assignment (ADR-033)', () {
    test('free counters get the next customer at once; completing pulls the next', () async {
      await settings(mode: AssignmentMode.auto);
      // Both chairs are open: the two seeded walk-ins were called right away.
      var board = await backend.actAs(fakeStaffPhone, () => backend.board(_branch));
      expect(board.where((e) => e.ticket.status == TicketStatus.called).map((e) => e.counterName).toSet(),
          {'Chair 1', 'Chair 2'});

      final mine = await joinFor(null);
      expect(backend.tickets[mine.id]!.status, TicketStatus.waiting);

      // Chair 1 finishes → the new customer is called to Chair 1 automatically.
      await backend.actAs(fakeStaffPhone, () async {
        final atChair1 = board.firstWhere((e) => e.counterName == 'Chair 1').ticket;
        await backend.act(atChair1.id, TicketAction.start, idempotencyKey: key());
        await backend.act(atChair1.id, TicketAction.complete, idempotencyKey: key());
      });
      final pos = await backend.position(mine.id);
      expect(pos.ticket.status, TicketStatus.called);
      expect(pos.counterName, 'Chair 1');
    });

    test('joining when a counter is idle calls you straight away', () async {
      await settings(mode: AssignmentMode.auto);
      await backend.actAs(fakeStaffPhone, () async {
        for (final e in await backend.board(_branch)) {
          await backend.act(e.ticket.id, TicketAction.noShow, idempotencyKey: key());
        }
      });
      final mine = await joinFor(null);
      expect(backend.tickets[mine.id]!.status, TicketStatus.called);
    });

    test('skip in auto mode sends the ticket to the back', () async {
      await settings(mode: AssignmentMode.auto);
      final next1 = await joinFor(null);
      await joinFor(null, phone: '03003333333');
      await backend.actAs(fakeStaffPhone, () async {
        final atChair1 = (await backend.board(_branch)).firstWhere((e) => e.counterName == 'Chair 1').ticket;
        await backend.act(atChair1.id, TicketAction.skip, idempotencyKey: key());
      });
      // Chair 1 got the next customer, not the skipped one again.
      final chair1 = backend.tickets.values.firstWhere(
          (t) => t.counterId == 'ctr-1' && t.status == TicketStatus.called);
      expect(chair1.id, next1.id);
    });
  });
}
