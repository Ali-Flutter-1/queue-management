import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

const _branch = FakeBackend.demoBranchId;
const _haircut = 'svc-haircut'; // 30-min slots, capacity 1
const _beard = 'svc-beard'; // not bookable
const _c1 = '03001111111';
const _c2 = '03002222222';

Matcher _failsWith(AppErrorCode code) =>
    throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  late FakeBackend backend;
  late DateTime clock;
  var n = 0;
  String key() => 'k${n++}';
  // Demo branch is open 24h. Wed 2026-11-25 10:00.
  final tomorrow10 = DateTime(2026, 11, 26, 10);

  setUp(() {
    clock = DateTime(2026, 11, 25, 10);
    backend = FakeBackend(clock: () => clock);
  });
  tearDown(() => backend.dispose());

  Future<void> signIn(String phone) => backend.verifyOtp(phone, fakeOtpCode);

  Future<Ticket> book(String phone, DateTime at) async {
    await signIn(phone);
    return backend.bookAppointment(branchId: _branch, serviceId: _haircut, slotStart: at, idempotencyKey: key());
  }

  test('booking creates a BOOKED ticket with that day\'s token; slot fills up', () async {
    final t = await book(_c1, tomorrow10);
    expect(t.status, TicketStatus.booked);
    expect(t.kind, TicketKind.appointment);
    expect(t.serviceDate, DateTime(2026, 11, 26));
    expect(t.tokenNo, 1, reason: 'first token of tomorrow');

    final slots = await backend.slots(branchId: _branch, serviceId: _haircut, date: tomorrow10);
    expect(slots.firstWhere((s) => s.start == tomorrow10).remaining, 0);

    await signIn(_c2);
    expect(
      backend.bookAppointment(branchId: _branch, serviceId: _haircut, slotStart: tomorrow10, idempotencyKey: key()),
      _failsWith(AppErrorCode.slotUnavailable),
    );
  });

  test('not on a slot boundary, too soon, or a non-bookable service are refused', () async {
    await signIn(_c1);
    expect(
      backend.bookAppointment(
          branchId: _branch, serviceId: _haircut, slotStart: DateTime(2026, 11, 26, 10, 10), idempotencyKey: key()),
      _failsWith(AppErrorCode.slotUnavailable),
    );
    expect(
      backend.bookAppointment(
          branchId: _branch, serviceId: _haircut, slotStart: DateTime(2026, 11, 25, 10), idempotencyKey: key()),
      _failsWith(AppErrorCode.slotUnavailable),
    );
    expect(
      backend.bookAppointment(branchId: _branch, serviceId: _beard, slotStart: tomorrow10, idempotencyKey: key()),
      _failsWith(AppErrorCode.notFound),
    );
    expect(await backend.slots(branchId: _branch, serviceId: _beard, date: tomorrow10), isEmpty);
  });

  test('an appointment counts as the one active ticket at that business', () async {
    await book(_c1, tomorrow10);
    expect(
      backend.joinQueue(branchId: _branch, serviceId: _beard, idempotencyKey: key()),
      _failsWith(AppErrorCode.alreadyHasActiveTicket),
    );
  });

  test('reschedule: same day keeps the token, new day gets a new one; full slot refused', () async {
    final t = await book(_c1, tomorrow10);
    final sameDay = await backend.reschedule(t.id, DateTime(2026, 11, 26, 11), idempotencyKey: key());
    expect(sameDay.tokenNo, t.tokenNo);
    expect(sameDay.slotTime, DateTime(2026, 11, 26, 11));

    final otherDay = await backend.reschedule(t.id, DateTime(2026, 11, 27, 9), idempotencyKey: key());
    expect(otherDay.serviceDate, DateTime(2026, 11, 27));
    expect(otherDay.tokenNo, 1);

    // The old slot is free again.
    final slots = await backend.slots(branchId: _branch, serviceId: _haircut, date: tomorrow10);
    expect(slots.firstWhere((s) => s.start == DateTime(2026, 11, 26, 11)).remaining, 1);

    await book(_c2, tomorrow10);
    await signIn(_c1);
    expect(backend.reschedule(t.id, tomorrow10, idempotencyKey: key()), _failsWith(AppErrorCode.slotUnavailable));
  });

  test('only the owner can reschedule, and only while BOOKED', () async {
    final t = await book(_c1, tomorrow10);
    await signIn(_c2);
    expect(backend.reschedule(t.id, DateTime(2026, 11, 26, 12), idempotencyKey: key()), _failsWith(AppErrorCode.forbidden));
    await signIn(_c1);
    await backend.cancel(t.id, idempotencyKey: key());
    expect(backend.reschedule(t.id, DateTime(2026, 11, 26, 12), idempotencyKey: key()),
        _failsWith(AppErrorCode.invalidTransition));
  });

  test('on the day: joins the line 30 min early, called when due, ahead of earlier walk-ins', () async {
    final slot = DateTime(2026, 11, 25, 11); // today 11:00
    final t = await book(_c1, slot);

    clock = DateTime(2026, 11, 25, 10, 29);
    expect((await backend.position(t.id)).ticket.status, TicketStatus.booked);

    clock = DateTime(2026, 11, 25, 10, 30);
    expect((await backend.position(t.id)).ticket.status, TicketStatus.waiting);

    // Before 11:00 the seeded walk-ins (joined earlier) still go first.
    await signIn(fakeStaffPhone);
    final first = await backend.callNext('ctr-1', idempotencyKey: key());
    expect(first.walkInName, 'Walk-in Bilal');
    await backend.act(first.id, TicketAction.start, idempotencyKey: key());
    await backend.act(first.id, TicketAction.complete, idempotencyKey: key());

    // At 11:00 the appointment is due and jumps the remaining walk-in.
    clock = DateTime(2026, 11, 25, 11);
    final next = await backend.callNext('ctr-1', idempotencyKey: key());
    expect(next.id, t.id);
  });

  test('check-in: refused before the day; on the day it moves BOOKED → WAITING', () async {
    await backend.actAs(fakeStaffPhone, () => backend.saveBranchSettings(_branch,
        requireCheckIn: true, noShowMinutes: 10, idempotencyKey: key()));
    final future = await book(_c1, tomorrow10);
    expect(backend.checkIn(future.id, backend.checkInCodeFor(_branch), idempotencyKey: key()),
        _failsWith(AppErrorCode.tooEarly));
    expect((await backend.position(future.id)).requiresCheckIn, isFalse);

    clock = DateTime(2026, 11, 26, 9);
    final checked = await backend.checkIn(future.id, backend.checkInCodeFor(_branch), idempotencyKey: key());
    expect(checked.status, TicketStatus.waiting);
    expect(checked.queueEnteredAt, tomorrow10, reason: 'keeps its slot time as its place');
  });

  test('check-in branch: appointment not checked in by slot + no-show minutes → NO_SHOW', () async {
    await backend.actAs(fakeStaffPhone, () => backend.saveBranchSettings(_branch,
        requireCheckIn: true, noShowMinutes: 10, idempotencyKey: key()));
    final t = await book(_c1, DateTime(2026, 11, 25, 11));

    clock = DateTime(2026, 11, 25, 11, 9);
    expect((await backend.position(t.id)).ticket.status, TicketStatus.waiting);
    clock = DateTime(2026, 11, 25, 11, 10);
    expect((await backend.position(t.id)).ticket.status, TicketStatus.noShow);
  });

  test('admin configures appointments on a service', () async {
    await signIn(fakeStaffPhone);
    final svc = await backend.saveService(
      id: _beard,
      branchId: _branch,
      name: 'Beard trim',
      avgMinutes: 10,
      allowsAppointments: true,
      slotMinutes: 20,
      slotCapacity: 2,
      idempotencyKey: key(),
    );
    expect(svc.allowsAppointments, isTrue);
    final slots = await backend.slots(branchId: _branch, serviceId: _beard, date: tomorrow10);
    expect(slots.first.remaining, 2);
    expect(slots[1].start.difference(slots[0].start), const Duration(minutes: 20));
    expect(
      backend.saveService(branchId: _branch, name: 'Bad', avgMinutes: 10, slotCapacity: 0, idempotencyKey: key()),
      _failsWith(AppErrorCode.invalidInput),
    );
  });
}
