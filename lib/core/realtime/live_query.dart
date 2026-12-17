import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connection_status.dart';
import 'realtime_client.dart';
import 'realtime_providers.dart';

/// Fetches [fetch] once, then again on every realtime event for [branchId]
/// (ADR-007: events mean "refetch").
///
/// Offline handling (ADR-046):
/// - If the first fetch fails, the stream errors so the screen can show
///   "No connection · Try again" (and Riverpod retries network failures).
/// - After that, failures never replace the data: the screen keeps the last
///   known value (NFR-7) while the offline banner shows.
/// - If a refetch fails or the realtime connection drops, it retries with
///   backoff (1s, 2s, 4s … 30s) and resubscribes once a fetch succeeds.
Stream<T> liveQuery<T>(Ref ref, String branchId, Future<T> Function() fetch) {
  final realtime = ref.watch(realtimeClientProvider);
  final status = ref.read(connectionOnlineProvider.notifier);
  StreamSubscription<BranchEvent>? events;
  Timer? retry;
  var attempt = 0;
  var cancelled = false;
  late final StreamController<T> out;

  Future<bool> load({bool first = false}) async {
    try {
      final value = await fetch();
      if (cancelled) return false;
      status.online();
      out.add(value);
      return true;
    } catch (e, st) {
      if (cancelled) return false;
      status.reportError(e);
      if (first) {
        out.addError(e, st);
        await out.close();
      }
      return false;
    }
  }

  late void Function() listen;

  void recoverLater() {
    if (cancelled || (retry?.isActive ?? false)) return;
    final delay = Duration(seconds: min(30, 1 << min(attempt, 5)));
    attempt++;
    retry = Timer(delay, () async {
      final ok = await load();
      if (cancelled) return;
      if (!ok) return recoverLater();
      attempt = 0;
      if (events == null) listen();
    });
  }

  void dropped() {
    events?.cancel();
    events = null;
    recoverLater();
  }

  listen = () {
    events = realtime.watchBranch(branchId).listen(
      (_) async {
        if (!await load()) recoverLater();
      },
      onError: (Object _) => dropped(),
      onDone: dropped,
      cancelOnError: true,
    );
  };

  out = StreamController<T>(
    onListen: () async {
      if (await load(first: true) && !cancelled) listen();
    },
    onCancel: () {
      cancelled = true;
      retry?.cancel();
      return events?.cancel();
    },
  );
  return out.stream;
}
