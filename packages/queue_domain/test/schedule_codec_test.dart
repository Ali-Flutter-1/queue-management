import 'package:queue_domain/schedule.dart';
import 'package:test/test.dart';

void main() {
  test('schedule survives a JSON round trip', () {
    final s = BranchSchedule.defaultHours().copyWith(
      week: [
        for (final d in BranchSchedule.defaultHours().week)
          d.weekday == DateTime.friday ? d.copyWith(breaks: [const TimeRange(780, 840)]) : d,
      ],
      holidays: [Holiday(date: DateTime(2026, 12, 25), reason: 'Quaid Day')],
    );
    final back = decodeSchedule(encodeSchedule(s));
    expect(back.day(DateTime.sunday).isClosed, isTrue);
    expect(back.day(DateTime.monday).open, const TimeRange(540, 1260));
    expect(back.day(DateTime.friday).breaks, [const TimeRange(780, 840)]);
    expect(back.isHoliday(DateTime(2026, 12, 25)), isTrue);
    expect(back.holidays.single.reason, 'Quaid Day');
    expect(encodeSchedule(back), encodeSchedule(s));
  });
}
