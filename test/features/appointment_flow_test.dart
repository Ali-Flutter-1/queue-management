import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';
import 'package:queue/core/utils/clock.dart';

// Wed 2026-11-25 10:00; demo branch is open 24h.
DateTime _clock() => DateTime(2026, 11, 25, 10);

Future<FakeBackend> _start(WidgetTester tester, {Future<void> Function(FakeBackend)? before}) async {
  tester.view.physicalSize = const Size(1000, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final backend = FakeBackend(clock: _clock);
  addTearDown(backend.dispose);
  if (before != null) await before(backend);
  await tester.pumpWidget(ProviderScope(
    retry: appRetry,
    overrides: [
      fakeBackendProvider.overrideWithValue(backend),
      clockProvider.overrideWithValue(_clock),
    ],
    child: const QueueApp(),
  ));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.phone')), '03001234567');
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  return backend;
}

void main() {
  testWidgets('book tomorrow, reschedule, then cancel', (tester) async {
    final backend = await _start(tester);

    await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('branch.book.svc-haircut')));
    await tester.pumpAndSettle();
    expect(find.text('Book an appointment'), findsOneWidget);
    expect(find.byKey(const Key('branch.book.svc-beard')), findsNothing);

    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking.slot.10:00')));
    await tester.pumpAndSettle();
    expect(find.text('Book Tomorrow at 10:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('booking.confirm')));
    await tester.pumpAndSettle();

    expect(find.text('Booked'), findsOneWidget);
    expect(find.text('Appointment Tomorrow at 10:00'), findsOneWidget);
    expect(find.byKey(const Key('ticket.checkInCard')), findsNothing);

    // Reschedule to 14:30.
    await tester.tap(find.byKey(const Key('ticket.reschedule')));
    await tester.pumpAndSettle();
    expect(find.text('Pick a new time'), findsOneWidget);
    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('booking.slot.14:30')), 200,
        scrollable: find.descendant(of: find.byType(GridView), matching: find.byType(Scrollable)));
    await tester.tap(find.byKey(const Key('booking.slot.14:30')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Appointment Tomorrow at 14:30'), findsOneWidget);

    // Cancel.
    await tester.tap(find.byKey(const Key('ticket.leave')));
    await tester.pumpAndSettle();
    expect(find.text('Cancel this appointment?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('ticket.leave.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
    expect(backend.tickets.values.where((t) => t.status == TicketStatus.booked), isEmpty);
  });

  testWidgets('a slot taken meanwhile shows an error and refreshes', (tester) async {
    final backend = await _start(tester);
    await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('branch.book.svc-haircut')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomorrow'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking.slot.10:00')));
    await tester.pumpAndSettle();

    // Someone else books 10:00 first.
    await backend.actAs('03009999999', () => backend.bookAppointment(
        branchId: FakeBackend.demoBranchId,
        serviceId: 'svc-haircut',
        slotStart: DateTime(2026, 11, 26, 10),
        idempotencyKey: 'other'));

    await tester.tap(find.byKey(const Key('booking.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('That time is no longer available. Please pick another.'), findsOneWidget);
    expect(find.byKey(const Key('booking.confirm')), findsNothing);
    expect(find.text('Full'), findsOneWidget);
  });

  testWidgets('home banner shows the appointment and follows changes live', (tester) async {
    late String ticketId;
    final backend = await _start(tester, before: (b) async {
      ticketId = (await b.actAs('03001234567', () => b.bookAppointment(
              branchId: FakeBackend.demoBranchId,
              serviceId: 'svc-haircut',
              slotStart: DateTime(2026, 11, 26, 9, 30),
              idempotencyKey: 'b')))
          .id;
    });
    expect(find.text('Appointment Tomorrow at 09:30'), findsOneWidget);

    // Staff cancels it from the console: the banner disappears without a refresh.
    await backend.actAs(fakeStaffPhone, () => backend.act(ticketId, TicketAction.cancel, idempotencyKey: 'c'));
    await tester.pumpAndSettle();
    expect(find.text('Appointment Tomorrow at 09:30'), findsNothing);
  });
}
