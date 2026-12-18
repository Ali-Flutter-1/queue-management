import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/geo.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';
import 'package:queue/core/location/location_service.dart';

class _AtVenue implements LocationService {
  @override
  Future<GeoPoint?> current() async => const GeoPoint(31.4700, 74.4100);
}

Future<void> _pumpApp(WidgetTester tester, FakeBackend backend) async {
  await tester.pumpWidget(ProviderScope(
    retry: appRetry,
    overrides: [
      fakeBackendProvider.overrideWithValue(backend),
      locationServiceProvider.overrideWithValue(_AtVenue()),
    ],
    child: const QueueApp(),
  ));
  await tester.pumpAndSettle();
}

Future<void> _login(WidgetTester tester, String phone) async {
  await tester.enterText(find.byKey(const Key('login.phone')), phone);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
}

Future<void> _signOut(WidgetTester tester) async {
  await tester.tap(find.byIcon(Icons.logout));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('register → set up → approve → customer joins', (tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Wednesday noon: inside the default hours of a new business.
    final backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12));
    addTearDown(backend.dispose);
    await _pumpApp(tester, backend);

    // Owner registers.
    await _login(tester, '03111111111');
    await tester.tap(find.byKey(const Key('home.registerBusiness')));
    await tester.pumpAndSettle();
    // Step 1: info. Can't continue without a name.
    await tester.tap(find.byKey(const Key('register.next')));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 3 · Business info'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('register.name')), 'Glow Salon');
    await tester.enterText(find.byKey(const Key('register.branch')), 'DHA');
    await tester.tap(find.byKey(const Key('register.type.salon')));
    await tester.tap(find.byKey(const Key('register.next')));
    await tester.pumpAndSettle();
    // Step 2: address + map pin from the device.
    await tester.enterText(find.byKey(const Key('register.address')), 'Phase 5, Lahore');
    await tester.tap(find.byKey(const Key('location.useCurrent')));
    await tester.pumpAndSettle();
    expect(find.text('31.47000, 74.41000'), findsOneWidget);
    await tester.tap(find.byKey(const Key('register.next')));
    await tester.pumpAndSettle();
    // Step 3: review, then submit.
    expect(find.text('Glow Salon · DHA'), findsOneWidget);
    expect(find.text('Pinned on the map'), findsOneWidget);
    await tester.tap(find.byKey(const Key('register.submit')));
    await tester.pumpAndSettle();
    final glow = backend.branches.values.singleWhere((b) => b.name == 'DHA');
    expect((glow.lat, glow.lng), (31.47, 74.41));

    expect(find.text('Glow Salon · DHA'), findsWidgets);
    expect(find.textContaining('waiting for approval'), findsOneWidget);

    // Add a service.
    await tester.tap(find.byKey(const Key('setup.addService')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('service.name')), 'Facial');
    await tester.enterText(find.byKey(const Key('service.minutes')), '30');
    await tester.tap(find.byKey(const Key('service.save')));
    await tester.pumpAndSettle();
    expect(find.text('Facial'), findsOneWidget);

    // Add a counter serving it.
    await tester.tap(find.byKey(const Key('setup.tab.counters')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup.addCounter')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('counter.name')), 'Room A');
    await tester.tap(find.descendant(of: find.byKey(const Key('counter.services')), matching: find.byType(FilterChip)));
    await tester.pump();
    await tester.tap(find.byKey(const Key('counter.save')));
    await tester.pumpAndSettle();
    expect(find.text('Room A'), findsOneWidget);

    // Back to console, open the counter.
    await tester.tap(find.byKey(const Key('staff.console')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('staff.pendingBanner')), findsOneWidget);
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await _signOut(tester);

    // Platform admin approves.
    await _login(tester, fakeAdminPhone);
    final pendingId = backend.businessRows.values.firstWhere((b) => b.name == 'Glow Salon').id;
    await tester.tap(find.byKey(Key('admin.approve.$pendingId')));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to review'), findsOneWidget);
    await _signOut(tester);

    // Customer finds it and joins.
    await _login(tester, '03222222222');
    expect(find.text('Glow Salon'), findsOneWidget);
    await tester.tap(find.text('Glow Salon'));
    await tester.pumpAndSettle();
    expect(find.text('Open today 09:00–21:00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('branch.join')));
    await tester.pumpAndSettle();
    expect(find.text('001'), findsOneWidget);
  });

  testWidgets('closed branch: join disabled', (tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Sunday: default hours are closed. Use a newly registered + approved business.
    final backend = FakeBackend(clock: () => DateTime(2026, 11, 29, 12));
    addTearDown(backend.dispose);
    await backend.verifyOtp('03111111111', fakeOtpCode);
    final biz = await backend.registerBusiness(
        name: 'Sunday Shut', type: BusinessType.bank, branchName: 'Mall Rd', address: 'Lahore', idempotencyKey: 'r');
    final branch = (await backend.branchesOf(biz.id)).single;
    await backend.saveService(branchId: branch.id, name: 'Deposit', avgMinutes: 5, idempotencyKey: 's');
    await backend.actAs(fakeAdminPhone,
        () => backend.setBusinessStatus(biz.id, BusinessStatus.approved, idempotencyKey: 'a'));
    await backend.signOut();

    await _pumpApp(tester, backend);
    await _login(tester, '03222222222');
    await tester.tap(find.text('Sunday Shut'));
    await tester.pumpAndSettle();

    expect(find.text('Closed now · Closed today'), findsOneWidget);
    final join = tester.widget<ButtonStyleButton>(find.byKey(const Key('branch.join')));
    expect(join.onPressed, isNull);
  });

  testWidgets('invite staff; invitee signs in and lands on the staff console', (tester) async {
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    await _pumpApp(tester, backend);

    await _login(tester, fakeStaffPhone);
    await tester.tap(find.byKey(const Key('staff.setup')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup.tab.staff')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup.invite')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('invite.phone')), '03444444444');
    await tester.tap(find.byKey(const Key('invite.submit')));
    await tester.pumpAndSettle();
    expect(find.textContaining('not signed up yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('staff.console')));
    await tester.pumpAndSettle();
    await _signOut(tester);

    await _login(tester, '03444444444');
    expect(find.byKey(const Key('staff.console')), findsOneWidget);
    expect(find.text('Walk-in Bilal'), findsOneWidget);
    expect(find.byKey(const Key('staff.setup')), findsNothing, reason: 'plain staff, not admin');
  });

  testWidgets('hours tab: close Sunday and save', (tester) async {
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    await _pumpApp(tester, backend);
    await _login(tester, fakeStaffPhone);
    await tester.tap(find.byKey(const Key('staff.setup')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup.tab.hours')));
    await tester.pumpAndSettle();

    // Demo branch starts always-open; close Sunday.
    final list = find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).last;
    await tester.scrollUntilVisible(find.byKey(const Key('hours.day.7')), 200, scrollable: list);
    await tester.tap(find.byKey(const Key('hours.day.7')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('hours.save')), 200, scrollable: list);
    await tester.tap(find.byKey(const Key('hours.save')));
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
    final s = await backend.scheduleOf(FakeBackend.demoBranchId);
    expect(s.day(DateTime.sunday).isClosed, isTrue);
    expect(s.day(DateTime.monday).isClosed, isFalse);
  });
}
