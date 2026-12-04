import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/schedule.dart';

void main() {
  // Mon–Sat 09:00–21:00, Friday Jummah break 13:00–14:30, Sunday closed.
  final s = BranchSchedule(
    week: [
      for (var d = DateTime.monday; d <= DateTime.sunday; d++)
        DayHours(
          weekday: d,
          open: d == DateTime.sunday ? null : const TimeRange(540, 1260),
          breaks: d == DateTime.friday ? const [TimeRange(780, 870)] : const [],
        ),
    ],
    holidays: [Holiday(date: DateTime(2026, 12, 25))],
  );

  test('open until closing time', () {
    final o = openStateAt(s, DateTime(2026, 12, 1, 10)); // Tuesday
    expect(o.status, OpenStatus.open);
    expect(o.changesAt, DateTime(2026, 12, 1, 21));
    expect(o.breakNext, isFalse);
  });

  test('open until the break starts; on break until it ends', () {
    final friday = DateTime(2026, 12, 4);
    final before = openStateAt(s, friday.add(const Duration(hours: 12)));
    expect(before.changesAt, DateTime(2026, 12, 4, 13));
    expect(before.breakNext, isTrue);
    final b = openStateAt(s, friday.add(const Duration(hours: 13, minutes: 10)));
    expect(b.status, OpenStatus.onBreak);
    expect(b.changesAt, DateTime(2026, 12, 4, 14, 30));
  });

  test('closed: before opening, after closing, Sunday, holiday', () {
    expect(openStateAt(s, DateTime(2026, 12, 1, 7)).changesAt, DateTime(2026, 12, 1, 9));
    final night = openStateAt(s, DateTime(2026, 12, 1, 22));
    expect(night.status, OpenStatus.closed);
    expect(night.changesAt, DateTime(2026, 12, 2, 9));
    expect(openStateAt(s, DateTime(2026, 12, 5, 22)).changesAt, DateTime(2026, 12, 7, 9), reason: 'skips Sunday');
    expect(openStateAt(s, DateTime(2026, 12, 24, 22)).changesAt, DateTime(2026, 12, 26, 9), reason: 'skips the holiday');
  });

  test('always open: no change; never open: no change', () {
    expect(openStateAt(BranchSchedule.alwaysOpen(), DateTime(2026, 12, 1, 3)).changesAt, isNull);
    final never = BranchSchedule(week: [for (var d = 1; d <= 7; d++) DayHours(weekday: d)]);
    final c = openStateAt(never, DateTime(2026, 12, 1, 3));
    expect((c.status, c.changesAt), (OpenStatus.closed, null));
  });
}
