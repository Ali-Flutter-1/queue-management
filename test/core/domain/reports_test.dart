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

  group('FR-34 revenue, walk-aways, staff', () {
    final day = DateTime(2026, 11, 23);
    Ticket at(int h, {required TicketStatus status, String? counter, int serviceMin = 20, bool called = true}) {
      final entered = day.add(Duration(hours: h));
      final c = called ? entered.add(const Duration(minutes: 10)) : null;
      final started = status == TicketStatus.completed ? c : null;
      return Ticket(
        id: 'x${_id++}',
        businessId: 'b',
        branchId: 'br',
        serviceId: 'cut',
        kind: TicketKind.queue,
        serviceDate: day,
        tokenNo: _id,
        status: status,
        walkInName: 'w',
        counterId: counter,
        queueEnteredAt: entered,
        calledAt: c,
        startedAt: started,
        completedAt: started?.add(Duration(minutes: serviceMin)),
        cancelledAt: status == TicketStatus.cancelled ? entered.add(const Duration(minutes: 25)) : null,
      );
    }

    test('revenue, left without service and per-counter speed', () {
      final r = buildReport(
        [
          at(9, status: TicketStatus.completed, counter: 'c1', serviceMin: 15), // 25 % faster
          at(10, status: TicketStatus.completed, counter: 'c1', serviceMin: 25), // 25 % slower
          at(11, status: TicketStatus.completed, counter: 'c2', serviceMin: 30),
          at(12, status: TicketStatus.cancelled, called: false), // left after 25 min
          at(13, status: TicketStatus.noShow, counter: 'c2'),
        ],
        from: day,
        to: day,
        serviceNames: const {'cut': 'Haircut'},
        servicePrices: const {'cut': 800},
        serviceMinutes: const {'cut': 20},
        counterNames: const {'c1': 'Chair 1', 'c2': 'Chair 2'},
      );
      expect(r.revenue, 2400);
      expect(r.byService.single.revenue, 2400);
      expect(r.leftWithoutService, 2);
      expect(r.walkAwayRate, 0.4);
      expect(r.avgWaitBeforeLeaving, const Duration(minutes: 25));
      final c1 = r.byCounter.firstWhere((c) => c.counterName == 'Chair 1');
      expect((c1.served, c1.revenue), (2, 1600));
      expect(c1.speed, closeTo(1.0, 1e-9));
      final c2 = r.byCounter.firstWhere((c) => c.counterName == 'Chair 2');
      expect((c2.served, c2.noShows), (1, 1));
      expect(c2.speed, closeTo(1.5, 1e-9));
    });

    test('a cancelled appointment that never joined the line is not a walk-away', () {
      final booked = Ticket(
        id: 'ap',
        businessId: 'b',
        branchId: 'br',
        serviceId: 'cut',
        kind: TicketKind.appointment,
        serviceDate: day,
        tokenNo: 1,
        status: TicketStatus.cancelled,
        customerId: 'c',
      );
      final r = buildReport([booked], from: day, to: day, serviceNames: const {});
      expect(r.leftWithoutService, 0);
      expect(r.walkAwayRate, isNull);
    });
  });
}

