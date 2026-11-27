import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session.dart';
import '../data/auth_providers.dart';

/// Current session; `null` when signed out. The router listens to this.
final sessionControllerProvider =
    AsyncNotifierProvider<SessionController, Session?>(SessionController.new);

class SessionController extends AsyncNotifier<Session?> {
  @override
  Future<Session?> build() => ref.read(authRepositoryProvider).currentSession();

  Future<void> requestOtp(String phone) =>
      ref.read(authRepositoryProvider).requestOtp(phone);

  /// Throws AppFailure on a wrong code so the screen can show it.
  Future<void> verifyOtp(String phone, String code) async {
    final session = await ref.read(authRepositoryProvider).verifyOtp(phone, code);
    state = AsyncData(session);
  }

  /// Re-reads the session, e.g. after registering a business or being invited,
  /// so new memberships (and route guards) take effect.
  Future<void> refresh() async {
    state = AsyncData(await ref.read(authRepositoryProvider).currentSession());
  }

  Future<void> signOut() async {
    await ref.read(authRepositoryProvider).signOut();
    state = const AsyncData(null);
  }
}
