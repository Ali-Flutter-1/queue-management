import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart';

import '../business/phone_auth.dart' as auth;

/// Sign in with a phone number and a one-time code.
class PhoneAuthEndpoint extends Endpoint {
  Future<void> requestCode(Session session, String phone) => auth.requestOtp(session, phone);

  Future<AuthSuccess> verifyCode(Session session, String phone, String code) =>
      auth.verifyOtp(session, phone, code);
}
