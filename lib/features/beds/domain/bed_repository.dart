import '../../../core/domain/hospital.dart';

/// A bed on the board, with its current patient (staff only, ADR-013).
class BedView {
  const BedView({required this.bed, this.patientName, this.ticketId, this.since, this.triage});

  final Bed bed;
  final String? patientName;
  final String? ticketId;
  final DateTime? since;
  final int? triage;
}

class WardView {
  const WardView({required this.ward, required this.beds});

  final Ward ward;
  final List<BedView> beds;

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
  Future<Bed> assignBed(String bedId, String ticketId, {required String idempotencyKey});

  /// Discharge: ends the stay, bed → CLEANING.
  Future<Bed> releaseBed(String bedId, {required String idempotencyKey});

  /// Moves the patient: old bed → CLEANING, new bed → OCCUPIED.
  Future<Bed> transferBed(String fromBedId, String toBedId, {required String idempotencyKey});

  /// CLEANING → AVAILABLE.
  Future<Bed> markBedCleaned(String bedId, {required String idempotencyKey});

  /// AVAILABLE ↔ MAINTENANCE.
  Future<Bed> setBedMaintenance(String bedId, bool inMaintenance, {required String idempotencyKey});
}
