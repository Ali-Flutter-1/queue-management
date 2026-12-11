import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/app/router.dart';
import 'package:queue/core/config/app_config.dart';
import 'package:queue/core/domain/issue_report.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';
import 'package:queue/core/settings/settings_store.dart';
import 'package:queue/core/utils/clock.dart';

DateTime _clock() => DateTime(2026, 11, 25, 12);

Future<(FakeBackend, ProviderContainer)> _pump(WidgetTester tester, {bool urdu = false}) async {
  tester.view.physicalSize = const Size(420, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final backend = FakeBackend(clock: _clock);
  addTearDown(backend.dispose);
  final container = ProviderContainer(retry: appRetry, overrides: [
    fakeBackendProvider.overrideWithValue(backend),
    clockProvider.overrideWithValue(_clock),
    urduEnabledProvider.overrideWithValue(urdu),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const QueueApp()));
  await tester.pumpAndSettle();
  return (backend, container);
}

Future<void> _signIn(WidgetTester tester, String phone) async {
  await tester.enterText(find.byKey(const Key('login.phone')), phone);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
  await tester.tap(find.byKey(const Key('login.submit')));
  await tester.pumpAndSettle();
}

/// Legal text comes from the asset bundle (real I/O), which pumpAndSettle's
/// fake clock can't wait for.
Future<void> _waitForLegal(WidgetTester tester, String doc) async {
  for (var i = 0; i < 50 && find.byKey(Key('legal.$doc')).evaluate().isEmpty; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('help: search FAQ, nothing to report, then report a visit', (tester) async {
    final (backend, _) = await _pump(tester);
    await _signIn(tester, '03005555555');

    await tester.tap(find.byKey(const Key('nav.profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile.help')));
    await tester.pumpAndSettle();
    expect(find.text('Help & support'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('help.search')), 'emergency');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('help.faq.emergency')), findsOneWidget);
    expect(find.byKey(const Key('help.faq.turn')), findsNothing);
    await tester.tap(find.byKey(const Key('help.faq.emergency')));
    await tester.pumpAndSettle();
    expect(find.textContaining('call 1122'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('help.search')), 'zzzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('help.empty')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('help.search')), '');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('help.report')));
    await tester.pumpAndSettle();
    expect(find.text('You have no visits from the last 7 days to report.'), findsOneWidget);

    final t = await backend.joinQueue(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-beard', idempotencyKey: 'j1');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('help.report')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('report.send')), findsOneWidget);
    expect(tester.widget<FilledButton>(find.byKey(const Key('report.send'))).onPressed, isNull, reason: 'pick a kind first');
    await tester.tap(find.byKey(const Key('report.kind.wrongWait')));
    await tester.enterText(find.byKey(const Key('report.note')), 'Said 10 min, took 40');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('report.send')));
    await tester.pumpAndSettle();
    expect(find.text('Report sent to the business'), findsOneWidget);
    expect(find.byKey(const Key('report.send')), findsNothing);
    expect(backend.issueReports.single.ticketId, t.id);
    expect(backend.issueReports.single.note, 'Said 10 min, took 40');
  });

  testWidgets('web guest reports a problem; the business admin sees it in Reports', (tester) async {
    final (backend, container) = await _pump(tester);
    final g = await backend.joinAsGuest(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-haircut', name: 'Usman', idempotencyKey: 'g1');
    container.read(routerProvider).go(Routes.guestTicket(g.ticket.id, g.accessToken));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('guest.report')));
    await tester.tap(find.byKey(const Key('guest.report')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('report.kind.missedTurn')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('report.send')));
    await tester.pumpAndSettle();
    expect(backend.issueReports.single.kind, IssueKind.missedTurn);

    tester.view.physicalSize = const Size(1200, 2400);
    container.read(routerProvider).go(Routes.login);
    await tester.pumpAndSettle();
    await _signIn(tester, fakeStaffPhone);
    await tester.tap(find.byKey(const Key('staff.reports')));
    await tester.pumpAndSettle();
    final card = find.byKey(const Key('reports.customerReports'));
    await tester.scrollUntilVisible(card, 400, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(Key('reports.issue.${backend.issueReports.single.id}')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('My turn was missed')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('Usman')), findsNothing, reason: 'token only');
  });

  testWidgets('need 5 more minutes: one tap on the ticket, then shows until when', (tester) async {
    final (backend, _) = await _pump(tester);
    await _signIn(tester, '03005555555');
    await tester.tap(find.byKey(const Key('home.branch.${FakeBackend.demoBranchId}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('branch.join')));
    await tester.pumpAndSettle();
    final t = backend.tickets.values.singleWhere((x) => x.status == TicketStatus.waiting && x.customerId != null);
    await tester.ensureVisible(find.byKey(const Key('ticket.pushBack')));
    await tester.tap(find.byKey(const Key('ticket.pushBack')));
    await tester.pumpAndSettle();
    expect(backend.tickets[t.id]!.heldUntil, _clock().add(const Duration(minutes: 5)));
    expect(find.byKey(const Key('ticket.pushBack')), findsNothing);
    expect(find.byKey(const Key('ticket.pushedBack')), findsOneWidget);
    expect(find.textContaining("won't be called before 12:05"), findsOneWidget);
  });

  testWidgets('terms and privacy open signed out from login, in both languages, marked draft', (tester) async {
    await _pump(tester, urdu: true);
    await tester.tap(find.byKey(const Key('login.terms')));
    await _waitForLegal(tester, 'terms');
    expect(find.byKey(const Key('legal.terms')), findsOneWidget);
    expect(find.byKey(const Key('legal.draft')), findsOneWidget);
    expect(find.textContaining('not an emergency service'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('login.phone')), findsOneWidget);

    await tester.tap(find.byKey(const Key('login.privacy')));
    await _waitForLegal(tester, 'privacy');
    expect(find.textContaining('We do not store diagnoses'), findsOneWidget);
    await tester.tap(find.text('اردو').first);
    await _waitForLegal(tester, 'privacy');
    expect(find.text('رازداری کی پالیسی'), findsWidgets);
    expect(find.textContaining('تشخیص'), findsOneWidget);
  });

  testWidgets('help shows terms, privacy and the app version', (tester) async {
    await _pump(tester);
    await _signIn(tester, '03005555555');
    await tester.tap(find.byKey(const Key('nav.profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile.help')));
    await tester.pumpAndSettle();
    expect(find.text('Queue v${AppConfig.version}'), findsOneWidget);
    await tester.tap(find.byKey(const Key('help.privacy')));
    await _waitForLegal(tester, 'privacy');
    expect(find.byKey(const Key('legal.privacy')), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('help.list')), findsOneWidget);
  });

  test('AppConfig.version matches pubspec.yaml', () {
    final line = File('pubspec.yaml').readAsLinesSync().firstWhere((l) => l.startsWith('version:'));
    expect(line.split(':')[1].trim().split('+').first, AppConfig.version);
  });
}
