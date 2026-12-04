import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

void main() {
  testWidgets('profile: live ticket tab, past visit, filters, book again, sign out', (tester) async {
    tester.view.physicalSize = const Size(420, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    await tester.pumpWidget(ProviderScope(
      retry: appRetry,
      overrides: [fakeBackendProvider.overrideWithValue(backend)],
      child: const QueueApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.phone')), '03005555555');
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();

    // No active ticket yet.
    await tester.tap(find.byKey(const Key('nav.ticket')));
    await tester.pumpAndSettle();
    expect(find.text("You're not in any line right now."), findsOneWidget);

    // Join from the app; Live ticket then opens it.
    await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('branch.join')));
    await tester.pumpAndSettle();
    final t = backend.tickets.values.singleWhere((x) => x.status == TicketStatus.waiting && x.customerId != null);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav.ticket')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('ticket.token')), findsOneWidget);

    // Staff serve everyone in the beard line, including us.
    await backend.actAs(fakeStaffPhone, () async {
      while (backend.tickets[t.id]!.status != TicketStatus.completed) {
        final c = await backend.callNext('ctr-1', idempotencyKey: 'c${DateTime.now().microsecondsSinceEpoch}');
        await backend.act(c.id, TicketAction.start, idempotencyKey: 's${c.id}');
        await backend.act(c.id, TicketAction.complete, idempotencyKey: 'd${c.id}');
      }
    });
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav.profile')));
    await tester.pumpAndSettle();
    expect(find.text('Profile & history'), findsOneWidget);
    expect(find.byKey(const Key('profile.verified')), findsOneWidget);
    expect(find.byKey(Key('profile.visit.${t.id}')), findsOneWidget);
    expect(find.text('Fade Barbers · Gulberg'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile.filter.cancelled')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('profile.visit.${t.id}')), findsNothing);
    expect(find.byKey(const Key('profile.empty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile.filter.completed')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(Key('profile.bookAgain.${t.id}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('branch.join')), findsOneWidget);

  });

  testWidgets('profile sign out', (tester) async {
    tester.view.physicalSize = const Size(420, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    await tester.pumpWidget(ProviderScope(
      retry: appRetry,
      overrides: [fakeBackendProvider.overrideWithValue(backend)],
      child: const QueueApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.phone')), '03005555555');
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav.profile')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile.empty')), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile.signOut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login.phone')), findsOneWidget);
  });
}
