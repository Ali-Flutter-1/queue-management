import '../../../core/domain/appointments.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/queue_rules.dart';

/// A customer's view of their place in line. No other customers' data.
class TicketPosition {
  const TicketPosition({
    required this.ticket,
    required this.peopleAhead,
    required this.estimate,
    required this.fetchedAt,
    this.counterName,
    this.requiresCheckIn = false,
    this.noShowDeadline,
    this.triageEnabled = false,
  });

  final Ticket ticket;
  final int peopleAhead;
  final WaitEstimate estimate;

  /// Shown as "updated X ago" when offline (NFR-7).
  final DateTime fetchedAt;

  /// Set once the ticket is called.
  final String? counterName;

  /// FR-15: branch needs check-in and this ticket hasn't checked in yet.
  final bool requiresCheckIn;

  /// FR-16: when a called ticket becomes a no-show.
  final DateTime? noShowDeadline;

  /// FR-18: the business uses triage (shows the urgent flag button).
  final bool triageEnabled;
}

/// Customer-side ticket operations. Every mutation takes a caller-generated
/// [idempotencyKey] that stays the same across retries of one intent (ADR-009).
abstract interface class TicketRepository {
  Future<Ticket> joinQueue({
    required String branchId,
    required String serviceId,
    required String idempotencyKey,
  });

  Future<Ticket> cancel(String ticketId, {required String idempotencyKey});

  /// FR-14. Free/full slots for one service on one branch-local [date].
  Future<List<SlotAvailability>> slots({
    required String branchId,
    required String serviceId,
    required DateTime date,
  });

  /// Creates a BOOKED appointment. Throws SLOT_UNAVAILABLE when full or no
  /// longer bookable, plus the same limits as joining (FR-12, no-shows).
  Future<Ticket> bookAppointment({
    required String branchId,
    required String serviceId,
    required DateTime slotStart,
    required String idempotencyKey,
  });

  /// Moves a BOOKED appointment to another slot of the same service.
  Future<Ticket> reschedule(String ticketId, DateTime slotStart, {required String idempotencyKey});

  Future<List<Ticket>> myActiveTickets();

  /// FR-15. [code] is today's branch code (from QR or typed). Throws
  /// AppFailure(INVALID_CHECK_IN_CODE), or TOO_EARLY for a future appointment.
  Future<Ticket> checkIn(String ticketId, String code, {required String idempotencyKey});

  Future<TicketPosition> position(String ticketId);

  /// FR-18 / ADR-010: a patient can flag "urgent". It only alerts staff; it
  /// never changes the order. Triage module only.
  Future<Ticket> flagUrgent(String ticketId, {required String idempotencyKey});
}
