import '../../../core/domain/reports.dart';

/// FR-22. business_admin only.
abstract interface class ReportsRepository {
  /// [from]..[to] are inclusive branch-local dates, at most [maxReportDays].
  /// Throws AppFailure(INVALID_INPUT) for a bad range.
  Future<BranchReport> branchReport(String branchId, {required DateTime from, required DateTime to});
}
