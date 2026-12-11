/// Error codes from docs/ARCHITECTURE.md §3. Every backend implementation maps
/// its errors to these so the UI handles them in one way.
enum AppErrorCode {
  queueEmpty('QUEUE_EMPTY'),
  alreadyHasActiveTicket('ALREADY_HAS_ACTIVE_TICKET'),
  queueFull('QUEUE_FULL'),
  branchClosed('BRANCH_CLOSED'),
  invalidTransition('INVALID_TRANSITION'),
  bedTaken('BED_TAKEN'),
  notCheckedIn('NOT_CHECKED_IN'),
  forbidden('FORBIDDEN'),
  businessNotApproved('BUSINESS_NOT_APPROVED'),
  counterBusy('COUNTER_BUSY'),
  invalidOtp('INVALID_OTP'),
  invalidInput('INVALID_INPUT'),
  lastAdmin('LAST_ADMIN'),
  tooManyNoShows('TOO_MANY_NO_SHOWS'),
  invalidCheckInCode('INVALID_CHECK_IN_CODE'),
  slotUnavailable('SLOT_UNAVAILABLE'),
  tooEarly('TOO_EARLY'),
  slugTaken('SLUG_TAKEN'),
  wrongCounter('WRONG_COUNTER'),
  notFound('NOT_FOUND'),
  alreadyReported('ALREADY_REPORTED'),
  rateLimited('RATE_LIMITED'),
  network('NETWORK'),
  unknown('UNKNOWN');

  const AppErrorCode(this.wire);

  final String wire;

  static AppErrorCode fromWire(String? value) =>
      values.firstWhere((c) => c.wire == value, orElse: () => unknown);
}

class AppFailure implements Exception {
  const AppFailure(this.code, [this.message]);

  final AppErrorCode code;
  final String? message;

  @override
  String toString() => 'AppFailure(${code.wire}${message == null ? '' : ': $message'})';
}
