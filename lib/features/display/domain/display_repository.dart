/// Public waiting-room board (FR-17). Token numbers only, never names (ADR-013).
class DisplayBoard {
  const DisplayBoard({
    required this.businessName,
    required this.branchName,
    required this.nowServing,
    required this.upNext,
    required this.waitingCount,
    required this.isOpen,
    this.checkInPayload,
  });

  final String businessName;
  final String branchName;

  /// Tickets currently CALLED or IN_SERVICE, most recently called first.
  final List<ServingSlot> nowServing;

  /// Next few WAITING tokens in call order.
  final List<String> upNext;
  final int waitingCount;
  final bool isOpen;

  /// QR contents for check-in, when the branch requires it (FR-15).
  final String? checkInPayload;
}

class ServingSlot {
  const ServingSlot({required this.tokenLabel, required this.counterName, required this.isCalled});

  final String tokenLabel;
  final String counterName;

  /// `true` while CALLED (customer should walk up), `false` once IN_SERVICE.
  final bool isCalled;
}

abstract interface class DisplayRepository {
  /// Authenticated by the branch display token, not a user session.
  /// Throws AppFailure(FORBIDDEN) for a wrong token.
  Future<DisplayBoard> displayBoard(String branchId, String displayToken);
}
