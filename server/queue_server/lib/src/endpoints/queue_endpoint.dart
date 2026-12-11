import 'package:serverpod/serverpod.dart';

import '../business/directory_service.dart';
import '../business/queue_service.dart';
import '../generated/protocol.dart';

/// Signed-in customer: tickets, appointments, saved places.
class QueueEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _q = QueueService();
  static const _d = DirectoryService();

  Future<Ticket> joinQueue(Session session, int branchId, int serviceId, int? preferredCounterId, String idempotencyKey) =>
      _q.joinQueue(session,
          branchId: branchId, serviceId: serviceId, preferredCounterId: preferredCounterId, key: idempotencyKey);

  Future<Ticket> cancel(Session session, int ticketId, String idempotencyKey) =>
      _q.cancel(session, ticketId: ticketId, key: idempotencyKey);

  Future<List<Ticket>> myActiveTickets(Session session) => _q.myActiveTickets(session);

  Future<List<VisitInfo>> myHistory(Session session, int limit) => _q.myHistory(session, limit);

  Future<TicketPosition> position(Session session, int ticketId) => _q.position(session, ticketId);

  Future<Ticket> checkIn(Session session, int ticketId, String code, String idempotencyKey) =>
      _q.checkIn(session, ticketId: ticketId, code: code, key: idempotencyKey);

  Future<Ticket> flagUrgent(Session session, int ticketId, String idempotencyKey) =>
      _q.flagUrgent(session, ticketId: ticketId, key: idempotencyKey);

  Future<Ticket> pushBack(Session session, int ticketId, String idempotencyKey) =>
      _q.pushBack(session, ticketId: ticketId, key: idempotencyKey);

  /// [kind]: WRONG_WAIT | MISSED_TURN | OTHER.
  Future<void> reportIssue(Session session, int ticketId, String kind, String? note, String idempotencyKey) =>
      _q.reportIssue(session, ticketId: ticketId, kind: kind, note: note, key: idempotencyKey);

  Future<List<SlotInfo>> slots(Session session, int branchId, int serviceId, DateTime date) =>
      _q.slots(session, branchId: branchId, serviceId: serviceId, date: date);

  Future<Ticket> bookAppointment(Session session, int branchId, int serviceId, DateTime slotStart, String idempotencyKey) =>
      _q.bookAppointment(session, branchId: branchId, serviceId: serviceId, slotStart: slotStart, key: idempotencyKey);

  Future<Ticket> reschedule(Session session, int ticketId, DateTime slotStart, String idempotencyKey) =>
      _q.reschedule(session, ticketId: ticketId, slotStart: slotStart, key: idempotencyKey);

  Future<List<BranchCard>> savedPlaces(Session session) => _d.savedPlaces(session);

  Future<void> setSaved(Session session, int branchId, bool saved) => _d.setSaved(session, branchId, saved);
}
