import '../../../core/domain/entities.dart';
import '../../../core/domain/roles.dart';
import '../../../core/domain/ticket_status.dart';

/// One row of the staff queue board. Names are visible to staff only (ADR-013).
class BoardEntry {
  const BoardEntry({
    required this.ticket,
    required this.displayName,
    required this.serviceName,
    this.counterName,
  });

  final Ticket ticket;

  /// Customer name, walk-in name, or masked phone.
  final String displayName;
  final String serviceName;
  final String? counterName;
}

/// A branch the staff member works at, with its business (for status / role).
class StaffBranch {
  const StaffBranch({
    required this.branch,
    required this.business,
    required this.role,
    this.canManageBeds = false,
  });

  final Branch branch;
  final Business business;
  final StaffRole role;
  final bool canManageBeds;

  bool get isAdmin => role == StaffRole.businessAdmin;

  /// Admins always can; staff need `can_manage_beds`.
  bool get mayManageBeds => business.has(BusinessModule.beds) && (isAdmin || canManageBeds);
}

/// Staff-side queue operations. The server validates role, tenant and state
/// transitions; the client never decides order (ADR-007).
abstract interface class StaffQueueRepository {
  /// Branches the signed-in user works at.
  Future<List<StaffBranch>> myBranches();

  Future<List<Service>> services(String branchId);

  Future<List<Counter>> counters(String branchId);

  /// Active tickets of the branch for today, in call order.
  Future<List<BoardEntry>> board(String branchId);

  Future<Counter> setCounterStatus(String counterId, CounterStatus status,
      {required String idempotencyKey});

  /// Returns the called ticket. Throws AppFailure(QUEUE_EMPTY / COUNTER_BUSY).
  Future<Ticket> callNext(String counterId, {required String idempotencyKey});

  /// recall, start, skip, noShow, complete, cancel.
  Future<Ticket> act(String ticketId, TicketAction action, {required String idempotencyKey});

  Future<Ticket> transfer(String ticketId,
      {required String toServiceId, required String idempotencyKey});

  Future<Ticket> addWalkIn({
    required String branchId,
    required String serviceId,
    required String name,
    String? phone,
    required String idempotencyKey,
  });

  /// Hospital only (ADR-010).
  Future<Ticket> setPriority(String ticketId, int level, {required String idempotencyKey});
}
