import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:queue_domain/phone.dart';
import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart';

import '../generated/protocol.dart';
import 'core.dart';

/// Code every phone gets in development and test runs (same as the app's
/// demo backend). Never used in staging or production.
const devOtpCode = '123456';
const otpLifetime = Duration(minutes: 5);
const otpMaxAttempts = 5;
const otpMaxRequests = 3;
const otpRequestWindow = Duration(minutes: 10);

/// Per caller address, per hour (ADR-050). High because of mobile CGNAT.
const otpMaxRequestsPerIp = 60;
const otpMaxVerifiesPerIp = 120;

/// Sends the SMS. No provider yet (ADR-004 follow-up): production refuses
/// to issue codes until one is set.
typedef OtpSender = Future<void> Function(Session session, String phone, String code);

OtpSender? productionOtpSender;

/// Fixed code [devOtpCode], no SMS: development, tests, and demo mode.
bool _isDevRun(Session s) {
  final mode = s.serverpod.runMode;
  return mode == ServerpodRunMode.development || mode == ServerpodRunMode.test || isDemoMode;
}

String _hash(Session s, String phone, String code) {
  final pepper = serverPepper(s);
  return Hmac(sha256, utf8.encode(pepper)).convert(utf8.encode('$phone:$code')).toString();
}

/// Login phone form (03xxxxxxxxx); INVALID_INPUT otherwise. Staff invites
/// use it too, so an invite matches the number the person signs in with.
String normalizeLoginPhone(String input) => _normalized(input);

String _normalized(String input) {
  final phone = normalizePkPhone(input);
  if (!isValidPkMobile(phone)) throw fail('INVALID_INPUT', 'phone');
  return phone;
}

Future<void> requestOtp(Session s, String rawPhone) async {
  final phone = _normalized(rawPhone);
  // Per phone below; per address here, so one caller can't text many numbers.
  await rateLimitIp(s, 'otp_request', max: otpMaxRequestsPerIp, window: const Duration(hours: 1));
  final now = serverClock();
  final recent = await OtpChallenge.db.count(
    s,
    where: (t) => t.phone.equals(phone) & (t.createdAt > now.subtract(otpRequestWindow)),
  );
  if (recent >= otpMaxRequests) throw fail('RATE_LIMITED');
  final String code;
  if (_isDevRun(s)) {
    code = devOtpCode;
  } else {
    final sender = productionOtpSender;
    if (sender == null) throw fail('UNKNOWN', 'SMS provider not configured');
    final rnd = Random.secure();
    code = List.generate(6, (_) => rnd.nextInt(10)).join();
    await sender(s, phone, code);
  }
  await OtpChallenge.db.insertRow(
    s,
    OtpChallenge(phone: phone, codeHash: _hash(s, phone, code), expiresAt: now.add(otpLifetime), createdAt: now),
  );
}

/// Checks the newest unexpired code, then signs in (creating the person on
/// first sign-in) and returns Serverpod JWT tokens.
Future<AuthSuccess> verifyOtp(Session s, String rawPhone, String code) async {
  final phone = _normalized(rawPhone);
  await rateLimitIp(s, 'otp_verify', max: otpMaxVerifiesPerIp, window: const Duration(hours: 1));
  final now = serverClock();
  final challenge = await OtpChallenge.db.findFirstRow(
    s,
    where: (t) => t.phone.equals(phone) & (t.expiresAt > now),
    orderBy: (t) => t.createdAt,
    orderDescending: true,
  );
  if (challenge == null) throw fail('INVALID_OTP');
  // Count the attempt atomically before checking, so parallel guesses can't
  // all read the same count and slip past the limit.
  final counted = await s.db.unsafeQuery(
    'UPDATE "otp_challenge" SET "attempts" = "attempts" + 1 WHERE "id" = @id AND "attempts" < @max RETURNING "id"',
    parameters: QueryParameters.named({'id': challenge.id, 'max': otpMaxAttempts}),
  );
  if (counted.isEmpty) throw fail('INVALID_OTP');
  if (!sameSecret(challenge.codeHash, _hash(s, phone, code.trim()))) throw fail('INVALID_OTP');
  await OtpChallenge.db.deleteWhere(s, where: (t) => t.phone.equals(phone));
  var user = await findOrCreateUser(s, phone);
  if (user.signedInAt == null) user = await AppUser.db.updateRow(s, user.copyWith(signedInAt: now));
  return AuthServices.instance.tokenManager.issueToken(s, authUserId: user.authUserId, method: 'phone');
}

Future<AppUser> findOrCreateUser(Session s, String phone, {String? name, bool platformAdmin = false}) async {
  final existing = await AppUser.db.findFirstRow(s, where: (t) => t.phone.equals(phone));
  if (existing != null) return existing;
  // One transaction, serialised per phone: two first sign-ins (or a sign-in
  // and a staff invite) at once make one person and no orphan auth user.
  return s.db.transaction((tx) async {
    await s.db.unsafeQuery(
      'SELECT pg_advisory_xact_lock(hashtext(@key))',
      parameters: QueryParameters.named({'key': 'app_user:$phone'}),
      transaction: tx,
    );
    final again = await AppUser.db.findFirstRow(s, where: (t) => t.phone.equals(phone), transaction: tx);
    if (again != null) return again;
    final authUser = await AuthServices.instance.authUsers.create(s, transaction: tx);
    return AppUser.db.insertRow(
      s,
      AppUser(authUserId: authUser.id, phone: phone, name: name, isPlatformAdmin: platformAdmin, createdAt: serverClock()),
      transaction: tx,
    );
  });
}
