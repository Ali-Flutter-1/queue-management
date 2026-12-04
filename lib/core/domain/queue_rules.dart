/// Queue ordering and wait estimate (docs/FLOW.md §3–4).
///
/// The server owns the real ordering (ADR-007). This Dart version exists so the
/// fake backend behaves like the real one and so the rules are unit-tested in
/// one place. Any server implementation must match these tests.
library;

import 'entities.dart';
import 'ticket_status.dart';

/// Whether [t] can be called right now by a counter serving [serviceIds].
/// With [counterId], tickets that asked for another counter are excluded
/// (FR-29).
bool isCallCandidate(
  Ticket t, {
  required Set<String> serviceIds,
  required bool requireCheckIn,
  String? counterId,
}) =>
    t.status == TicketStatus.waiting &&
    serviceIds.contains(t.serviceId) &&
    (!requireCheckIn || t.checkedInAt != null) &&
    (counterId == null || t.preferredCounterId == null || t.preferredCounterId == counterId);

/// How long "Need 5 more minutes" holds a ticket back (once per ticket).
const pushbackDuration = Duration(minutes: 5);

/// The customer asked for more time and it has not run out: counters skip
/// this ticket. It keeps its place and is callable again at [Ticket.heldUntil].
bool isHeld(Ticket t, DateTime now) => t.heldUntil != null && t.heldUntil!.isAfter(now);

/// Whether [t] may use "Need 5 more minutes" now: waiting, not used before.
bool canPushBack(Ticket t) => t.status == TicketStatus.waiting && t.heldUntil == null;

/// Sort key for "call next". Negative means [a] is called before [b].
int compareForCall(Ticket a, Ticket b, DateTime now) {
  // 0. A held ticket waits behind everyone who can be called now.
  final aHeld = isHeld(a, now), bHeld = isHeld(b, now);
  if (aHeld != bHeld) return aHeld ? 1 : -1;

  // 1. Triage priority (1 = most urgent).
  final byPriority = a.priority.compareTo(b.priority);
  if (byPriority != 0) return byPriority;

  // 2. Appointments whose slot has arrived go first, earliest slot first.
  final aDue = a.slotTime != null && !a.slotTime!.isAfter(now);
  final bDue = b.slotTime != null && !b.slotTime!.isAfter(now);
  if (aDue != bDue) return aDue ? -1 : 1;
  if (aDue && bDue) {
    final bySlot = a.slotTime!.compareTo(b.slotTime!);
    if (bySlot != 0) return bySlot;
  }

  // 3. Time entered the waiting line.
  final aEntered = a.queueEnteredAt ?? a.serviceDate;
  final bEntered = b.queueEnteredAt ?? b.serviceDate;
  final byEntered = aEntered.compareTo(bEntered);
  if (byEntered != 0) return byEntered;

  // 4. Tie-break.
  return a.tokenNo.compareTo(b.tokenNo);
}

/// Returns [tickets] in call order (does not filter).
List<Ticket> sortForCall(Iterable<Ticket> tickets, DateTime now) =>
    tickets.toList()..sort((a, b) => compareForCall(a, b, now));

/// Estimated wait shown as a range, e.g. "15–25 min".
class WaitEstimate {
  const WaitEstimate(this.minMinutes, this.maxMinutes);

  final int minMinutes;
  final int maxMinutes;

  bool get isNow => maxMinutes == 0;

  @override
  bool operator ==(Object other) =>
      other is WaitEstimate && other.minMinutes == minMinutes && other.maxMinutes == maxMinutes;

  @override
  int get hashCode => Object.hash(minMinutes, maxMinutes);

  @override
  String toString() => 'WaitEstimate($minMinutes–$maxMinutes)';

  /// Never sooner than [minutes] (a held ticket waits out its hold).
  WaitEstimate atLeast(int minutes) => WaitEstimate(
        minMinutes < minutes ? minutes : minMinutes,
        maxMinutes < minutes ? minutes : maxMinutes,
      );
}

/// Whole minutes left on [t]'s hold, rounded up; 0 when not held.
int holdMinutesLeft(Ticket t, DateTime now) =>
    isHeld(t, now) ? (t.heldUntil!.difference(now).inSeconds / 60).ceil() : 0;

/// Minimum completed samples before the rolling average replaces the
/// configured service average.
const int minRollingSamples = 5;

/// Rolling window size for the average service time.
const int rollingWindow = 20;

/// Picks the average service time: rolling average of the last [rollingWindow]
/// durations if there are at least [minRollingSamples], else [configured].
double averageServiceMinutes(List<double> recentDurations, int configured) {
  if (recentDurations.length < minRollingSamples) return configured.toDouble();
  final window = recentDurations.length > rollingWindow
      ? recentDurations.sublist(recentDurations.length - rollingWindow)
      : recentDurations;
  return window.reduce((a, b) => a + b) / window.length;
}

/// people_ahead × avg ÷ open_counters, shown as ±20% rounded to whole minutes.
WaitEstimate estimateWait({
  required int peopleAhead,
  required double avgMinutes,
  required int openCounters,
}) {
  if (peopleAhead <= 0) return const WaitEstimate(0, 0);
  final base = peopleAhead * avgMinutes / (openCounters < 1 ? 1 : openCounters);
  return WaitEstimate((base * 0.8).floor(), (base * 1.2).ceil());
}

// ------------------------------------------------------------ FR-16 no-show

/// A customer with this many NO_SHOWs at one business within [noShowWindow]
/// cannot join that business remotely (FLOW.md §7). Staff can still add them.
const int noShowLimit = 3;
const Duration noShowWindow = Duration(days: 30);

/// When a CALLED ticket turns into NO_SHOW, or `null` if not called.
DateTime? noShowDeadline(Ticket t, int noShowMinutes) =>
    t.status == TicketStatus.called && t.calledAt != null
        ? t.calledAt!.add(Duration(minutes: noShowMinutes))
        : null;

bool isOverdueNoShow(Ticket t, int noShowMinutes, DateTime now) {
  final deadline = noShowDeadline(t, noShowMinutes);
  return deadline != null && !now.isBefore(deadline);
}

/// Counts recent no-shows of [customerId] at [businessId].
int recentNoShows(Iterable<Ticket> tickets, String customerId, String businessId, DateTime now) =>
    tickets
        .where((t) =>
            t.customerId == customerId &&
            t.businessId == businessId &&
            t.status == TicketStatus.noShow &&
            (t.calledAt ?? t.serviceDate).isAfter(now.subtract(noShowWindow)))
        .length;

// ----------------------------------------------------------- FR-15 check-in

/// Contents of the branch check-in QR: `queue:checkin:<branchId>:<code>`.
/// The code rotates daily (ADR-024).
class CheckInPayload {
  const CheckInPayload(this.branchId, this.code);

  final String branchId;
  final String code;

  static const _prefix = 'queue:checkin:';

  String encode() => '$_prefix$branchId:$code';

  /// Accepts a full QR payload or a bare code typed by the customer (then
  /// [fallbackBranchId] is used). Returns `null` if unreadable.
  static CheckInPayload? parse(String raw, {String? fallbackBranchId}) {
    final v = raw.trim();
    if (v.startsWith(_prefix)) {
      final rest = v.substring(_prefix.length);
      final i = rest.lastIndexOf(':');
      if (i <= 0 || i == rest.length - 1) return null;
      return CheckInPayload(rest.substring(0, i), rest.substring(i + 1).toUpperCase());
    }
    if (fallbackBranchId != null && RegExp(r'^[A-Za-z0-9]{4,8}$').hasMatch(v)) {
      return CheckInPayload(fallbackBranchId, v.toUpperCase());
    }
    return null;
  }
}
