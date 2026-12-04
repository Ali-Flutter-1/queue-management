import '../../../core/domain/issue_report.dart';
import '../../../core/domain/reports.dart';

/// FR-22. business_admin only.
abstract interface class ReportsRepository {
  /// [from]..[to] are inclusive branch-local dates, at most [maxReportDays].
  /// Throws AppFailure(INVALID_INPUT) for a bad range.
  Future<BranchReport> branchReport(String branchId, {required DateTime from, required DateTime to});

  /// FR-36: customer reports filed in [from]..[to] (branch-local dates),
  /// newest first. Business admins only.
  Future<List<IssueReport>> customerReports(String branchId, {required DateTime from, required DateTime to});
}
