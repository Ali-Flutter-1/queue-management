import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/app/router.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';
import 'package:queue/core/settings/settings_store.dart';

Future<ProviderContainer> _pump(WidgetTester tester, FakeBackend backend, {SettingsStore? store, bool urdu = false}) async {
  final container = ProviderContainer(
    retry: appRetry,
    overrides: [
      fakeBackendProvider.overrideWithValue(backend),
      if (store != null) settingsStoreProvider.overrideWithValue(store),
      urduEnabledProvider.overrideWithValue(urdu),
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const QueueApp()));
  await tester.pumpAndSettle();
  return container;
}

Future<void> _login(WidgetTester tester, String phone) async {
  await tester.enterText(find.byKey(const Key('login.phone')), phone);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('waiting-room screen updates live and works signed out', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    final token = await backend.actAs(fakeStaffPhone, () => backend.displayToken(FakeBackend.demoBranchId));

    final container = await _pump(tester, backend);
    container.read(routerProvider).go(Routes.display(FakeBackend.demoBranchId, token));
    await tester.pumpAndSettle();
    expect(find.text('Fade Barbers · Gulberg'), findsOneWidget);
    expect(find.text('No one is waiting'), findsOneWidget, reason: 'nobody being served yet');

    await backend.actAs(fakeStaffPhone, () => backend.callNext('ctr-1', idempotencyKey: 'c1'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('display.serving.001')), findsOneWidget);
    expect(find.text('Chair 1'), findsOneWidget);
    expect(find.text('Walk-in Bilal'), findsNothing, reason: 'never show names');

    container.read(routerProvider).go(Routes.display(FakeBackend.demoBranchId, 'bad'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no longer valid'), findsOneWidget);
  });

  testWidgets('customer checks in by typing the code from the screen', (tester) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    await backend.actAs(fakeStaffPhone, () => backend.saveBranchSettings(FakeBackend.demoBranchId,
        requireCheckIn: true, noShowMinutes: 10, idempotencyKey: 's'));
    await _pump(tester, backend);
    await _login(tester, '03001234567');

    await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('branch.join')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ticket.checkInCard')), findsOneWidget);

    await tester.tap(find.byKey(const Key('ticket.enterCode')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('checkIn.code')), 'WRONG1');
    await tester.tap(find.byKey(const Key('checkIn.submit')));
    await tester.pumpAndSettle();
    expect(find.textContaining('not valid'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ticket.enterCode')));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const Key('checkIn.code')), backend.checkInCodeFor(FakeBackend.demoBranchId).toLowerCase());
    await tester.tap(find.byKey(const Key('checkIn.submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ticket.checkInCard')), findsNothing);
  });

  testWidgets('called customer sees the arrive-within countdown', (tester) async {
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    // Empty the line first so the customer is called right away.
    await backend.actAs(fakeStaffPhone, () async {
      for (final e in await backend.board(FakeBackend.demoBranchId)) {
        await backend.act(e.ticket.id, TicketAction.cancel, idempotencyKey: 'x${e.ticket.id}');
      }
    });
    await _pump(tester, backend);
    await _login(tester, '03001234567');
    await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('branch.join')));
    await tester.pumpAndSettle();

    await backend.actAs(fakeStaffPhone, () => backend.callNext('ctr-1', idempotencyKey: 'call'));
    await tester.pumpAndSettle();
    expect(find.text('Please arrive within 10 minutes'), findsOneWidget);
  });

  testWidgets('switching to Urdu translates and flips to RTL, and is remembered', (tester) async {
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    final store = MemorySettingsStore();
    await _pump(tester, backend, store: store, urdu: true);

    await tester.tap(find.byKey(const Key('lang.ur')));
    await tester.pumpAndSettle();

    expect(find.text('قطار سے بچیں۔'), findsOneWidget);
    expect(Directionality.of(tester.element(find.byKey(const Key('login.phone')))), TextDirection.rtl);
    expect(store.localeCode, 'ur');
  });

  testWidgets('while Urdu is off the switch is hidden and a saved Urdu choice is ignored', (tester) async {
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    final store = MemorySettingsStore()..localeCode = 'ur';
    await _pump(tester, backend, store: store);

    expect(find.byKey(const Key('app.languageToggle')), findsNothing);
    expect(find.byKey(const Key('lang.ur')), findsNothing);
    expect(Directionality.of(tester.element(find.byKey(const Key('login.phone')))), TextDirection.ltr);
  });
}
