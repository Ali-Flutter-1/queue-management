import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/appointments.dart';
import 'package:queue/core/domain/schedule.dart';

// Wed 2026-11-25 12:00. Default hours: Mon–Sat 09:00–21:00, Sun closed.
final _now = DateTime(2026, 11, 25, 12);
final _thu = DateTime(2026, 11, 26);

List<String> _times(List<DateTime> starts) =>
    [for (final s in starts) '${s.hour.toString().padLeft(2, '0')}:${s.minute.toString().padLeft(2, '0')}'];

void main() {
  final hours = BranchSchedule.defaultHours();

  test('back-to-back slots inside opening hours; last one must fit', () {
    final s = slotStarts(schedule: hours, date: _thu, slotMinutes: 45, now: _now);
    expect(_times(s).first, '09:00');
    expect(_times(s)[1], '09:45');
    // 09:00 + 16×45 = 21:00 would end at 21:45 → last start is 20:15.
    expect(_times(s).last, '20:15');
  });

  test('slots overlapping a break are skipped', () {
    final withBreak = hours.copyWith(week: [
      for (final d in hours.week)
        d.weekday == DateTime.thursday ? d.copyWith(breaks: const [TimeRange(780, 840)]) : d,
    ]);
    final s = _times(slotStarts(schedule: withBreak, date: _thu, slotMinutes: 30, now: _now));
    expect(s, containsAll(['12:30', '14:00']));
    expect(s, isNot(contains('13:00')));
    expect(s, isNot(contains('13:30')));
  });

  test('today: only slots at least the lead time ahead', () {
    final s = _times(slotStarts(schedule: hours, date: _now, slotMinutes: 30, now: _now));
    expect(s.first, '12:30', reason: '12:00 is too soon (lead 15 min)');
    final s2 = _times(slotStarts(schedule: hours, date: _now, slotMinutes: 30, now: DateTime(2026, 11, 25, 12, 10)));
    expect(s2.first, '12:30');
    final s3 = _times(slotStarts(schedule: hours, date: _now, slotMinutes: 30, now: DateTime(2026, 11, 25, 12, 20)));
    expect(s3.first, '13:00');
  });

  test('closed days, holidays, past days and beyond the window are empty', () {
    expect(slotStarts(schedule: hours, date: DateTime(2026, 11, 29), slotMinutes: 30, now: _now), isEmpty);
    final holiday = hours.copyWith(holidays: [Holiday(date: _thu)]);
    expect(slotStarts(schedule: holiday, date: _thu, slotMinutes: 30, now: _now), isEmpty);
    expect(slotStarts(schedule: hours, date: DateTime(2026, 11, 24), slotMinutes: 30, now: _now), isEmpty);
    final lastDay = DateTime(2026, 11, 25).add(const Duration(days: bookingWindowDays - 1));
    expect(slotStarts(schedule: BranchSchedule.alwaysOpen(), date: lastDay, slotMinutes: 30, now: _now), isNotEmpty);
    expect(
      slotStarts(schedule: BranchSchedule.alwaysOpen(), date: lastDay.add(const Duration(days: 1)), slotMinutes: 30, now: _now),
      isEmpty,
    );
  });

  test('booking days cover the window starting today', () {
    final days = bookingDays(_now);
    expect(days.length, bookingWindowDays);
    expect(days.first, DateTime(2026, 11, 25));
  });
}
