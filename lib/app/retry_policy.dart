import '../core/errors/app_failure.dart';

/// Riverpod 3 retries failing providers by default. Only network failures are
/// worth retrying; business errors (FORBIDDEN, NOT_FOUND, ...) are final.
Duration? appRetry(int retryCount, Object error) {
  if (error is AppFailure && error.code == AppErrorCode.network && retryCount < 5) {
    return Duration(milliseconds: 500 * (1 << retryCount));
  }
  return null;
}
