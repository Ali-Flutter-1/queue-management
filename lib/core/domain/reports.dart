/// Branch reports (FR-22, docs/FLOW.md §16). Pure computation over tickets so
/// the fake backend and the real server agree; the server may run the same
/// definitions as SQL over `tickets` / `ticket_events`.
library;

import 'appointments.dart';
import 'entities.dart';
import 'ticket_status.dart';

/// Longest range one report may cover.
const int maxReportDays = 92;

class DayStats {
  const DayStats({required this.date, required this.served, required this.noShows});

  final DateTime date;
  final int served;
  final int noShows;
}

class ServiceStats {
  const ServiceStats({
    required this.serviceId,
    required this.serviceName,
    required this.served,
    required this.noShows,
    this.avgWait,
    this.avgService,
  });

  final String serviceId;
  final String serviceName;
  final int served;
  final int noShows;
  final Duration? avgWait;
  final Duration? avgService;
}

class BranchReport {
  const BranchReport({
    required this.from,
    required this.to,
    required this.totalTickets,
    required this.served,
    required this.noShows,
    required this.cancelled,
    required this.walkIns,
    required this.remoteJoins,
    required this.appointments,
    required this.arrivalsByHour,
    required this.byDay,
    required this.byService,
    this.avgWait,
    this.avgService,
    this.beds,
  });

  /// Bed occupancy, only for businesses with the beds module.
  final BedOccupancy? beds;

  /// Inclusive branch-local dates.
  final DateTime from;
  final DateTime to;

  final int totalTickets;

  /// COMPLETED.
  final int served;
  final int noShows;
  final int cancelled;

  /// How tickets were created.
  final int walkIns;
  final int remoteJoins;
  final int appointments;

  /// Mean of (called_at − queue_entered_at) over tickets that were called.
  final Duration? avgWait;

  /// Mean of (completed_at − started_at) over COMPLETED tickets.
  final Duration? avgService;

  /// 24 buckets: tickets entering the line in each branch-local hour.
  final List<int> arrivalsByHour;

  /// One entry per day in [from]..[to], including empty days.
  final List<DayStats> byDay;

  /// Services with at least one ticket, most served first.
  final List<ServiceStats> byService;

  /// No-shows ÷ (served + no-shows): how often a called/expected customer
  /// didn't come. `null` when there's nothing to divide.
  double? get noShowRate => served + noShows == 0 ? null : noShows / (served + noShows);

  /// Hour with most arrivals, or `null` if none.
  int? get peakHour {
    var best = -1;
    for (var h = 0; h < 24; h++) {
      if (arrivalsByHour[h] > 0 && (best < 0 || arrivalsByHour[h] > arrivalsByHour[best])) best = h;
    }
    return best < 0 ? null : best;
  }

  bool get isEmpty => totalTickets == 0;

  BranchReport withBeds(BedOccupancy b) => BranchReport(
        from: from,
        to: to,
        totalTickets: totalTickets,
        served: served,
        noShows: noShows,
        cancelled: cancelled,
        walkIns: walkIns,
        remoteJoins: remoteJoins,
        appointments: appointments,
        arrivalsByHour: arrivalsByHour,
        byDay: byDay,
        byService: byService,
        avgWait: avgWait,
        avgService: avgService,
        beds: b,
      );
}

Duration? _mean(List<Duration> xs) => xs.isEmpty
    ? null
    : Duration(microseconds: xs.fold<int>(0, (a, d) => a + d.inMicroseconds) ~/ xs.length);

Duration? _waitOf(Ticket t) {
  final entered = t.queueEnteredAt;
  if (t.calledAt == null || entered == null) return null;
  final d = t.calledAt!.difference(entered);
  // An appointment called a little before its slot counts as zero wait.
  return d.isNegative ? Duration.zero : d;
}

Duration? _serviceOf(Ticket t) =>
    t.status == TicketStatus.completed && t.startedAt != null && t.completedAt != null
        ? t.completedAt!.difference(t.startedAt!)
        : null;

/// Builds the report for tickets whose `service_date` is in [from]..[to]
/// (inclusive). Tickets outside the range are ignored. [serviceNames] maps
/// service id → display name.
BranchReport buildReport(
  Iterable<Ticket> tickets, {
  required DateTime from,
  required DateTime to,
  required Map<String, String> serviceNames,
}) {
  final start = dateOnly(from);
  final end = dateOnly(to);
  final inRange = tickets
      .where((t) => !t.serviceDate.isBefore(start) && !t.serviceDate.isAfter(end))
      .toList();

  final arrivals = List<int>.filled(24, 0);
  final waits = <Duration>[];
  final services = <Duration>[];
  final days = <DateTime, (int, int)>{};
  final perService = <String, List<Ticket>>{};
  var served = 0, noShows = 0, cancelled = 0, walkIns = 0, remote = 0, appts = 0;

  for (final t in inRange) {
    perService.putIfAbsent(t.serviceId, () => []).add(t);
    if (t.kind == TicketKind.appointment) {
      appts++;
    } else if (t.isWalkIn) {
      walkIns++;
    } else {
      remote++;
    }
    final entered = t.queueEnteredAt;
    if (entered != null) arrivals[entered.hour]++;
    final w = _waitOf(t);
    if (w != null) waits.add(w);
    final s = _serviceOf(t);
    if (s != null) services.add(s);

    final (dServed, dNoShows) = days[t.serviceDate] ?? (0, 0);
    switch (t.status) {
      case TicketStatus.completed:
        served++;
        days[t.serviceDate] = (dServed + 1, dNoShows);
      case TicketStatus.noShow:
        noShows++;
        days[t.serviceDate] = (dServed, dNoShows + 1);
      case TicketStatus.cancelled:
        cancelled++;
      default:
        break;
    }
  }

  final byService = [
    for (final MapEntry(key: id, value: ts) in perService.entries)
      ServiceStats(
        serviceId: id,
        serviceName: serviceNames[id] ?? id,
        served: ts.where((t) => t.status == TicketStatus.completed).length,
        noShows: ts.where((t) => t.status == TicketStatus.noShow).length,
        avgWait: _mean([for (final t in ts) ?_waitOf(t)]),
        avgService: _mean([for (final t in ts) ?_serviceOf(t)]),
      ),
  ]..sort((a, b) => b.served.compareTo(a.served));

  final byDay = <DayStats>[];
  for (var d = start; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) {
    final (s, n) = days[d] ?? (0, 0);
    byDay.add(DayStats(date: d, served: s, noShows: n));
  }

  return BranchReport(
    from: start,
    to: end,
    totalTickets: inRange.length,
    served: served,
    noShows: noShows,
    cancelled: cancelled,
    walkIns: walkIns,
    remoteJoins: remote,
    appointments: appts,
    avgWait: _mean(waits),
    avgService: _mean(services),
    arrivalsByHour: arrivals,
    byDay: byDay,
    byService: byService,
  );
}

// ------------------------------------------------------- bed occupancy

class BedOccupancy {
  const BedOccupancy({
    required this.bedCount,
    required this.occupiedNow,
    required this.admissions,
    this.occupancyRate,
    this.avgStay,
  });

  final int bedCount;
  final int occupiedNow;

  /// Stays that started in the range.
  final int admissions;

  /// Occupied bed-time ÷ (beds × elapsed time in the range). `null` if no
  /// beds or no elapsed time.
  final double? occupancyRate;

  /// Mean length of stays that ended in the range.
  final Duration? avgStay;
}

/// Bed occupancy for [from]..[to] (inclusive dates), counting time only up to
/// [now]. [bedCount] is the current number of beds (ADR-030).
BedOccupancy computeBedOccupancy(
  Iterable<({DateTime start, DateTime? end})> stays, {
  required int bedCount,
  required DateTime from,
  required DateTime to,
  required DateTime now,
}) {
  final rangeStart = dateOnly(from);
  final dayAfter = dateOnly(to).add(const Duration(days: 1));
  final rangeEnd = now.isBefore(dayAfter) ? now : dayAfter;
  final elapsed = rangeEnd.difference(rangeStart);

  var occupied = Duration.zero;
  var admissions = 0;
  var openNow = 0;
  final ended = <Duration>[];
  for (final s in stays) {
    final end = s.end ?? now;
    if (s.end == null) openNow++;
    final a = s.start.isAfter(rangeStart) ? s.start : rangeStart;
    final b = end.isBefore(rangeEnd) ? end : rangeEnd;
    if (b.isAfter(a)) occupied += b.difference(a);
    if (!s.start.isBefore(rangeStart) && s.start.isBefore(rangeEnd)) admissions++;
    if (s.end != null && !s.end!.isBefore(rangeStart) && s.end!.isBefore(rangeEnd)) {
      ended.add(s.end!.difference(s.start));
    }
  }
  final capacity = elapsed.inSeconds * bedCount;
  return BedOccupancy(
    bedCount: bedCount,
    occupiedNow: openNow,
    admissions: admissions,
    occupancyRate: capacity <= 0 ? null : (occupied.inSeconds / capacity).clamp(0, 1).toDouble(),
    avgStay: ended.isEmpty
        ? null
        : Duration(seconds: ended.fold<int>(0, (t, d) => t + d.inSeconds) ~/ ended.length),
  );
}
