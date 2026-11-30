import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

const _customerPhone = '03001234567';

/// Tall phone-shaped window: the home and branch pages scroll, and lazily
/// built lists only create what's on screen.
void _tallWindow(WidgetTester tester) {
  tester.view.physicalSize = const Size(900, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<FakeBackend> _start(WidgetTester tester, String phone) async {
  _tallWindow(tester);
  final backend = FakeBackend();
  addTearDown(backend.dispose);
  await tester.pumpWidget(ProviderScope(
    retry: appRetry,
    overrides: [fakeBackendProvider.overrideWithValue(backend)],
    child: const QueueApp(),
  ));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.phone')), phone);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  return backend;
}

/// Staff at Chair 1 serves whoever is next, from outside the UI.
Future<void> _staffServesNext(FakeBackend backend, int n) async {
  for (var i = 0; i < n; i++) {
    await backend.actAs(fakeStaffPhone, () async {
      final t = await backend.callNext('ctr-1', idempotencyKey: 'call-$i-${DateTime.now().microsecondsSinceEpoch}');
      await backend.act(t.id, TicketAction.start, idempotencyKey: 'start-${t.id}');
      await backend.act(t.id, TicketAction.complete, idempotencyKey: 'done-${t.id}');
    });
  }
}

Future<void> _joinHaircut(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('branch.join')));
  await tester.pumpAndSettle();
}

void main() {
  group('customer', () {
    testWidgets('joins, watches position move live, gets called', (tester) async {
      final backend = await _start(tester, _customerPhone);

      await _joinHaircut(tester);
      expect(find.text('003'), findsOneWidget);
      expect(find.text('2 people ahead of you'), findsOneWidget);

      await _staffServesNext(backend, 1);
      await tester.pumpAndSettle();
      expect(find.text('1 person ahead of you'), findsOneWidget);

      await _staffServesNext(backend, 1);
      await backend.actAs(fakeStaffPhone, () => backend.callNext('ctr-1', idempotencyKey: 'call-me'));
      await tester.pumpAndSettle();
      expect(find.text("It's your turn"), findsOneWidget);
      expect(find.text('Please go to Chair 1'), findsOneWidget);
      expect(find.byKey(const Key('ticket.leave')), findsNothing);
    });

    testWidgets('leaves the queue', (tester) async {
      await _start(tester, _customerPhone);
      await _joinHaircut(tester);

      await tester.tap(find.byKey(const Key('ticket.leave')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('ticket.leave.confirm')));
      await tester.pumpAndSettle();

      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Back to home'), findsOneWidget);
    });

    testWidgets('home shows the active ticket; a second join is refused', (tester) async {
      await _start(tester, _customerPhone);
      await _joinHaircut(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Active in queue'), findsOneWidget);
      expect(find.text('003'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('branch.service.svc-beard')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('branch.join')));
      await tester.pumpAndSettle();
      expect(find.text('You already have an active ticket here.'), findsOneWidget);
      expect(find.text('View my ticket'), findsOneWidget);
    });

    testWidgets('search shows the wait and can sort by shortest wait', (tester) async {
      await _start(tester, _customerPhone);
      expect(find.byKey(const Key('home.wait.${FakeBackend.demoBranchId}')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('home.wait.${FakeBackend.demoBranchId}'))).textSpan!.toPlainText(),
          startsWith('32–48 min'));

      await tester.tap(find.byKey(const Key('home.sortByWait')));
      await tester.pumpAndSettle();
      final fadeY = tester.getTopLeft(find.text('Fade Barbers')).dy;
      final clinicY = tester.getTopLeft(find.text('City Clinic')).dy;
      expect(clinicY, lessThan(fadeY), reason: 'no wait at the clinic comes first');
    });

    testWidgets('search and category filter', (tester) async {
      await _start(tester, _customerPhone);
      expect(find.text('Fade Barbers'), findsOneWidget);
      expect(find.text('City Clinic'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Clinic'));
      await tester.pumpAndSettle();
      expect(find.text('Fade Barbers'), findsNothing);
      expect(find.text('City Clinic'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.enterText(find.byKey(const Key('home.search')), 'fade');
      await tester.pumpAndSettle();
      expect(find.text('Fade Barbers'), findsOneWidget);
      expect(find.text('City Clinic'), findsNothing);
    });

    testWidgets('clinic shows the not-an-emergency notice', (tester) async {
      await _start(tester, _customerPhone);
      await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.clinicBranchId}')));
      await tester.pumpAndSettle();
      expect(find.textContaining('not an emergency service'), findsOneWidget);
    });
  });

  group('staff', () {
    testWidgets('call next, start, complete, then next customer', (tester) async {
      await _start(tester, fakeStaffPhone);

      await tester.tap(find.byKey(const Key('staff.callNext')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('staff.current.token')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('staff.current.token'))).data, '001');

      await tester.tap(find.byKey(const Key('staff.action.start')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('staff.action.complete')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('staff.current.token')), findsNothing);

      await tester.tap(find.byKey(const Key('staff.callNext')));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('staff.current.token'))).data, '002');

      await tester.tap(find.byKey(const Key('staff.action.no_show')));
      await tester.pumpAndSettle();
      expect(find.text('No one is waiting'), findsOneWidget);
    });

    testWidgets('skip puts the ticket back in line', (tester) async {
      await _start(tester, fakeStaffPhone);
      await tester.tap(find.byKey(const Key('staff.callNext')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('staff.action.skip')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('staff.current.token')), findsNothing);
      expect(find.descendant(of: find.byKey(const Key('staff.waitingCount')), matching: find.text('2 waiting')), findsOneWidget);
    });

    testWidgets('adds a walk-in', (tester) async {
      await _start(tester, fakeStaffPhone);
      await tester.tap(find.byKey(const Key('staff.addWalkIn')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('walkIn.name')), 'Hamza');
      await tester.tap(find.byKey(const Key('walkIn.submit')));
      await tester.pumpAndSettle();

      expect(find.text('Token 003 added'), findsOneWidget);
      expect(find.text('Hamza'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('staff.waitingCount')), matching: find.text('3 waiting')), findsOneWidget);
    });

    testWidgets('call next is disabled while the counter is closed', (tester) async {
      await _start(tester, fakeStaffPhone);
      await tester.tap(find.text('Closed'));
      await tester.pumpAndSettle();
      final button = tester.widget<ButtonStyleButton>(find.byKey(const Key('staff.callNext')));
      expect(button.onPressed, isNull);
      expect(find.text('Open the counter to call customers.'), findsOneWidget);
    });
  });

  group('per-staff queues (FR-29)', () {
    testWidgets('customer picks Chair 2; staff call a specific customer', (tester) async {
      _tallWindow(tester);
      final backend = FakeBackend();
      addTearDown(backend.dispose);
      await backend.actAs(fakeStaffPhone, () async {
        await backend.saveBranchSettings(FakeBackend.demoBranchId,
            requireCheckIn: false, noShowMinutes: 10, customerChoosesStaff: true, idempotencyKey: 's');
        await backend.setCounterStatus('ctr-2', CounterStatus.open, idempotencyKey: 'o');
      });
      await tester.pumpWidget(ProviderScope(
        retry: appRetry,
        overrides: [fakeBackendProvider.overrideWithValue(backend)],
        child: const QueueApp(),
      ));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login.phone')), _customerPhone);
      await tester.tap(find.byKey(const Key('login.submit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
      await tester.tap(find.byKey(const Key('login.submit')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
      await tester.pumpAndSettle();
      expect(find.text('Choose who serves you'), findsOneWidget);
      await tester.tap(find.byKey(const Key('provider.ctr-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('branch.join')));
      await tester.pumpAndSettle();
      expect(find.text('With Chair 2'), findsOneWidget);
    });

    testWidgets('staff use "Call to my counter" on a chosen customer', (tester) async {
      final backend = await _start(tester, fakeStaffPhone);
      final sara = backend.tickets.values.firstWhere((t) => t.walkInName == 'Walk-in Sara');
      await tester.tap(find.byKey(Key('staff.entryMenu.${sara.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Call to my counter'));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('staff.current.token'))).data, '002');
    });
  });
}

