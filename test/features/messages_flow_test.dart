import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';

void main() {
  testWidgets('FR-27: admin sees today\'s messages live and switches WhatsApp to SMS', (tester) async {
    tester.view.physicalSize = const Size(900, 3000);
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

    expect(find.text('Customer messages'), findsOneWidget);
    expect(find.byKey(const Key('settings.messagesEmpty')), findsOneWidget);

    // A web guest with a phone joins: the log updates without a refresh.
    await backend.joinAsGuest(
        branchId: FakeBackend.demoBranchId,
        serviceId: 'svc-haircut',
        name: 'Usman',
        phone: '03111111111',
        idempotencyKey: 'guest-1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings.messagesEmpty')), findsNothing);
    expect(find.textContaining('0311•••11'), findsOneWidget);
    expect(find.text('Usman'), findsNothing, reason: 'no names in the log');
    expect(find.textContaining('Confirmed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings.notify.sms')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings.save')));
    await tester.pumpAndSettle();
    expect(backend.branches[FakeBackend.demoBranchId]!.notifyChannel, NotifyChannel.sms);
    expect(find.byKey(const Key('settings.saveBar')), findsNothing);
  });
}
