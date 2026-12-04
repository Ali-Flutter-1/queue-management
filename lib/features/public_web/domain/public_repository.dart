import '../../../core/domain/issue_report.dart';
import '../../../core/domain/entities.dart';
import '../../booking/domain/ticket_repository.dart';
import '../../discovery/domain/discovery_repository.dart';

/// A guest ticket plus the secret that opens its page (FR-25). The link
/// `/t/<ticketId>?k=<accessToken>` is the customer's only key: no account.
class GuestTicket {
  const GuestTicket({required this.ticket, required this.accessToken});

  final Ticket ticket;
  final String accessToken;
}

/// Signed-out, no-install customer flows (FR-25, FR-26, ADR-032). Works for
/// approved businesses whether or not they are listed in search (FR-35).
abstract interface class PublicRepository {
  /// Public page by link name. Throws NOT_FOUND for unknown, pending or
  /// suspended businesses.
  Future<BranchDetails> businessPage(String slug);

  /// Join a queue without an account. [phone] is optional; when given it is
  /// used for the one-active-ticket and no-show limits (and later WhatsApp/SMS).
  Future<GuestTicket> joinAsGuest({
    required String branchId,
    required String serviceId,
    required String name,
    String? phone,
    String? preferredCounterId,
    required String idempotencyKey,
  });

  /// Throws FORBIDDEN for a wrong [accessToken].
  Future<TicketPosition> guestPosition(String ticketId, String accessToken);

  Future<Ticket> guestCancel(String ticketId, String accessToken, {required String idempotencyKey});

  /// FR-36 for web-ticket guests; same rules as [TicketRepository.reportIssue].
  Future<void> guestReportIssue(String ticketId, String accessToken, IssueKind kind,
      {String? note, required String idempotencyKey});

  Future<Ticket> guestCheckIn(String ticketId, String accessToken, String code, {required String idempotencyKey});

  /// [TicketRepository.pushBack] for web-ticket guests.
  Future<Ticket> guestPushBack(String ticketId, String accessToken, {required String idempotencyKey});
}
