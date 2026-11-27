import '../../../core/domain/hospital.dart';

/// A bed on the board, with its current patient (staff only, ADR-013).
class BedView {
  const BedView({
    required this.bed,
    this.patientName,
    this.ticketId,
    this.since,
    this.triage,
    this.reservedForTicketId,
    this.reservedForName,
  });

  final Bed bed;

  /// Current patient (OCCUPIED).
  final String? patientName;
  final String? ticketId;
  final DateTime? since;
  final int? triage;

  /// Who the bed is held for (RESERVED).
  final String? reservedForTicketId;
  final String? reservedForName;
}

/// One row of a ward's bed waitlist, in order.
class WaitlistView {
  const WaitlistView({
    required this.entryId,
    required this.ticketId,
    required this.name,
    required this.priority,
    required this.addedAt,
    this.offeredBedLabel,
  });

  final String entryId;
  final String ticketId;
  final String name;
  final int priority;
  final DateTime addedAt;

  /// Set while a bed is reserved for this patient.
  final String? offeredBedLabel;
}

class WardView {
  const WardView({required this.ward, required this.beds, this.waitlist = const []});

  final Ward ward;
  final List<BedView> beds;

  /// FR-21: patients waiting for a bed here, most urgent first.
  final List<WaitlistView> waitlist;

  int countWhere(bool Function(BedView) test) => beds.where(test).length;
}

/// A today's patient who could be admitted to a bed.
class AdmissionCandidate {
  const AdmissionCandidate({
    required this.ticketId,
    required this.name,
    required this.tokenLabel,
    required this.priority,
    required this.serviceName,
  });

  final String ticketId;
  final String name;
  final String tokenLabel;
  final int priority;
  final String serviceName;
}

/// FR-19 / FR-20. Reading the board needs any staff role at the business;
/// changing beds needs business_admin or `can_manage_beds`; changing wards and
/// beds themselves needs business_admin. Requires the `beds` module.
abstract interface class BedRepository {
  /// Live bed board for a branch, wards in name order, beds in label order.
  Future<List<WardView>> bedBoard(String branchId);

  /// Today's active or just-completed tickets without a bed, most urgent first.
  Future<List<AdmissionCandidate>> admissionCandidates(String branchId);

  Future<Ward> saveWard({
    String? id,
    required String branchId,
    required String name,
    required WardType type,
    required String idempotencyKey,
  });

  Future<Bed> addBed({required String wardId, required String label, required String idempotencyKey});

  /// AVAILABLE/RESERVED → OCCUPIED. Throws BED_TAKEN if someone else got it.
  /// A RESERVED bed can only be given to the patient it is held for.
  Future<Bed> assignBed(String bedId, String ticketId, {required String idempotencyKey});

  /// Discharge: ends the stay, bed → CLEANING.
  Future<Bed> releaseBed(String bedId, {required String idempotencyKey});

  /// Moves the patient: old bed → CLEANING, new bed → OCCUPIED.
  Future<Bed> transferBed(String fromBedId, String toBedId, {required String idempotencyKey});

  /// CLEANING → AVAILABLE.
  Future<Bed> markBedCleaned(String bedId, {required String idempotencyKey});

  /// AVAILABLE ↔ MAINTENANCE.
  Future<Bed> setBedMaintenance(String bedId, bool inMaintenance, {required String idempotencyKey});

  /// FR-21: queue a patient for the next free bed in [wardId]. If a bed is
  /// free now it is reserved for them at once. A patient can wait on one ward.
  Future<void> addToWaitlist(String wardId, String ticketId, {required String idempotencyKey});

  /// Takes a patient off the waitlist (and frees any bed held for them).
  Future<void> removeFromWaitlist(String entryId, {required String idempotencyKey});

  /// Holds an AVAILABLE bed for one patient (AVAILABLE → RESERVED).
  Future<Bed> reserveBed(String bedId, String ticketId, {required String idempotencyKey});

  /// RESERVED → AVAILABLE. A waitlisted patient is taken off the waitlist and
  /// the bed is offered to the next one.
  Future<Bed> cancelReservation(String bedId, {required String idempotencyKey});
}
