/// Opening hours, breaks and holidays (FR-5, docs/FLOW.md §12).
///
/// Times are minutes from midnight in the **branch-local** day (ADR-012).
/// `end` may be 1440 (= 24:00) so a day can be fully open.
library;

import 'dart:convert';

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
      : week = List.unmodifiable(_checkedWeek(week)..sort((a, b) => a.weekday.compareTo(b.weekday)));

  /// A real check, not an assert: a bad week saved from any client would
  /// otherwise break every lookup for that branch in production.
  static List<DayHours> _checkedWeek(List<DayHours> week) {
    final days = week.map((d) => d.weekday).toSet();
    if (week.length != 7 || days.length != 7 || days.any((d) => d < 1 || d > 7)) {
      throw ArgumentError.value(week.length, 'week', 'needs one entry per weekday 1-7');
    }
    return [...week];
  }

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

/// What a customer sees next to a place: open (until when), on a break
/// (back when), or closed (opens when). Shown in Saved places.
enum OpenStatus { open, onBreak, closed }

class OpenState {
  const OpenState(this.status, this.changesAt, {this.breakNext = false});

  final OpenStatus status;

  /// Open now and [changesAt] is the start of a break, not closing time.
  final bool breakNext;

  /// Open → when it stops; on break / closed → when it reopens. Null when
  /// nothing changes in the next [_lookAheadDays] days (open 24/7, or no
  /// hours set).
  final DateTime? changesAt;
}

const _lookAheadDays = 8;

/// Branch-local [local]. Holidays, breaks and closed days all count.
OpenState openStateAt(BranchSchedule s, DateTime local) {
  final open = s.isOpenAt(local);
  final OpenStatus status;
  if (open) {
    status = OpenStatus.open;
  } else {
    final d = s.day(local.weekday);
    final m = local.hour * 60 + local.minute;
    final inBreak = !s.isHoliday(local) && d.open != null && d.open!.contains(m) && d.breaks.any((b) => b.contains(m));
    status = inBreak ? OpenStatus.onBreak : OpenStatus.closed;
  }
  // Every instant the state can flip: midnights (holidays), opening, closing
  // and break edges. The first one that differs from now is the change.
  final today = DateTime(local.year, local.month, local.day);
  final candidates = <DateTime>[];
  for (var i = 0; i <= _lookAheadDays; i++) {
    final day = DateTime(today.year, today.month, today.day + i);
    candidates.add(day);
    final h = s.day(day.weekday);
    if (h.open == null) continue;
    for (final minute in [h.open!.start, h.open!.end, for (final b in h.breaks) ...[b.start, b.end]]) {
      candidates.add(day.add(Duration(minutes: minute)));
    }
  }
  candidates.sort();
  for (final c in candidates) {
    if (c.isAfter(local) && s.isOpenAt(c) != open) {
      final m = c.hour * 60 + c.minute;
      final h = s.day(c.weekday);
      final breakNext = open && !s.isHoliday(c) && h.breaks.any((b) => b.start == m);
      return OpenState(status, c, breakNext: breakNext);
    }
  }
  return OpenState(status, null);
}

// ------------------------------------------------------------------ codec

/// JSON for storing / sending a schedule (server column `branch.scheduleJson`).
/// Holidays are `yyyy-mm-dd` branch-local dates.
String encodeSchedule(BranchSchedule s) => jsonEncode({
      'week': [
        for (final d in s.week)
          {
            'd': d.weekday,
            if (d.open != null) 'o': [d.open!.start, d.open!.end],
            'b': [for (final b in d.breaks) [b.start, b.end]],
          },
      ],
      'h': [
        for (final h in s.holidays)
          {
            'date': '${h.date.year.toString().padLeft(4, '0')}-${h.date.month.toString().padLeft(2, '0')}-'
                '${h.date.day.toString().padLeft(2, '0')}',
            if (h.reason != null) 'r': h.reason,
          },
      ],
    });

BranchSchedule decodeSchedule(String json) {
  final m = jsonDecode(json) as Map<String, dynamic>;
  TimeRange range(List<dynamic> v) => TimeRange(v[0] as int, v[1] as int);
  return BranchSchedule(
    week: [
      for (final d in (m['week'] as List).cast<Map<String, dynamic>>())
        DayHours(
          weekday: d['d'] as int,
          open: d['o'] == null ? null : range(d['o'] as List),
          breaks: [for (final b in (d['b'] as List? ?? const [])) range(b as List)],
        ),
    ],
    holidays: [
      for (final h in (m['h'] as List? ?? const []).cast<Map<String, dynamic>>())
        () {
          final p = (h['date'] as String).split('-').map(int.parse).toList();
          return Holiday(date: DateTime(p[0], p[1], p[2]), reason: h['r'] as String?);
        }(),
    ],
  );
}
