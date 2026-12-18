import 'package:serverpod/serverpod.dart';

import '../business/directory_service.dart';
import '../business/queue_service.dart';
import '../generated/protocol.dart';

/// Staff console. Every call checks the caller is staff of the ticket's /
/// counter's business (and branch, for branch-limited staff).
class StaffQueueEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _q = QueueService();
  static const _d = DirectoryService();

  Future<List<StaffBranchInfo>> myBranches(Session session) => _d.myBranches(session);

  Future<List<Service>> services(Session session, int branchId) => _d.services(session, branchId);

  Future<List<Counter>> counters(Session session, int branchId) => _d.counters(session, branchId);

  Future<CounterDay> counterToday(Session session, int counterId) => _q.counterToday(session, counterId);

  Future<List<BoardRow>> board(Session session, int branchId) => _q.board(session, branchId);

  /// [status]: open | paused | closed.
  Future<Counter> setCounterStatus(Session session, int counterId, String status, String idempotencyKey) =>
      _q.setCounterStatus(session, counterId, status, key: idempotencyKey);

  Future<Ticket> callNext(Session session, int counterId, String idempotencyKey) =>
      _q.callNext(session, counterId: counterId, key: idempotencyKey);

  Future<Ticket> callTicket(Session session, int counterId, int ticketId, String idempotencyKey) =>
      _q.callTicket(session, counterId: counterId, ticketId: ticketId, key: idempotencyKey);

  /// [action]: recall, start, skip, no_show, complete or cancel.
  Future<Ticket> act(Session session, int ticketId, String action, String idempotencyKey) =>
      _q.staffAct(session, ticketId: ticketId, action: action, key: idempotencyKey);

  Future<Ticket> transfer(Session session, int ticketId, int toServiceId, String idempotencyKey) =>
      _q.transfer(session, ticketId: ticketId, toServiceId: toServiceId, key: idempotencyKey);

  Future<Ticket> addWalkIn(Session session, int branchId, int serviceId, String name, String? phone,
          int? preferredCounterId, String idempotencyKey) =>
      _q.addWalkIn(session,
          branchId: branchId,
          serviceId: serviceId,
          name: name,
          phone: phone,
          preferredCounterId: preferredCounterId,
          key: idempotencyKey);

  /// Hospital triage 1 (most urgent) to 5 (ADR-010).
  Future<Ticket> setPriority(Session session, int ticketId, int level, String idempotencyKey) =>
      _q.setPriority(session, ticketId: ticketId, level: level, key: idempotencyKey);
}
