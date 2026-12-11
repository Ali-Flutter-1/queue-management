/// Wait-time prediction (FR-30, docs/FLOW.md §4, ADR-034).
///
/// Simulates the line: every open counter becomes free at some time; tickets
/// ahead are given, in call order, to the earliest-free counter that can serve
/// them (service offered + preferred counter). The target ticket's start time
/// is its wait. Deterministic and explainable; history only tunes durations.
library;

import 'queue_rules.dart';

class EtaCounter {
  const EtaCounter({
    required this.id,
    required this.serviceIds,
    this.busyFor = Duration.zero,
    this.speed = 1.0,
  });

  final String id;
  final Set<String> serviceIds;

  /// Time until the counter finishes its current customer.
  final Duration busyFor;

  /// Actual ÷ expected duration from recent history (1.0 = average; 0.8 =
  /// faster). Clamped by [counterSpeed].
  final double speed;
}

class EtaTicket {
  const EtaTicket({required this.serviceId, this.preferredCounterId});

  final String serviceId;
  final String? preferredCounterId;
}

bool _canServe(EtaCounter c, EtaTicket t) =>
    c.serviceIds.contains(t.serviceId) && (t.preferredCounterId == null || t.preferredCounterId == c.id);

/// Time until [target] would start, or `null` when no open counter can serve
/// it. [lineAhead] must be the callable tickets before it, in call order.
Duration? simulateWait({
  required List<EtaCounter> counters,
  required List<EtaTicket> lineAhead,
  required EtaTicket target,
  required Duration Function(String serviceId) durationOf,
}) {
  if (!counters.any((c) => _canServe(c, target))) return null;
  final freeAt = {for (final c in counters) c.id: c.busyFor};

  EtaCounter? earliest(EtaTicket t) {
    EtaCounter? best;
    for (final c in counters) {
      if (!_canServe(c, t)) continue;
      if (best == null || freeAt[c.id]! < freeAt[best.id]!) best = c;
    }
    return best;
  }

  for (final t in lineAhead) {
    final c = earliest(t);
    if (c == null) continue; // nobody open can serve it: it doesn't block us
    freeAt[c.id] = freeAt[c.id]! + durationOf(t.serviceId) * c.speed;
  }
  return freeAt[earliest(target)!.id];
}

/// Range shown to customers: ±20 %, whole minutes; "now" when under a minute.
WaitEstimate estimateFrom(Duration wait) {
  final minutes = wait.inSeconds / 60;
  if (minutes < 1) return const WaitEstimate(0, 0);
  return WaitEstimate((minutes * 0.8).floor(), (minutes * 1.2).ceil());
}

/// Counter speed from recent `actual / expected` ratios: mean of the last 20,
/// needs 5 samples, clamped to 0.5–2.0 so one odd day can't dominate.
double counterSpeed(List<double> ratios) {
  if (ratios.length < minRollingSamples) return 1.0;
  final window = ratios.length > rollingWindow ? ratios.sublist(ratios.length - rollingWindow) : ratios;
  final mean = window.reduce((a, b) => a + b) / window.length;
  return mean.clamp(0.5, 2.0).toDouble();
}
