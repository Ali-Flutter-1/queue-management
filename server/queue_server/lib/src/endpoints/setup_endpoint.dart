import 'package:serverpod/serverpod.dart';

import '../business/core.dart';
import '../business/report_service.dart';
import '../business/setup_service.dart';
import '../generated/protocol.dart';

/// Business registration and setup. All but registerBusiness and
/// myAdminBusinesses need business_admin at that business.
class SetupEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _s = SetupService();

  /// [type]: a BusinessType name.
  Future<Business> registerBusiness(Session session, String name, String type, String branchName, String address,
          double? lat, double? lng, String idempotencyKey) =>
      _s.registerBusiness(session,
          name: name, type: type, branchName: branchName, address: address, lat: lat, lng: lng, key: idempotencyKey);

  Future<Branch> saveBranchLocation(
          Session session, int branchId, String address, double? lat, double? lng, String idempotencyKey) =>
      _s.saveBranchLocation(session, branchId, address: address, lat: lat, lng: lng, key: idempotencyKey);

  Future<List<Business>> myAdminBusinesses(Session session) => _s.myAdminBusinesses(session);

  Future<List<Branch>> branchesOf(Session session, int businessId) => _s.branchesOf(session, businessId);

  Future<List<Service>> servicesOf(Session session, int branchId) async {
    await _admin(session, branchId);
    return Service.db.find(session, where: (t) => t.branchId.equals(branchId), orderBy: (t) => t.id);
  }

  /// Create (id null) or update a service of [service.branchId].
  Future<Service> saveService(Session session, Service service, String idempotencyKey) =>
      _s.saveService(session, service, idempotencyKey);

  Future<List<Counter>> countersOf(Session session, int branchId) async {
    await _admin(session, branchId);
    return Counter.db.find(session, where: (t) => t.branchId.equals(branchId), orderBy: (t) => t.name);
  }

  /// [kind]: desk | chair | doctor | room.
  Future<Counter> saveCounter(Session session, int? id, int branchId, String name, String kind, List<int> serviceIds,
          String idempotencyKey) =>
      _s.saveCounter(session, id: id, branchId: branchId, name: name, kind: kind, serviceIds: serviceIds, key: idempotencyKey);

  /// BranchSchedule JSON (queue_domain encodeSchedule).
  Future<String> scheduleOf(Session session, int branchId) => _s.scheduleOfBranch(session, branchId);

  Future<String> saveSchedule(Session session, int branchId, String scheduleJson, String idempotencyKey) =>
      _s.saveSchedule(session, branchId, scheduleJson, idempotencyKey);

  /// [assignmentMode]: manual | auto. [notifyChannel]: off | whatsapp | sms.
  Future<Branch> saveBranchSettings(Session session, int branchId, bool requireCheckIn, int noShowMinutes,
          bool? customerChoosesStaff, String? assignmentMode, String? notifyChannel, int? nearTurnAt, String idempotencyKey) =>
      _s.saveBranchSettings(session, branchId,
          requireCheckIn: requireCheckIn,
          noShowMinutes: noShowMinutes,
          customerChoosesStaff: customerChoosesStaff,
          assignmentMode: assignmentMode,
          notifyChannel: notifyChannel,
          nearTurnAt: nearTurnAt,
          key: idempotencyKey);

  Future<List<OutboundMessage>> messageLog(Session session, int branchId, DateTime from, DateTime to) =>
      const ReportService().messageLog(session, branchId, from, to);

  Future<Business> savePublicProfile(
          Session session, int businessId, String slug, bool listedInDiscovery, String idempotencyKey) =>
      _s.savePublicProfile(session, businessId, slug: slug, listedInDiscovery: listedInDiscovery, key: idempotencyKey);

  Future<String> displayToken(Session session, int branchId) => _s.displayToken(session, branchId);

  Future<String> rotateDisplayToken(Session session, int branchId, String idempotencyKey) =>
      _s.rotateDisplayToken(session, branchId, idempotencyKey);

  Future<List<StaffMember>> staffOf(Session session, int businessId) => _s.staffOf(session, businessId);

  /// [role]: business_admin | staff. [branchId] null = all branches.
  Future<void> inviteStaff(Session session, int businessId, String phone, String role, int? branchId,
          bool canManageBeds, String idempotencyKey) =>
      _s.inviteStaff(session,
          businessId: businessId,
          phone: phone,
          role: role,
          branchId: branchId,
          canManageBeds: canManageBeds,
          key: idempotencyKey);

  Future<void> removeStaff(Session session, int businessId, String phone, String idempotencyKey) =>
      _s.removeStaff(session, businessId: businessId, phone: phone, key: idempotencyKey);

  Future<void> _admin(Session session, int branchId) async {
    final u = await currentUser(session);
    final br = await Branch.db.findById(session, branchId) ?? (throw fail('NOT_FOUND'));
    await requireAdminAt(session, u, br.businessId);
  }
}
