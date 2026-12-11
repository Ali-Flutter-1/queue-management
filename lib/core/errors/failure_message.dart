import '../l10n/generated/app_localizations.dart';
import 'app_failure.dart';

/// Maps any error to a translated, user-facing message.
String failureMessage(AppLocalizations l10n, Object error) {
  if (error is! AppFailure) return l10n.errorGeneric;
  return switch (error.code) {
    AppErrorCode.invalidOtp => l10n.errorInvalidOtp,
    AppErrorCode.alreadyHasActiveTicket => l10n.errorAlreadyHasTicket,
    AppErrorCode.queueFull => l10n.errorQueueFull,
    AppErrorCode.counterBusy => l10n.errorCounterBusy,
    AppErrorCode.queueEmpty => l10n.queueEmptyMessage,
    AppErrorCode.forbidden => l10n.errorForbidden,
    AppErrorCode.notFound => l10n.errorNotFound,
    AppErrorCode.businessNotApproved => l10n.errorBusinessNotApproved,
    AppErrorCode.branchClosed => l10n.errorBranchClosed,
    AppErrorCode.invalidTransition => l10n.errorInvalidTransition,
    AppErrorCode.network => l10n.errorNetwork,
    AppErrorCode.invalidInput => l10n.errorInvalidInput,
    AppErrorCode.lastAdmin => l10n.errorLastAdmin,
    AppErrorCode.tooManyNoShows => l10n.errorTooManyNoShows,
    AppErrorCode.invalidCheckInCode => l10n.errorInvalidCheckInCode,
    AppErrorCode.slotUnavailable => l10n.errorSlotUnavailable,
    AppErrorCode.tooEarly => l10n.errorTooEarly,
    AppErrorCode.bedTaken => l10n.errorBedTaken,
    AppErrorCode.slugTaken => l10n.errorSlugTaken,
    AppErrorCode.wrongCounter => l10n.errorWrongCounter,
    AppErrorCode.notCheckedIn => l10n.errorNotCheckedIn,
    AppErrorCode.alreadyReported => l10n.errorAlreadyReported,
    AppErrorCode.rateLimited => l10n.errorRateLimited,
    _ => l10n.errorGeneric,
  };
}
