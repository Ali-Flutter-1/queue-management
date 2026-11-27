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
