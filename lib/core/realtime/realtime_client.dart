/// Realtime events (docs/FLOW.md §9). Events mean "something changed, refetch";
/// they carry no personal data (ADR-007, ADR-013).
sealed class BranchEvent {
  const BranchEvent(this.branchId, this.version);

  final String branchId;

  /// Increases with every change in the branch. Clients ignore stale versions.
  final int version;
}

class QueueUpdated extends BranchEvent {
  const QueueUpdated(super.branchId, super.version, {required this.serviceId});

  final String serviceId;
}

class TicketCalled extends BranchEvent {
  const TicketCalled(
    super.branchId,
    super.version, {
    required this.ticketId,
    required this.tokenLabel,
    required this.counterName,
  });

  final String ticketId;
  final String tokenLabel;
  final String counterName;
}

class BedUpdated extends BranchEvent {
  const BedUpdated(super.branchId, super.version, {required this.bedId});

  final String bedId;
}

abstract interface class RealtimeClient {
  Stream<BranchEvent> watchBranch(String branchId);
}
