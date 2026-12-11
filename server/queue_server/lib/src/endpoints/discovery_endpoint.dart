import 'package:serverpod/serverpod.dart';

import '../business/core.dart';
import '../business/directory_service.dart';
import '../generated/protocol.dart';

/// Public: search, branch and business pages, and live "refetch" events.
/// Counts and estimates only.
class DiscoveryEndpoint extends Endpoint {
  static const _d = DirectoryService();

  /// [category] is a BusinessType name (barber, clinic, ...).
  Future<List<BranchCard>> search(Session session, String? query, String? category) =>
      _d.search(session, query: query, category: category);

  Future<BranchInfo> branchDetails(Session session, int branchId) => _d.branchDetails(session, branchId);

  /// FR-26 public page `/b/<slug>`.
  Future<BranchInfo> businessPage(Session session, String slug) => _d.businessPage(session, slug);

  /// "Something changed at this branch": clients refetch what they show.
  /// Carries no personal data (ADR-007), so signed-out pages may listen.
  Stream<BranchEvent> watchBranch(Session session, int branchId) =>
      session.messages.createStream<BranchEvent>(branchChannel(branchId));
}
