import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/app/router.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

Future<(FakeBackend, ProviderContainer)> _pump(WidgetTester tester) async {
  tester.view.physicalSize = const Size(900, 2800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final backend = FakeBackend();
  addTearDown(backend.dispose);
  final container = ProviderContainer(retry: appRetry, overrides: [fakeBackendProvider.overrideWithValue(backend)]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const QueueApp()));
  await tester.pumpAndSettle();
  return (backend, container);
}

void main() {
  testWidgets('signed-out visitor joins from the public page and follows the ticket live', (tester) async {
    final (backend, container) = await _pump(tester);
    container.read(routerProvider).go(Routes.publicPage('fade-barbers'));
    await tester.pumpAndSettle();
    expect(find.text('Fade Barbers'), findsWidgets);
    expect(find.text('Sign in'), findsOneWidget, reason: 'not signed in');

    await tester.tap(find.byKey(const Key('public.join.svc-haircut')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('guest.name')), 'Usman');
    await tester.tap(find.byKey(const Key('guest.submit')));
    await tester.pumpAndSettle();

    expect(find.text('003'), findsOneWidget);
    expect(find.text('2 people ahead of you'), findsOneWidget);
    expect(find.byKey(const Key('guest.copyLink')), findsOneWidget);

    // Staff serve the first customer: the guest page updates by itself.
    await backend.actAs(fakeStaffPhone, () async {
      final t = await backend.callNext('ctr-1', idempotencyKey: 'c');
      await backend.act(t.id, TicketAction.start, idempotencyKey: 's');
      await backend.act(t.id, TicketAction.complete, idempotencyKey: 'd');
    });
    await tester.pumpAndSettle();
    expect(find.text('1 person ahead of you'), findsOneWidget);

    // Leave.
    await tester.tap(find.byKey(const Key('ticket.leave')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ticket.leave.confirm')));
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Back to home'), findsNothing);
  });

  testWidgets('bad links show friendly errors', (tester) async {
    final (_, container) = await _pump(tester);
    container.read(routerProvider).go(Routes.publicPage('does-not-exist'));
    await tester.pumpAndSettle();
    expect(find.textContaining("doesn't exist"), findsOneWidget);

    container.read(routerProvider).go(Routes.guestTicket('nope', 'bad'));
    await tester.pumpAndSettle();
    expect(find.text('This ticket link is not valid.'), findsOneWidget);
  });

  testWidgets('admin renames the link and hides from search in Settings', (tester) async {
    final (backend, _) = await _pump(tester);
    await tester.enterText(find.byKey(const Key('login.phone')), fakeStaffPhone);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('staff.setup')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('setup.tab.settings')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('settings.slug')), 'fade-gulberg');
    await tester.tap(find.byKey(const Key('settings.listed')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings.save')));
    await tester.pumpAndSettle();

    final biz = backend.businessRows[FakeBackend.demoBusinessId]!;
    expect((biz.slug, biz.listedInDiscovery), ('fade-gulberg', false));
    expect(find.textContaining('/b/fade-gulberg'), findsOneWidget);
  });

  test('router allows public pages and guest tickets signed out', () {
    expect(redirectFor(session: const AsyncData(null), location: '/b/fade-barbers'), isNull);
    expect(redirectFor(session: const AsyncData(null), location: '/t/abc'), isNull);
    expect(redirectFor(session: const AsyncData(null), location: '/home'), Routes.login);
  });
}
