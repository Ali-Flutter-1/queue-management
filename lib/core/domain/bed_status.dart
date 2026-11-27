/// Bed lifecycle. Mirrors docs/FLOW.md §6.
enum BedStatus {
  available('AVAILABLE'),
  reserved('RESERVED'),
  occupied('OCCUPIED'),
  cleaning('CLEANING'),
  maintenance('MAINTENANCE');

  const BedStatus(this.wire);

  final String wire;

  static BedStatus fromWire(String value) =>
      values.firstWhere((s) => s.wire == value,
          orElse: () => throw ArgumentError('Unknown bed status: $value'));

  bool get canBeAssigned => this == available || this == reserved;
}

enum BedAction { reserve, cancelReservation, assign, release, markCleaned, startMaintenance, endMaintenance }

BedStatus? nextBedStatus(BedStatus from, BedAction action) {
  return switch ((from, action)) {
    (BedStatus.available, BedAction.reserve) => BedStatus.reserved,
    (BedStatus.reserved, BedAction.cancelReservation) => BedStatus.available,
    (BedStatus.available, BedAction.assign) => BedStatus.occupied,
    (BedStatus.reserved, BedAction.assign) => BedStatus.occupied,
    (BedStatus.occupied, BedAction.release) => BedStatus.cleaning,
    (BedStatus.cleaning, BedAction.markCleaned) => BedStatus.available,
    (BedStatus.available, BedAction.startMaintenance) => BedStatus.maintenance,
    (BedStatus.maintenance, BedAction.endMaintenance) => BedStatus.available,
    _ => null,
  };
}
