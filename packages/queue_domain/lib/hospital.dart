/// Hospital module entities (FR-18–20, docs/FLOW.md §6 and §17).
library;

import 'bed_status.dart';

/// Triage levels, 1 = most urgent (ADR-010). Labels follow a 5-level ED scale.
enum TriageLevel {
  resuscitation(1),
  emergent(2),
  urgent(3),
  lessUrgent(4),
  nonUrgent(5);

  const TriageLevel(this.level);

  final int level;

  static TriageLevel of(int level) => values.firstWhere((t) => t.level == level);
}

enum WardType { general, icu, emergency, maternity, pediatric, other }

class Ward {
  const Ward({
    required this.id,
    required this.businessId,
    required this.branchId,
    required this.name,
    required this.type,
  });

  final String id;
  final String businessId;
  final String branchId;
  final String name;
  final WardType type;
}

class Bed {
  const Bed({
    required this.id,
    required this.businessId,
    required this.wardId,
    required this.label,
    required this.status,
  });

  final String id;
  final String businessId;
  final String wardId;
  final String label;
  final BedStatus status;

  Bed copyWith({BedStatus? status}) =>
      Bed(id: id, businessId: businessId, wardId: wardId, label: label, status: status ?? this.status);
}

/// One stay of one patient (ticket) in one bed. `endedAt == null` = current.
class BedAllocation {
  const BedAllocation({
    required this.id,
    required this.bedId,
    required this.ticketId,
    required this.startedAt,
    required this.assignedBy,
    this.endedAt,
  });

  final String id;
  final String bedId;
  final String ticketId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final String assignedBy;

  bool get isOpen => endedAt == null;

  BedAllocation end(DateTime at) =>
      BedAllocation(id: id, bedId: bedId, ticketId: ticketId, startedAt: startedAt, assignedBy: assignedBy, endedAt: at);
}

// --------------------------------------------------------- FR-21 waitlist

enum WaitlistStatus { waiting, offered, done, cancelled }

/// A patient waiting for a bed in one ward (`bed_waitlist`). Order is the
/// ticket's live triage priority, then [addedAt] (ADR-030).
class BedWaitlistEntry {
  const BedWaitlistEntry({
    required this.id,
    required this.wardId,
    required this.ticketId,
    required this.addedAt,
    this.status = WaitlistStatus.waiting,
    this.offeredBedId,
  });

  final String id;
  final String wardId;
  final String ticketId;
  final DateTime addedAt;
  final WaitlistStatus status;

  /// Bed reserved for this patient while OFFERED.
  final String? offeredBedId;

  bool get isActive => status == WaitlistStatus.waiting || status == WaitlistStatus.offered;

  BedWaitlistEntry copyWith({WaitlistStatus? status, String? Function()? offeredBedId}) => BedWaitlistEntry(
        id: id,
        wardId: wardId,
        ticketId: ticketId,
        addedAt: addedAt,
        status: status ?? this.status,
        offeredBedId: offeredBedId != null ? offeredBedId() : this.offeredBedId,
      );
}

/// Waitlist order: most urgent first, then earliest added.
int compareWaitlist(
  BedWaitlistEntry a,
  BedWaitlistEntry b, {
  required int Function(String ticketId) priorityOf,
}) {
  final byPriority = priorityOf(a.ticketId).compareTo(priorityOf(b.ticketId));
  return byPriority != 0 ? byPriority : a.addedAt.compareTo(b.addedAt);
}
