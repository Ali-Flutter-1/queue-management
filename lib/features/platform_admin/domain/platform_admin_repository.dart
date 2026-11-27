import '../../../core/domain/entities.dart';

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

/// Platform admin only (FR-2).
abstract interface class PlatformAdminRepository {
  Future<List<BusinessListing>> businesses({BusinessStatus? status});

  /// Approve, suspend or re-approve.
  Future<Business> setBusinessStatus(String businessId, BusinessStatus status,
      {required String idempotencyKey});
}
