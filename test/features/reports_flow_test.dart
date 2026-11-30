import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';
import 'package:queue/core/utils/clock.dart';

DateTime _clock() => DateTime(2026, 11, 25, 12);

String _kpi(WidgetTester tester, String key) {
  final texts = tester.widgetList<Text>(
      find.descendant(of: find.byKey(Key('reports.kpi.$key')), matching: find.byType(Text)));
  return texts.last.data!;
}

void main() {
  testWidgets('admin opens reports, switches range, toggles the table', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final backend = FakeBackend(clock: _clock, seedHistory: true);
    addTearDown(backend.dispose);
    await tester.pumpWidget(ProviderScope(
      retry: appRetry,
      overrides: [
        fakeBackendProvider.overrideWithValue(backend),
        clockProvider.overrideWithValue(_clock),
      ],
      child: const QueueApp(),
    ));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.phone')), fakeStaffPhone);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
    await tester.tap(find.byKey(const Key('login.submit')));
    await tester.pumpAndSettle();

    // Serve one customer today so "Today" has data.
    final t = await backend.callNext('ctr-1', idempotencyKey: 'a');
    await backend.act(t.id, TicketAction.start, idempotencyKey: 'b');
    await backend.act(t.id, TicketAction.complete, idempotencyKey: 'c');

    await tester.tap(find.byKey(const Key('staff.reports')));
    await tester.pumpAndSettle();
    expect(find.text('Reports'), findsOneWidget);

    // Default: last 7 days, from seeded history.
    expect(int.parse(_kpi(tester, 'served')), greaterThan(20));
    expect(_kpi(tester, 'noShow'), endsWith('%'));
    expect(find.text('Arrivals by hour'), findsOneWidget);
    expect(find.text('Served and no-shows per day'), findsOneWidget);
    expect(find.byKey(const Key('reports.byService')), findsOneWidget);
    expect(find.byKey(const Key('reports.byCounter')), findsOneWidget);
    expect(_kpi(tester, 'revenue'), startsWith('Rs '));
    expect(_kpi(tester, 'left'), contains('%'));
    expect(find.byKey(const Key('reports.leftAfterWaiting')), findsOneWidget);

    await tester.tap(find.byKey(const Key('reports.dailyToggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reports.dailyTable')), findsOneWidget);

    await tester.tap(find.descendant(of: find.byKey(const Key('reports.range')), matching: find.text('Today')));
    await tester.pumpAndSettle();
    expect(_kpi(tester, 'served'), '1');
    expect(find.text('Served and no-shows per day'), findsNothing, reason: 'one day: no daily chart');
  });
}
