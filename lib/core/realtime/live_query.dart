import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'realtime_providers.dart';

/// Fetches [fetch] once, then again on every realtime event for [branchId]
/// (ADR-007: events mean "refetch").
///
/// After the first success, failed refetches are swallowed so the screen keeps
/// showing the last known data (NFR-7). Screens show its age where it matters.
Stream<T> liveQuery<T>(Ref ref, String branchId, Future<T> Function() fetch) async* {
  yield await fetch();
  await for (final _ in ref.watch(realtimeClientProvider).watchBranch(branchId)) {
    try {
      yield await fetch();
    } catch (_) {
      // Keep last value; next event retries.
    }
  }
}
