/// Opening hours, breaks and holidays (FR-5, docs/FLOW.md §12).
///
/// Times are minutes from midnight in the **branch-local** day (ADR-012).
/// `end` may be 1440 (= 24:00) so a day can be fully open.
library;

class TimeRange {
  const TimeRange(this.start, this.end);

  final int start;
  final int end;

  bool contains(int minute) => minute >= start && minute < end;

  bool get isValid => start >= 0 && end <= 1440 && start < end;

  bool overlaps(TimeRange o) => start < o.end && o.start < end;

  @override
  bool operator ==(Object other) => other is TimeRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);
}

/// Hours for one weekday. [open] `null` means closed all day.
class DayHours {
  const DayHours({required this.weekday, this.open, this.breaks = const []});

  /// [DateTime.monday] (1) .. [DateTime.sunday] (7).
  final int weekday;
  final TimeRange? open;
  final List<TimeRange> breaks;

  bool get isClosed => open == null;

  bool isOpenAtMinute(int minute) =>
      open != null && open!.contains(minute) && !breaks.any((b) => b.contains(minute));

  /// Empty when valid. Breaks must sit inside opening hours and not overlap.
  List<ScheduleProblem> validate() {
    if (open == null) return const [];
    final problems = <ScheduleProblem>[];
    if (!open!.isValid) problems.add(ScheduleProblem.openAfterClose);
    for (var i = 0; i < breaks.length; i++) {
      final b = breaks[i];
      if (!b.isValid || b.start < open!.start || b.end > open!.end) {
        problems.add(ScheduleProblem.breakOutsideHours);
      }
      for (var j = i + 1; j < breaks.length; j++) {
        if (b.overlaps(breaks[j])) problems.add(ScheduleProblem.breaksOverlap);
      }
    }
    return problems;
  }

  DayHours copyWith({TimeRange? Function()? open, List<TimeRange>? breaks}) => DayHours(
        weekday: weekday,
        open: open != null ? open() : this.open,
        breaks: breaks ?? this.breaks,
      );
}

enum ScheduleProblem { openAfterClose, breakOutsideHours, breaksOverlap }

class Holiday {
  const Holiday({required this.date, this.reason});

  /// Branch-local date; time part ignored.
  final DateTime date;
  final String? reason;
}

class BranchSchedule {
  BranchSchedule({required List<DayHours> week, this.holidays = const []})
      : assert(week.length == 7 && week.map((d) => d.weekday).toSet().length == 7,
            'week needs one entry per weekday'),
        week = List.unmodifiable([...week]..sort((a, b) => a.weekday.compareTo(b.weekday)));

  /// Exactly 7 entries, Monday first.
  final List<DayHours> week;
  final List<Holiday> holidays;

  /// 00:00–24:00 every day. Used for demo data.
  factory BranchSchedule.alwaysOpen() => BranchSchedule(week: [
        for (var d = DateTime.monday; d <= DateTime.sunday; d++)
          DayHours(weekday: d, open: const TimeRange(0, 1440)),
      ]);

  /// Default for a newly registered business: Mon–Sat 09:00–21:00, Sunday closed.
  factory BranchSchedule.defaultHours() => BranchSchedule(week: [
        for (var d = DateTime.monday; d <= DateTime.sunday; d++)
          DayHours(weekday: d, open: d == DateTime.sunday ? null : const TimeRange(540, 1260)),
      ]);

  DayHours day(int weekday) => week[weekday - 1];

  bool isHoliday(DateTime localDate) => holidays.any((h) =>
      h.date.year == localDate.year && h.date.month == localDate.month && h.date.day == localDate.day);

  /// Whether customers can join remotely at [local] (branch-local time).
  /// Closed on holidays, outside hours and during breaks (ADR-021).
  bool isOpenAt(DateTime local) {
    if (isHoliday(local)) return false;
    return day(local.weekday).isOpenAtMinute(local.hour * 60 + local.minute);
  }

  /// Empty when every day is valid.
  List<ScheduleProblem> validate() => [for (final d in week) ...d.validate()];

  BranchSchedule copyWith({List<DayHours>? week, List<Holiday>? holidays}) =>
      BranchSchedule(week: week ?? this.week, holidays: holidays ?? this.holidays);
}
