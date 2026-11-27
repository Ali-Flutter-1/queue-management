import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/reports.dart';
import 'package:queue/core/domain/ticket_status.dart';

var _id = 0;
Ticket _t({
  required DateTime entered,
  TicketStatus status = TicketStatus.completed,
  int waitMin = 10,
  int serviceMin = 20,
  String service = 'cut',
  bool walkIn = true,
  TicketKind kind = TicketKind.queue,
}) {
  final called = status == TicketStatus.cancelled ? null : entered.add(Duration(minutes: waitMin));
  final started = status == TicketStatus.completed ? called : null;
  return Ticket(
    id: 't${_id++}',
    businessId: 'b',
    branchId: 'br',
    serviceId: service,
    kind: kind,
    serviceDate: DateTime(entered.year, entered.month, entered.day),
    tokenNo: _id,
    status: status,
    walkInName: walkIn ? 'w' : null,
    customerId: walkIn ? null : 'c$_id',
    queueEnteredAt: entered,
    calledAt: called,
    startedAt: started,
    completedAt: started?.add(Duration(minutes: serviceMin)),
  );
}

void main() {
  final mon = DateTime(2026, 11, 23);
  final tue = DateTime(2026, 11, 24);
  final wed = DateTime(2026, 11, 25);

  BranchReport report(List<Ticket> ts, {DateTime? from, DateTime? to}) => buildReport(ts,
      from: from ?? mon, to: to ?? wed, serviceNames: const {'cut': 'Haircut', 'beard': 'Beard'});

  test('counts, averages and rates', () {
    final r = report([
      _t(entered: mon.add(const Duration(hours: 10)), waitMin: 10, serviceMin: 20),
      _t(entered: mon.add(const Duration(hours: 11)), waitMin: 20, serviceMin: 30, walkIn: false),
      _t(entered: tue.add(const Duration(hours: 11)), status: TicketStatus.noShow, waitMin: 30),
      _t(entered: tue.add(const Duration(hours: 12)), status: TicketStatus.cancelled),
      _t(entered: wed.add(const Duration(hours: 11)), kind: TicketKind.appointment, walkIn: false),
    ]);
    expect(r.totalTickets, 5);
    expect(r.served, 3);
    expect(r.noShows, 1);
    expect(r.cancelled, 1);
    expect((r.walkIns, r.remoteJoins, r.appointments), (3, 1, 1));
    expect(r.noShowRate, 0.25);
    // Waits of called tickets: 10, 20, 30, 10 → 17.5 min.
    expect(r.avgWait, const Duration(minutes: 17, seconds: 30));
    // Service of completed: 20, 30, 20 → 23m20s.
    expect(r.avgService, const Duration(minutes: 23, seconds: 20));
  });

  test('arrivals by hour and peak', () {
    final r = report([
      _t(entered: mon.add(const Duration(hours: 11, minutes: 5))),
      _t(entered: mon.add(const Duration(hours: 11, minutes: 50))),
      _t(entered: tue.add(const Duration(hours: 17))),
    ]);
    expect(r.arrivalsByHour[11], 2);
    expect(r.arrivalsByHour[17], 1);
    expect(r.peakHour, 11);
  });

  test('every day in range is present, empty days included', () {
    final r = report([_t(entered: mon.add(const Duration(hours: 9)))]);
    expect(r.byDay.map((d) => d.date), [mon, tue, wed]);
    expect(r.byDay.map((d) => d.served), [1, 0, 0]);
  });

  test('tickets outside the range are ignored', () {
    final r = report([_t(entered: mon.add(const Duration(hours: 9))), _t(entered: wed.add(const Duration(hours: 9)))],
        from: tue, to: tue);
    expect(r.isEmpty, isTrue);
    expect(r.noShowRate, isNull);
    expect(r.avgWait, isNull);
    expect(r.peakHour, isNull);
  });

  test('per service, most served first, with names', () {
    final r = report([
      _t(entered: mon.add(const Duration(hours: 9)), service: 'beard'),
      _t(entered: mon.add(const Duration(hours: 10))),
      _t(entered: mon.add(const Duration(hours: 11))),
    ]);
    expect(r.byService.map((s) => (s.serviceName, s.served)), [('Haircut', 2), ('Beard', 1)]);
  });

  test('an appointment called before its slot counts as zero wait', () {
    final slot = mon.add(const Duration(hours: 10));
    final t = _t(entered: slot, waitMin: -5, kind: TicketKind.appointment, walkIn: false);
    expect(report([t]).avgWait, Duration.zero);
  });

  group('bed occupancy', () {
    final day = DateTime(2026, 11, 25);
    test('occupied time ÷ capacity, counted up to now', () {
      final o = computeBedOccupancy(
        [
          (start: day.add(const Duration(hours: 2)), end: day.add(const Duration(hours: 8))), // 6 h
          (start: day.subtract(const Duration(hours: 4)), end: null), // whole elapsed 12 h, still in
        ],
        bedCount: 2,
        from: day,
        to: day,
        now: day.add(const Duration(hours: 12)),
      );
      expect(o.occupancyRate, closeTo(18 / 24, 1e-9));
      expect(o.occupiedNow, 1);
      expect(o.admissions, 1, reason: 'the overnight stay started before the range');
      expect(o.avgStay, const Duration(hours: 6));
    });

    test('no beds → no rate', () {
      final o = computeBedOccupancy(const [], bedCount: 0, from: day, to: day, now: day.add(const Duration(hours: 5)));
      expect(o.occupancyRate, isNull);
      expect(o.avgStay, isNull);
    });
  });
}

