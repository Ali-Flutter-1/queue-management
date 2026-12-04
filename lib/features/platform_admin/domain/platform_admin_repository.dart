import '../../../core/domain/entities.dart';
import '../../../core/domain/notifications.dart';

class BusinessListing {
  const BusinessListing({
    required this.business,
    required this.ownerPhone,
    this.branchName,
    this.address,
  });

  final Business business;
  final String ownerPhone;
  final String? branchName;
  final String? address;
}

/// One branch in the platform's live table. Counts only, no customer data.
class VenueLive {
  const VenueLive({
    required this.business,
    required this.branch,
    required this.openCounters,
    required this.totalCounters,
    required this.waiting,
    required this.isOpenNow,
    this.avgWaitMinutesToday,
  });

  final Business business;
  final Branch branch;
  final int openCounters;
  final int totalCounters;
  final int waiting;
  final bool isOpenNow;

  /// Mean join → called today; null before anyone was called.
  final int? avgWaitMinutesToday;

  /// "Busy" badge: 8+ people per open counter, or people waiting with none
  /// open. A hint for support, not an SLA.
  bool get isBusy => openCounters == 0 ? waiting > 0 && isOpenNow : waiting / openCounters >= 8;
}

class PlatformOverview {
  const PlatformOverview({
    required this.approvedBusinesses,
    required this.pendingApprovals,
    required this.waitingNow,
    required this.servedToday,
    required this.messagesToday,
    required this.businessesByType,
    required this.venues,
  });

  final int approvedBusinesses;
  final int pendingApprovals;
  final int waitingNow;
  final int servedToday;
  final Map<MessageChannel, int> messagesToday;

  /// Approved businesses per type.
  final Map<BusinessType, int> businessesByType;

  /// Approved businesses' branches, most waiting first.
  final List<VenueLive> venues;
}

/// Platform admin only (FR-2).
abstract interface class PlatformAdminRepository {
  Future<List<BusinessListing>> businesses({BusinessStatus? status});

  /// Cross-tenant totals for the admin overview. Counts only.
  Future<PlatformOverview> overview();

  /// Approve, suspend or re-approve.
  Future<Business> setBusinessStatus(String businessId, BusinessStatus status,
      {required String idempotencyKey});
}
