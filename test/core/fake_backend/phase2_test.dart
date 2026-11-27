import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/queue_rules.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _branch = FakeBackend.demoBranchId;
const _haircut = 'svc-haircut';
const _customer = '03001111111';

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  late FakeBackend backend;
  late DateTime clock;
  var n = 0;
  String key() => 'k${n++}';

  setUp(() {
    clock = DateTime(2026, 11, 25, 12);
    backend = FakeBackend(clock: () => clock);
  });
  tearDown(() => backend.dispose());

  Future<void> signIn(String phone) => backend.verifyOtp(phone, fakeOtpCode);
  Future<T> asStaff<T>(Future<T> Function() f) => backend.actAs(fakeStaffPhone, f);

  group('auto no-show (FR-16)', () {
    test('called ticket becomes NO_SHOW after the branch limit', () async {
      await signIn(fakeStaffPhone);
      final called = await backend.callNext('ctr-1', idempotencyKey: key());

      clock = clock.add(const Duration(minutes: 9));
      expect((await backend.board(_branch)).first.ticket.status, TicketStatus.called);

      clock = clock.add(const Duration(minutes: 1));
      final board = await backend.board(_branch);
      expect(board.map((e) => e.ticket.id), isNot(contains(called.id)));
      expect(backend.tickets[called.id]!.status, TicketStatus.noShow);

      // Counter is free again.
      final next = await backend.callNext('ctr-1', idempotencyKey: key());
      expect(next.tokenNo, 2);
    });

    test('customer sees the arrive-by deadline', () async {
      await signIn(_customer);
      final t = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key());
      await asStaff(() async {
        for (var i = 0; i < 3; i++) {
          final c = await backend.callNext('ctr-1', idempotencyKey: key());
          if (c.id == t.id) break;
          await backend.act(c.id, TicketAction.start, idempotencyKey: key());
          await backend.act(c.id, TicketAction.complete, idempotencyKey: key());
        }
      });
      final pos = await backend.position(t.id);
      expect(pos.ticket.status, TicketStatus.called);
      expect(pos.noShowDeadline, clock.add(const Duration(minutes: 10)));
    });

    test('3 no-shows in 30 days blocks remote joining at that business', () async {
      await signIn(_customer);
      for (var i = 0; i < noShowLimit; i++) {
        final t = await backend.joinQueue(branchId: _branch, serviceId: 'svc-beard', idempotencyKey: key());
        await asStaff(() async {
          // Clear the line so this customer is next on Chair 1.
          for (final e in await backend.board(_branch)) {
            if (e.ticket.id != t.id) await backend.act(e.ticket.id, TicketAction.cancel, idempotencyKey: key());
          }
          await backend.callNext('ctr-1', idempotencyKey: key());
          await backend.act(t.id, TicketAction.noShow, idempotencyKey: key());
        });
      }
      expect(
        backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key()),
        _failsWith(AppErrorCode.tooManyNoShows),
      );
      // Another business is unaffected.
      final other = await backend.joinQueue(
          branchId: FakeBackend.clinicBranchId, serviceId: 'svc-opd', idempotencyKey: key());
      expect(other.status, TicketStatus.waiting);

      clock = clock.add(const Duration(days: 31));
      await backend.cancel(other.id, idempotencyKey: key());
      final again = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key());
      expect(again.status, TicketStatus.waiting);
    });

    test('no-show minutes are validated', () async {
      await signIn(fakeStaffPhone);
      expect(
        backend.saveBranchSettings(_branch, requireCheckIn: false, noShowMinutes: 0, idempotencyKey: key()),
        _failsWith(AppErrorCode.invalidInput),
      );
    });
  });

  group('check-in (FR-15)', () {
    Future<void> requireCheckIn() => asStaff(() =>
        backend.saveBranchSettings(_branch, requireCheckIn: true, noShowMinutes: 10, idempotencyKey: key()));

    test('only checked-in tickets are called; others keep their place', () async {
      await requireCheckIn();
      await signIn(_customer);
      final mine = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key());
      expect((await backend.position(mine.id)).requiresCheckIn, isTrue);

      await signIn(fakeStaffPhone);
      final walkIn = await backend.addWalkIn(
          branchId: _branch, serviceId: _haircut, name: 'Not here yet', idempotencyKey: key());
      // Seeded walk-ins were created before the setting, so they count as checked in.
      await backend.callNext('ctr-1', idempotencyKey: key()).then(
          (t) async {
            await backend.act(t.id, TicketAction.start, idempotencyKey: key());
            await backend.act(t.id, TicketAction.complete, idempotencyKey: key());
          });
      final second = await backend.callNext('ctr-1', idempotencyKey: key());
      await backend.act(second.id, TicketAction.start, idempotencyKey: key());
      await backend.act(second.id, TicketAction.complete, idempotencyKey: key());

      // Only the customer (not checked in) and the new walk-in (not checked in) remain.
      expect(backend.callNext('ctr-1', idempotencyKey: key()), _failsWith(AppErrorCode.queueEmpty));

      // Staff checks the walk-in in manually.
      await backend.act(walkIn.id, TicketAction.checkIn, idempotencyKey: key());

      // Customer checks in with today's code; they joined earlier so they go first.
      await signIn(_customer);
      await backend.checkIn(mine.id, backend.checkInCodeFor(_branch), idempotencyKey: key());
      expect((await backend.position(mine.id)).requiresCheckIn, isFalse);

      await signIn(fakeStaffPhone);
      expect((await backend.callNext('ctr-1', idempotencyKey: key())).id, mine.id);
    });

    test('people ahead counts only callable tickets', () async {
      await requireCheckIn();
      await signIn(fakeStaffPhone);
      await backend.addWalkIn(branchId: _branch, serviceId: _haircut, name: 'Absent', idempotencyKey: key());
      await signIn(_customer);
      final mine = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key());
      // 2 seeded (checked in) + 1 absent walk-in ahead → 2 count.
      expect((await backend.position(mine.id)).peopleAhead, 2);
    });

    test('wrong, other-branch or yesterday\'s code is rejected; QR payload works', () async {
      await requireCheckIn();
      await signIn(_customer);
      final t = await backend.joinQueue(branchId: _branch, serviceId: _haircut, idempotencyKey: key());
      final today = backend.checkInCodeFor(_branch);

      expect(backend.checkIn(t.id, 'ZZZZZZ', idempotencyKey: key()), _failsWith(AppErrorCode.invalidCheckInCode));
      expect(
        backend.checkIn(t.id, CheckInPayload(FakeBackend.clinicBranchId, today).encode(), idempotencyKey: key()),
        _failsWith(AppErrorCode.invalidCheckInCode),
      );

      final ok = await backend.checkIn(t.id, CheckInPayload(_branch, today).encode(), idempotencyKey: key());
      expect(ok.checkedInAt, isNotNull);

      clock = clock.add(const Duration(days: 1));
      expect(backend.checkInCodeFor(_branch), isNot(today));
    });
  });

  group('waiting-room display (FR-17)', () {
    test('needs the right token; shows tokens, never names', () async {
      await signIn(fakeStaffPhone);
      final token = await backend.displayToken(_branch);
      await backend.signOut();

      expect(backend.displayBoard(_branch, 'wrong'), _failsWith(AppErrorCode.forbidden));

      await asStaff(() => backend.callNext('ctr-1', idempotencyKey: key()));
      final board = await backend.displayBoard(_branch, token);
      expect(board.nowServing.single.tokenLabel, '001');
      expect(board.nowServing.single.counterName, 'Chair 1');
      expect(board.nowServing.single.isCalled, isTrue);
      expect(board.upNext, ['002']);
      expect(board.checkInPayload, isNull);
    });

    test('rotating the token locks out old screens', () async {
      await signIn(fakeStaffPhone);
      final old = await backend.displayToken(_branch);
      final fresh = await backend.rotateDisplayToken(_branch, idempotencyKey: key());
      expect(fresh, isNot(old));
      expect(backend.displayBoard(_branch, old), _failsWith(AppErrorCode.forbidden));
      expect((await backend.displayBoard(_branch, fresh)).branchName, 'Gulberg');
    });

    test('shows the check-in QR when check-in is required', () async {
      await signIn(fakeStaffPhone);
      await backend.saveBranchSettings(_branch, requireCheckIn: true, noShowMinutes: 10, idempotencyKey: key());
      final board = await backend.displayBoard(_branch, await backend.displayToken(_branch));
      final payload = CheckInPayload.parse(board.checkInPayload!)!;
      expect(payload.code, backend.checkInCodeFor(_branch));
    });

    test('customers cannot read the display token', () async {
      await signIn(_customer);
      expect(backend.displayToken(_branch), _failsWith(AppErrorCode.forbidden));
    });
  });
}
