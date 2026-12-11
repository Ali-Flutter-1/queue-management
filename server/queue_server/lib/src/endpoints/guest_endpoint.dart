import 'package:serverpod/serverpod.dart';

import '../business/queue_service.dart';
import '../business/report_service.dart';
import '../generated/protocol.dart';

/// No-install web ticket (FR-25) and the waiting-room display (FR-17).
/// Signed out: a guest ticket is opened by its link secret, the display by
/// the branch display token.
class GuestEndpoint extends Endpoint {
  static const _q = QueueService();

  Future<GuestJoin> join(Session session, int branchId, int serviceId, String name, String? phone,
          int? preferredCounterId, String idempotencyKey) =>
      _q.joinAsGuest(session,
          branchId: branchId,
          serviceId: serviceId,
          name: name,
          phone: phone,
          preferredCounterId: preferredCounterId,
          key: idempotencyKey);

  Future<TicketPosition> position(Session session, int ticketId, String accessToken) =>
      _q.guestPosition(session, ticketId, accessToken);

  Future<Ticket> cancel(Session session, int ticketId, String accessToken, String idempotencyKey) =>
      _q.guestCancel(session, ticketId, accessToken, idempotencyKey);

  Future<Ticket> checkIn(Session session, int ticketId, String accessToken, String code, String idempotencyKey) =>
      _q.guestCheckIn(session, ticketId, accessToken, code, idempotencyKey);

  Future<Ticket> pushBack(Session session, int ticketId, String accessToken, String idempotencyKey) =>
      _q.guestPushBack(session, ticketId, accessToken, idempotencyKey);

  Future<void> reportIssue(
          Session session, int ticketId, String accessToken, String kind, String? note, String idempotencyKey) =>
      _q.guestReportIssue(session, ticketId, accessToken, kind, note, idempotencyKey);

  Future<DisplayInfo> displayBoard(Session session, int branchId, String displayToken) =>
      const ReportService().displayBoard(session, branchId, displayToken);
}
