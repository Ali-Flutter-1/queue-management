import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

/// ADR-036: on phones the business header is three thin rows and leaves most
/// of the screen to the queue.
void main() {
  testWidgets('phone header: compact, every section reachable, sign out from the menu', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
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
    await tester.enterText(find.byKey(const Key('login.phone')), fakeHospitalStaffPhone);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();

    final header = find.byKey(const Key('staff.header.compact'));
    expect(header, findsOneWidget);
    expect(tester.getSize(header).height, lessThan(844 * 0.25), reason: 'was ~40% of the screen');

    for (final k in ['staff.beds', 'staff.reports', 'staff.setup']) {
      await tester.ensureVisible(find.byKey(Key(k)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(k)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('staff.header.compact')), findsOneWidget, reason: k);
    }

    await tester.tap(find.byKey(const Key('staff.header.menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('staff.header.signOut')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login.phone')), findsOneWidget);
  });
}
