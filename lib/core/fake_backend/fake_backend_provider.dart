import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'fake_backend.dart';

/// Single shared fake backend. Remove once a real backend exists (ADR-004);
/// the repository providers in each feature's `data/` then point to real
/// implementations instead.
final fakeBackendProvider = Provider<FakeBackend>((ref) {
  final backend = FakeBackend(seedHistory: true, sweepEvery: const Duration(seconds: 15));
  ref.onDispose(backend.dispose);
  return backend;
});
