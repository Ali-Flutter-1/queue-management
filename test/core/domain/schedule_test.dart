import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/schedule.dart';

// 2026-11-23 is a Monday, 2026-11-29 a Sunday.
DateTime _mon(int h, [int m = 0]) => DateTime(2026, 11, 23, h, m);

void main() {
  group('BranchSchedule.isOpenAt (FR-5)', () {
    test('default hours: Mon–Sat 09:00–21:00, Sunday closed', () {
      final s = BranchSchedule.defaultHours();
      expect(s.isOpenAt(_mon(8, 59)), isFalse);
      expect(s.isOpenAt(_mon(9)), isTrue);
      expect(s.isOpenAt(_mon(20, 59)), isTrue);
      expect(s.isOpenAt(_mon(21)), isFalse, reason: 'closing time is exclusive');
      expect(s.isOpenAt(DateTime(2026, 11, 29, 12)), isFalse);
    });

    test('closed during breaks', () {
      final s = BranchSchedule.defaultHours();
      final withBreak = s.copyWith(week: [
        for (final d in s.week)
          d.weekday == DateTime.monday ? d.copyWith(breaks: const [TimeRange(780, 840)]) : d,
      ]);
      expect(withBreak.isOpenAt(_mon(12, 59)), isTrue);
      expect(withBreak.isOpenAt(_mon(13)), isFalse);
      expect(withBreak.isOpenAt(_mon(14)), isTrue);
    });

    test('closed on holidays', () {
      final s = BranchSchedule.alwaysOpen().copyWith(holidays: [Holiday(date: DateTime(2026, 11, 23))]);
      expect(s.isOpenAt(_mon(12)), isFalse);
      expect(s.isOpenAt(DateTime(2026, 11, 24, 12)), isTrue);
    });

    test('always open covers the whole day', () {
      final s = BranchSchedule.alwaysOpen();
      expect(s.isOpenAt(_mon(0)), isTrue);
      expect(s.isOpenAt(_mon(23, 59)), isTrue);
    });
  });

  group('validation', () {
    test('valid default', () => expect(BranchSchedule.defaultHours().validate(), isEmpty));

    test('close before open', () {
      const d = DayHours(weekday: 1, open: TimeRange(600, 540));
      expect(d.validate(), [ScheduleProblem.openAfterClose]);
    });

    test('break outside hours and overlapping breaks', () {
      const outside = DayHours(weekday: 1, open: TimeRange(540, 1260), breaks: [TimeRange(500, 560)]);
      expect(outside.validate(), contains(ScheduleProblem.breakOutsideHours));
      const overlap = DayHours(
        weekday: 1,
        open: TimeRange(540, 1260),
        breaks: [TimeRange(700, 760), TimeRange(740, 800)],
      );
      expect(overlap.validate(), [ScheduleProblem.breaksOverlap]);
    });

    test('closed day is always valid', () {
      expect(const DayHours(weekday: 7).validate(), isEmpty);
    });
  });
}
