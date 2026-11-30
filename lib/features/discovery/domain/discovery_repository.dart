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
    this.shortestWait,
  });

  final Business business;
  final Branch branch;
  final int waitingCount;
  final double? distanceKm;

  /// FR-28: best "join now" estimate across its services; `null` when closed
  /// or no counter is open.
  final WaitEstimate? shortestWait;
}

/// One counter / staff member a customer can ask for (FR-29).
class ProviderOption {
  const ProviderOption({
    required this.counterId,
    required this.name,
    required this.isOpen,
    required this.estimate,
    this.peopleAhead = 0,
  });

  final String counterId;
  final String name;
  final bool isOpen;

  /// Callable customers this counter would serve before a newcomer.
  final int peopleAhead;

  /// Wait if you joined now asking for this counter.
  final WaitEstimate estimate;
}

/// Live state of one service's queue, as a newcomer would see it.
class ServiceQueueInfo {
  const ServiceQueueInfo({
    required this.service,
    required this.waitingCount,
    required this.openCounters,
    required this.estimate,
    this.providers = const [],
  });

  final Service service;
  final int waitingCount;
  final int openCounters;

  /// Wait if you joined now ("anyone available").
  final WaitEstimate estimate;

  /// Counters a customer may choose; empty when the branch doesn't allow it.
  final List<ProviderOption> providers;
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
