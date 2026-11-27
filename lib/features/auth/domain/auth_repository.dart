import '../../../core/auth/session.dart';

abstract interface class AuthRepository {
  /// Sends an OTP by SMS. Throws AppFailure on rate limit / network.
  Future<void> requestOtp(String phone);

  /// Throws AppFailure(INVALID_OTP) on a wrong code.
  Future<Session> verifyOtp(String phone, String code);

  /// Restores a saved session, or `null` if signed out.
  Future<Session?> currentSession();

  Future<void> signOut();
}
