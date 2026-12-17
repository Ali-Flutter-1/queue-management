import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../domain/discovery_repository.dart';

/// Today's hours for a branch: "Open 24 hours", "Open today 09:00–21:00",
/// "Closed today" or the holiday notice.
String todayHoursLabel(AppLocalizations l10n, BranchDetails d) {
  if (d.isHolidayToday) return l10n.holidayToday;
  final open = d.today.open;
  if (open == null) return l10n.closedToday;
  if (open.start == 0 && open.end >= 24 * 60) return l10n.openAllDay;
  return l10n.openToday(formatMinutes(open.start), formatMinutes(open.end));
}
