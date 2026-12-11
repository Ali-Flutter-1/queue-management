import 'package:serverpod/serverpod.dart';

import '../business/bed_service.dart';
import '../generated/protocol.dart';

/// Hospital beds (FR-19–21). Needs the beds module.
class BedEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _b = BedService();

  Future<List<WardInfo>> bedBoard(Session session, int branchId) => _b.bedBoard(session, branchId);

  Future<List<CandidateInfo>> admissionCandidates(Session session, int branchId) =>
      _b.admissionCandidates(session, branchId);

  /// [type]: a WardType name.
  Future<Ward> saveWard(Session session, int? id, int branchId, String name, String type, String idempotencyKey) =>
      _b.saveWard(session, id: id, branchId: branchId, name: name, type: type, key: idempotencyKey);

  Future<Bed> addBed(Session session, int wardId, String label, String idempotencyKey) =>
      _b.addBed(session, wardId: wardId, label: label, key: idempotencyKey);

  Future<Bed> assignBed(Session session, int bedId, int ticketId, String idempotencyKey) =>
      _b.assignBed(session, bedId, ticketId, idempotencyKey);

  Future<Bed> releaseBed(Session session, int bedId, String idempotencyKey) => _b.releaseBed(session, bedId, idempotencyKey);

  Future<Bed> transferBed(Session session, int fromBedId, int toBedId, String idempotencyKey) =>
      _b.transferBed(session, fromBedId, toBedId, idempotencyKey);

  Future<Bed> markBedCleaned(Session session, int bedId, String idempotencyKey) =>
      _b.markBedCleaned(session, bedId, idempotencyKey);

  Future<Bed> setBedMaintenance(Session session, int bedId, bool inMaintenance, String idempotencyKey) =>
      _b.setBedMaintenance(session, bedId, inMaintenance, idempotencyKey);

  Future<void> addToWaitlist(Session session, int wardId, int ticketId, String idempotencyKey) =>
      _b.addToWaitlist(session, wardId, ticketId, idempotencyKey);

  Future<void> removeFromWaitlist(Session session, int entryId, String idempotencyKey) =>
      _b.removeFromWaitlist(session, entryId, idempotencyKey);

  Future<Bed> reserveBed(Session session, int bedId, int ticketId, String idempotencyKey) =>
      _b.reserveBed(session, bedId, ticketId, idempotencyKey);

  Future<Bed> cancelReservation(Session session, int bedId, String idempotencyKey) =>
      _b.cancelReservation(session, bedId, idempotencyKey);
}
