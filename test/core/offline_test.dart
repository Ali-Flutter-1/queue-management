import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:queue/app/app.dart';
import 'package:queue/app/error_view.dart';
import 'package:queue/app/retry_policy.dart';
import 'package:queue/core/auth/session.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';
import 'package:queue/core/fake_backend/fake_backend_provider.dart';
import 'package:queue/core/l10n/generated/app_localizations.dart';
import 'package:queue/core/realtime/connection_status.dart';
import 'package:queue/core/realtime/live_query.dart';
import 'package:queue/core/realtime/realtime_client.dart';
import 'package:queue/core/realtime/realtime_providers.dart';
import 'package:queue/core/server_backend/server_mappers.dart';
import 'package:queue/core/utils/run_action.dart';
import 'package:queue/features/auth/data/auth_providers.dart';
import 'package:queue/features/auth/domain/auth_repository.dart';
import 'package:queue/features/discovery/data/discovery_providers.dart';
import 'package:queue/features/discovery/domain/discovery_repository.dart';
import 'package:queue_client/queue_client.dart' as api;

const _network = AppFailure(AppErrorCode.network);

/// Auth that fails like a phone with no signal until [offline] is cleared.
class _FlakyAuth implements AuthRepository {
  _FlakyAuth(this.inner);

  final FakeBackend inner;
  bool offline = true;

  @override
  Future<Session?> currentSession() => offline ? Future.error(_network) : inner.currentSession();

  @override
  Future<void> requestOtp(String phone) => inner.requestOtp(phone);

  @override
  Future<Session> verifyOtp(String phone, String code) => inner.verifyOtp(phone, code);

  @override
  Future<void> signOut() => inner.signOut();
}

/// Every discovery call fails with a network error.
class _OfflineDiscovery implements DiscoveryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<Never>.error(_network);
}

/// Realtime whose connection the test can drop.
class _Realtime implements RealtimeClient {
  var subscriptions = 0;
  StreamController<BranchEvent>? current;

  @override
  Stream<BranchEvent> watchBranch(String branchId) {
    subscriptions++;
    current = StreamController<BranchEvent>();
    return current!.stream;
  }

  void push() => current!.add(const QueueUpdated('b1', 1, serviceId: ''));
}

void main() {
  group('failureOf maps "no connection" errors to network', () {
    for (final e in <Object>[
      TimeoutException('slow'),
      const SocketException('no route'),
      const HttpException('closed'),
      const api.ServerpodClientException('offline', -1),
      const api.WebSocketConnectException('down'),
    ]) {
      test('${e.runtimeType}', () => expect(failureOf(e).code, AppErrorCode.network));
    }

    test('a server answer is not a network error', () {
      expect(failureOf(const api.ServerpodClientException('no', 403)).code, AppErrorCode.forbidden);
      expect(failureOf(StateError('bug')).code, AppErrorCode.unknown);
    });
  });

  group('liveQuery offline', () {
    late _Realtime realtime;
    late ProviderContainer container;
    var offline = false;
    var fetches = 0;
    final provider = StreamProvider.autoDispose<int>(
      (ref) => liveQuery(ref, 'b1', () async {
        fetches++;
        if (offline) throw _network;
        return fetches;
      }),
    );

    setUp(() {
      realtime = _Realtime();
      offline = false;
      fetches = 0;
      container = ProviderContainer(
        retry: (_, _) => null,
        overrides: [realtimeClientProvider.overrideWithValue(realtime)],
      );
      addTearDown(container.dispose);
    });

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('keeps the last value and goes offline when a refetch fails', () async {
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await settle();
      expect(container.read(provider).value, 1);

      offline = true;
      realtime.push();
      await settle();
      expect(container.read(provider).value, 1, reason: 'last known data stays (NFR-7)');
      expect(container.read(provider).hasError, isFalse);
      expect(container.read(connectionOnlineProvider), isFalse);
    });

    test('reconnects after the realtime connection drops', () async {
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await settle();
      expect(realtime.subscriptions, 1);

      offline = true;
      await realtime.current!.close(); // connection lost
      await Future<void>.delayed(const Duration(milliseconds: 1100));
      expect(container.read(connectionOnlineProvider), isFalse);
      expect(realtime.subscriptions, 1, reason: 'no resubscribe while fetches fail');

      offline = false;
      await Future<void>.delayed(const Duration(milliseconds: 2100));
      expect(container.read(connectionOnlineProvider), isTrue);
      expect(realtime.subscriptions, 2);
      final before = container.read(provider).value!;
      realtime.push();
      await settle();
      expect(container.read(provider).value, greaterThan(before), reason: 'live again');
    });

    test('a failed first fetch is an error the screen can retry', () async {
      offline = true;
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);
      await settle();
      await settle();
      expect(container.read(provider).error, _network);
    });
  });

  group('screens offline', () {
    void tall(WidgetTester tester) {
      tester.view.physicalSize = const Size(900, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    testWidgets('launch offline: Try again instead of signing out', (tester) async {
      tall(tester);
      final backend = FakeBackend();
      addTearDown(backend.dispose);
      final auth = _FlakyAuth(backend);
      await tester.pumpWidget(ProviderScope(
        retry: (_, _) => null,
        overrides: [
          fakeBackendProvider.overrideWithValue(backend),
          authRepositoryProvider.overrideWithValue(auth),
        ],
        child: const QueueApp(),
      ));
      await tester.pumpAndSettle();

      expect(find.text("You're offline"), findsOneWidget);
      expect(find.byKey(const Key('login.phone')), findsNothing);

      auth.offline = false;
      await tester.tap(find.byKey(const Key('error.retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('login.phone')), findsOneWidget);
    });

    testWidgets('home offline shows the offline state, not a crash', (tester) async {
      tall(tester);
      final backend = FakeBackend();
      addTearDown(backend.dispose);
      await tester.pumpWidget(ProviderScope(
        retry: appRetry,
        overrides: [
          fakeBackendProvider.overrideWithValue(backend),
          discoveryRepositoryProvider.overrideWithValue(_OfflineDiscovery()),
        ],
        child: const QueueApp(),
      ));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login.phone')), '03001234567');
      await tester.tap(find.byKey(const Key('login.submit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login.code')), fakeOtpCode);
      await tester.tap(find.byKey(const Key('login.submit')));
      // Riverpod retries network failures with backoff before giving up.
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(seconds: 1));
      }

      expect(tester.takeException(), isNull);
      expect(find.text("You're offline"), findsOneWidget);
      expect(find.byKey(const Key('error.retry')), findsOneWidget);
      await tester.tap(find.byKey(const Key('error.retry')));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      // Leave the screen so the auto-retry timer is disposed.
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('an action offline explains and shows the banner', (tester) async {
      await tester.pumpWidget(ProviderScope(
        child: Consumer(
          builder: (context, ref, _) => MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => _Banner(child: child!),
            home: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => runAction(context, () => Future.error(_network)),
                  child: const Text('go'),
                ),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('go'));
      await tester.pumpAndSettle();
      expect(find.text('No internet connection. Check your connection and try again.'), findsOneWidget);
      expect(find.byKey(const Key('offline.banner')), findsOneWidget);
    });
  });
}

class _Banner extends ConsumerWidget {
  const _Banner({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      OfflineBanner(offline: !ref.watch(connectionOnlineProvider), child: child);
}
