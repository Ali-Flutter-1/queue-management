/// Appointment slots (FR-14, docs/FLOW.md §15). Pure rules shared by the fake
/// backend and any real server implementation.
library;

import 'entities.dart';
import 'schedule.dart';

/// Customers can book from today up to this many days ahead (today = day 0).
const int bookingWindowDays = 14;

/// A slot must start at least this far in the future to be booked/rescheduled.
const Duration bookingLeadTime = Duration(minutes: 15);

/// A BOOKED ticket joins today's line (BOOKED → WAITING) this long before its
/// slot, so it is called as soon as the slot is due (ADR-027).
const Duration appointmentActivationLead = Duration(minutes: 30);

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

/// Bookable dates from [now]'s date, inclusive.
List<DateTime> bookingDays(DateTime now) => [
      for (var i = 0; i < bookingWindowDays; i++) dateOnly(now).add(Duration(days: i)),
    ];

/// Slot start times on [date] (branch-local): back-to-back slots of
/// [slotMinutes] from opening, fully inside opening hours, not overlapping a
/// break, not on a holiday, outside the booking window, or too soon.
List<DateTime> slotStarts({
  required BranchSchedule schedule,
  required DateTime date,
  required int slotMinutes,
  required DateTime now,
}) {
  final day = dateOnly(date);
  final today = dateOnly(now);
  if (slotMinutes < 1 || day.isBefore(today) || !day.isBefore(today.add(const Duration(days: bookingWindowDays)))) {
    return const [];
  }
  if (schedule.isHoliday(day)) return const [];
  final hours = schedule.day(day.weekday);
  final open = hours.open;
  if (open == null) return const [];

  final earliest = now.add(bookingLeadTime);
  return [
    for (var m = open.start; m + slotMinutes <= open.end; m += slotMinutes)
      if (!hours.breaks.any((b) => b.overlaps(TimeRange(m, m + slotMinutes))))
        if (!day.add(Duration(minutes: m)).isBefore(earliest)) day.add(Duration(minutes: m)),
  ];
}

/// Length of one appointment for [s].
int slotLengthOf(Service s) => s.slotMinutes ?? s.avgMinutes;

class SlotAvailability {
  const SlotAvailability({required this.start, required this.remaining});

  final DateTime start;
  final int remaining;

  bool get isFree => remaining > 0;
}
