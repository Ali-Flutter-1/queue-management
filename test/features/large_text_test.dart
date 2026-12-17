import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

/// ADR-045: the main screens still lay out (no overflow errors) on a small
/// phone with the system text size at 200%.
void main() {
  Future<void> signIn(WidgetTester tester, String phone) async {
    Future<void> tap(String key) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
    }

    await tester.enterText(find.byKey(const Key('login.phone')), phone);
    await tap('login.submit');
    await tester.ensureVisible(find.byKey(const Key('login.code')));
    await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
    await tap('login.submit');
  }

  Future<void> visit(WidgetTester tester, String phone, List<String> routes) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final backend = FakeBackend();
    addTearDown(backend.dispose);
    await tester.pumpWidget(ProviderScope(
      retry: appRetry,
      overrides: [fakeBackendProvider.overrideWithValue(backend)],
      child: const QueueApp(),
    ));
    await tester.pumpAndSettle();
    await signIn(tester, phone);
    for (final r in routes) {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).go(r);
      await tester.pumpAndSettle();
    }
  }

  testWidgets('customer screens at 200% text', (tester) async {
    await visit(tester, '03001234567', [
      '/home',
      '/home/branch/${FakeBackend.demoBranchId}',
      '/home/branch/${FakeBackend.clinicBranchId}',
      '/home/profile',
      '/home/saved',
      '/home/help',
    ]);
  });

  testWidgets('staff screens at 200% text', (tester) async {
    await visit(tester, fakeStaffPhone, [
      '/staff',
      '/staff/setup/${FakeBackend.demoBusinessId}',
      '/staff/reports/${FakeBackend.demoBusinessId}',
    ]);
  });

  testWidgets('hospital console and bed board at 200% text', (tester) async {
    await visit(tester, fakeHospitalStaffPhone, ['/staff', '/staff/beds/${FakeBackend.hospitalBusinessId}']);
  });
}
