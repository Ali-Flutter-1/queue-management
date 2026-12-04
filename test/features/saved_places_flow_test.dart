import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

void main() {
  testWidgets('saved places: save from home and branch, open from profile, search, filter, unsave', (tester) async {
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

    // Save Fade Barbers from its home card.
    await tester.tap(find.byKey(const Key('save.${FakeBackend.demoBranchId}')).first);
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    // Save City Clinic from its branch page.
    await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.clinicBranchId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save.${FakeBackend.clinicBranchId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('nav.profile')));
    await tester.pumpAndSettle();
    expect(find.text('Saved places (2)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('profile.saved')));
    await tester.pumpAndSettle();

    final fade = find.byKey(const Key('saved.place.${FakeBackend.demoBranchId}'));
    final clinic = find.byKey(const Key('saved.place.${FakeBackend.clinicBranchId}'));
    expect(fade, findsOneWidget);
    expect(clinic, findsOneWidget);
    expect(find.text('All (2)'), findsOneWidget);
    expect(find.byKey(const Key('saved.status.${FakeBackend.demoBranchId}')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('saved.search')), 'fade');
    await tester.pumpAndSettle();
    expect(fade, findsOneWidget);
    expect(clinic, findsNothing);
    await tester.enterText(find.byKey(const Key('saved.search')), '');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('saved.filter.clinic')));
    await tester.pumpAndSettle();
    expect(fade, findsNothing);
    expect(clinic, findsOneWidget);
    await tester.tap(find.byKey(const Key('saved.filter.all')));
    await tester.pumpAndSettle();

    // Unsave from the list.
    await tester.tap(find.descendant(of: fade, matching: find.byKey(const Key('save.${FakeBackend.demoBranchId}'))));
    await tester.pumpAndSettle();
    expect(fade, findsNothing);
    expect(find.text('All (1)'), findsOneWidget);

    // Go to the branch.
    await tester.tap(find.byKey(const Key('saved.go.${FakeBackend.clinicBranchId}')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('branch.join')), findsWidgets);
  });
}
