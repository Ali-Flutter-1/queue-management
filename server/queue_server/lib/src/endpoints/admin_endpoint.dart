import 'package:serverpod/serverpod.dart';

import '../business/setup_service.dart';
import '../generated/protocol.dart';

/// Platform admin only (FR-2, ADR-039).
class AdminEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _s = SetupService();

  /// [status]: pending | approved | suspended, or null for all.
  Future<List<BusinessListingInfo>> businesses(Session session, String? status) => _s.businesses(session, status);

  Future<OverviewInfo> overview(Session session) => _s.overview(session);

  Future<Business> setBusinessStatus(Session session, int businessId, String status, String idempotencyKey) =>
      _s.setBusinessStatus(session, businessId, status, idempotencyKey);
}
