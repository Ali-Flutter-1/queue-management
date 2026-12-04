import '../../../core/domain/entities.dart';
import '../../../core/domain/notifications.dart';
import '../../../core/domain/roles.dart';
import '../../../core/domain/schedule.dart';

/// A staff row as the business admin sees it. Invites are by phone, so a row
/// can exist before that person has ever signed in ([isPending]).
class StaffMemberView {
  const StaffMemberView({
    required this.phone,
    required this.role,
    this.name,
    this.branchId,
    this.isPending = false,
    this.canManageBeds = false,
  });

  final String phone;
  final String? name;
  final StaffRole role;

  /// `null` = all branches.
  final String? branchId;
  final bool isPending;
  final bool canManageBeds;
}

/// Business owner operations (FR-2 registration, FR-3 staff, FR-4 services and
/// counters, FR-5 hours). All calls except [registerBusiness] require the
/// `business_admin` role at that business.
abstract interface class BusinessSetupRepository {
  /// Creates a PENDING business with one branch; the caller becomes its
  /// business_admin. Platform admin must approve before customers see it.
  Future<Business> registerBusiness({
    required String name,
    required BusinessType type,
    required String branchName,
    required String address,
    double? lat,
    double? lng,
    required String idempotencyKey,
  });

  /// FR-28 / ADR-038: the branch's address and map pin (for "Nearest").
  /// Throws INVALID_INPUT for an empty address or impossible coordinates.
  Future<Branch> saveBranchLocation(
    String branchId, {
    required String address,
    double? lat,
    double? lng,
    required String idempotencyKey,
  });

  /// Businesses where the signed-in user is business_admin.
  Future<List<Business>> myAdminBusinesses();

  Future<List<Branch>> branchesOf(String businessId);

  /// Includes inactive services.
  Future<List<Service>> servicesOf(String branchId);

  /// Creates when [id] is null, otherwise updates.
  Future<Service> saveService({
    String? id,
    required String branchId,
    required String name,
    required int avgMinutes,
    num? price,
    int? maxQueue,
    bool isActive = true,
    bool allowsAppointments = false,
    int? slotMinutes,
    int slotCapacity = 1,
    required String idempotencyKey,
  });

  Future<List<Counter>> countersOf(String branchId);

  Future<Counter> saveCounter({
    String? id,
    required String branchId,
    required String name,
    required CounterKind kind,
    required Set<String> serviceIds,
    required String idempotencyKey,
  });

  Future<BranchSchedule> scheduleOf(String branchId);

  /// Throws AppFailure(INVALID_INPUT) if [schedule.validate] is not empty.
  Future<BranchSchedule> saveSchedule(String branchId, BranchSchedule schedule,
      {required String idempotencyKey});

  /// FR-15 / FR-16 / FR-29 / FR-27 settings. [nearTurnAt] must be one of
  /// [nearTurnOptions], else INVALID_INPUT.
  Future<Branch> saveBranchSettings(
    String branchId, {
    required bool requireCheckIn,
    required int noShowMinutes,
    bool? customerChoosesStaff,
    AssignmentMode? assignmentMode,
    NotifyChannel? notifyChannel,
    int? nearTurnAt,
    required String idempotencyKey,
  });

  /// FR-27: messages sent for this branch in [from, to), newest first.
  /// Business admins only.
  Future<List<OutboundMessage>> messageLog(String branchId, {required DateTime from, required DateTime to});

  /// FR-26 / FR-35: public link name and whether the business is listed in
  /// search. Throws INVALID_INPUT (bad format) or SLUG_TAKEN.
  Future<Business> savePublicProfile(
    String businessId, {
    required String slug,
    required bool listedInDiscovery,
    required String idempotencyKey,
  });

  /// Secret that lets a waiting-room screen read the public board (FR-17).
  Future<String> displayToken(String branchId);

  /// Invalidates screens using the old token.
  Future<String> rotateDisplayToken(String branchId, {required String idempotencyKey});

  Future<List<StaffMemberView>> staffOf(String businessId);

  Future<void> inviteStaff({
    required String businessId,
    required String phone,
    required StaffRole role,
    String? branchId,
    bool canManageBeds = false,
    required String idempotencyKey,
  });

  /// Throws AppFailure(LAST_ADMIN) when removing the only business_admin.
  Future<void> removeStaff({
    required String businessId,
    required String phone,
    required String idempotencyKey,
  });
}
