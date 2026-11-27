/// Ticket lifecycle. Mirrors docs/FLOW.md §2 and ADR-011 / ADR-017.
///
/// `skip` is an action, not a stored status: a skipped ticket goes straight
/// back to [TicketStatus.waiting] and the skip is recorded as an event.
enum TicketStatus {
  booked('BOOKED'),
  waiting('WAITING'),
  called('CALLED'),
  inService('IN_SERVICE'),
  completed('COMPLETED'),
  cancelled('CANCELLED'),
  noShow('NO_SHOW');

  const TicketStatus(this.wire);

  /// Value used in the database and API.
  final String wire;

  static TicketStatus fromWire(String value) =>
      values.firstWhere((s) => s.wire == value,
          orElse: () => throw ArgumentError('Unknown ticket status: $value'));

  /// Active tickets count toward the one-active-ticket-per-business limit.
  bool get isActive =>
      this == booked || this == waiting || this == called || this == inService;

  bool get isTerminal => !isActive;
}

/// Everything a customer or staff member can do to a ticket.
enum TicketAction {
  checkIn('check_in'),
  call('call'),
  recall('recall'),
  start('start'),
  skip('skip'),
  noShow('no_show'),
  complete('complete'),
  transfer('transfer'),
  cancel('cancel');

  const TicketAction(this.wire);

  final String wire;
}

/// The state machine. Returns the resulting status, or `null` if the action is
/// not allowed from [from]. The server is the authority (ADR-007); the client
/// uses this only to decide which buttons to show.
TicketStatus? nextStatus(TicketStatus from, TicketAction action) {
  return switch ((from, action)) {
    (TicketStatus.booked, TicketAction.checkIn) => TicketStatus.waiting,
    (TicketStatus.booked, TicketAction.cancel) => TicketStatus.cancelled,
    (TicketStatus.booked, TicketAction.noShow) => TicketStatus.noShow,
    (TicketStatus.waiting, TicketAction.checkIn) => TicketStatus.waiting,
    (TicketStatus.waiting, TicketAction.call) => TicketStatus.called,
    (TicketStatus.waiting, TicketAction.cancel) => TicketStatus.cancelled,
    // Left before being called, or appointment never checked in (ADR-027).
    (TicketStatus.waiting, TicketAction.noShow) => TicketStatus.noShow,
    (TicketStatus.called, TicketAction.recall) => TicketStatus.called,
    (TicketStatus.called, TicketAction.start) => TicketStatus.inService,
    (TicketStatus.called, TicketAction.skip) => TicketStatus.waiting,
    (TicketStatus.called, TicketAction.noShow) => TicketStatus.noShow,
    (TicketStatus.inService, TicketAction.complete) => TicketStatus.completed,
    (TicketStatus.inService, TicketAction.transfer) => TicketStatus.waiting,
    _ => null,
  };
}

/// Actions allowed from [status], in display order.
List<TicketAction> allowedActions(TicketStatus status) => [
      for (final a in TicketAction.values)
        if (nextStatus(status, a) != null) a,
    ];
