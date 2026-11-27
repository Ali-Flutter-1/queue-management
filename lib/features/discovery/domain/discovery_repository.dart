import '../../../core/domain/entities.dart';
import '../../../core/domain/queue_rules.dart';
import '../../../core/domain/schedule.dart';

/// A branch as shown in search results.
class BranchSummary {
  const BranchSummary({
    required this.business,
    required this.branch,
    required this.waitingCount,
    this.distanceKm,
  });

  final Business business;
  final Branch branch;
  final int waitingCount;
  final double? distanceKm;
}

/// Live state of one service's queue, as a newcomer would see it.
class ServiceQueueInfo {
  const ServiceQueueInfo({
    required this.service,
    required this.waitingCount,
    required this.openCounters,
    required this.estimate,
  });

  final Service service;
  final int waitingCount;
  final int openCounters;

  /// Wait if you joined now.
  final WaitEstimate estimate;
}

class BranchDetails {
  const BranchDetails({
    required this.business,
    required this.branch,
    required this.services,
    required this.isOpenNow,
    required this.today,
    this.isHolidayToday = false,
  });

  final Business business;
  final Branch branch;
  final List<ServiceQueueInfo> services;

  /// Whether remote joining is allowed right now (FR-5, ADR-021).
  final bool isOpenNow;
  final DayHours today;
  final bool isHolidayToday;

  /// Clinics and hospitals show the "not an emergency service" notice (ADR-010).
  bool get isHealthcare =>
      business.type == BusinessType.clinic || business.type == BusinessType.hospital;
}

abstract interface class DiscoveryRepository {
  /// Approved businesses only.
  Future<List<BranchSummary>> search({
    String? query,
    BusinessType? category,
    double? lat,
    double? lng,
  });

  /// Active services with live queue info. Throws AppFailure(NOT_FOUND).
  Future<BranchDetails> branchDetails(String branchId);
}
