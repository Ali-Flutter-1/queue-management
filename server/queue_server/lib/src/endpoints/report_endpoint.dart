import 'package:serverpod/serverpod.dart';

import '../business/report_service.dart';
import '../generated/protocol.dart';

/// Reports for business admins. [from] / [to] are branch-local dates.
class ReportEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  static const _r = ReportService();

  Future<ReportData> reportData(Session session, int branchId, DateTime from, DateTime to) =>
      _r.reportData(session, branchId, from, to);

  Future<List<IssueReport>> customerReports(Session session, int branchId, DateTime from, DateTime to) =>
      _r.customerReports(session, branchId, from, to);
}
