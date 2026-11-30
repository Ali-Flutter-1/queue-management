import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

Future<void> _login(WidgetTester tester, String phone) async {
  await tester.pumpWidget(const ProviderScope(child: QueueApp()));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.phone')), phone);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('customer logs in and sees businesses', (tester) async {
    await _login(tester, '03001234567');
    expect(find.text('Explore & join queues'), findsOneWidget);
    expect(find.text('Fade Barbers'), findsOneWidget);
    expect(find.textContaining('2 waiting'), findsOneWidget);
  });

  testWidgets('staff logs in and sees the queue board', (tester) async {
    tester.view.physicalSize = const Size(900, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _login(tester, fakeStaffPhone);
    expect(find.byKey(const Key('staff.console')), findsOneWidget);
    expect(find.text('Walk-in Bilal'), findsOneWidget);
    expect(find.text('001'), findsOneWidget);
  });

  testWidgets('wrong code shows an error', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: QueueApp()));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.phone')), '03001234567');
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.code')), '000000');
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    expect(find.text('That code is not correct.'), findsOneWidget);
  });
}
