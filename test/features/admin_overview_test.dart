import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

Future<FakeBackend> _start(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final backend = FakeBackend();
  addTearDown(backend.dispose);
  await backend.verifyOtp('03118888888', fakeOtpCode);
  await backend.registerBusiness(
      name: 'Glow Salon', type: BusinessType.salon, branchName: 'DHA', address: 'Phase 5', idempotencyKey: 'r1');
  await backend.signOut();
  await tester.pumpWidget(ProviderScope(
    retry: appRetry,
    overrides: [fakeBackendProvider.overrideWithValue(backend)],
    child: const QueueApp(),
  ));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.phone')), fakeAdminPhone);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  return backend;
}

void main() {
  testWidgets('desktop: overview with KPIs, live venues, approve from the pending list', (tester) async {
    final backend = await _start(tester, const Size(1400, 1800));
    expect(find.byKey(const Key('admin.overview')), findsOneWidget);
    expect(find.text('Active businesses'), findsWidgets);
    expect(find.byKey(const Key('admin.venue.${FakeBackend.demoBranchId}')), findsOneWidget);
    expect(find.text('Fade Barbers · Gulberg'), findsOneWidget);

    final glow = backend.businessRows.values.singleWhere((b) => b.name == 'Glow Salon');
    await tester.tap(find.byKey(Key('admin.approve.${glow.id}')));
    await tester.pumpAndSettle();
    expect(backend.businessRows[glow.id]!.status, BusinessStatus.approved);
    expect(find.byKey(Key('admin.pending.${glow.id}')), findsNothing);
    expect(find.text('Glow Salon · DHA'), findsOneWidget, reason: 'now in the live table');

    await tester.tap(find.byKey(const Key('admin.nav.businesses')));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('admin.business.${glow.id}')), findsOneWidget);
  });

  testWidgets('phone: bottom navigation, no overflow', (tester) async {
    await _start(tester, const Size(390, 844));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const Key('admin.overview')), findsOneWidget);
    await tester.tap(find.byKey(const Key('admin.nav.businesses')));
    await tester.pumpAndSettle();
    expect(find.text('All businesses'), findsWidgets);
  });
}
