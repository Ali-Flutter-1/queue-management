/// FR-36: a customer tells the business something went wrong with their
/// visit (wrong wait time, missed turn). Goes to the business's Reports page.
///
/// Only the token number and the customer's own words are kept: no names
/// shown to staff here, and the form asks people not to write medical details.
library;

enum IssueKind {
  wrongWait('WRONG_WAIT'),
  missedTurn('MISSED_TURN'),
  other('OTHER');

  const IssueKind(this.wire);
  final String wire;
}

/// Reports are for recent visits only.
const issueReportWindow = Duration(days: 7);
const maxIssueNoteLength = 500;

/// Trimmed note, or null when blank. Check [isValidIssueNote] first.
String? cleanIssueNote(String? note) {
  final t = note?.trim() ?? '';
  return t.isEmpty ? null : t;
}

bool isValidIssueNote(String? note) => (note?.trim().length ?? 0) <= maxIssueNoteLength;

class IssueReport {
  const IssueReport({
    required this.id,
    required this.businessId,
    required this.branchId,
    required this.ticketId,
    required this.tokenLabel,
    required this.kind,
    required this.createdAt,
    this.serviceName,
    this.note,
  });

  final String id;
  final String businessId;
  final String branchId;
  final String ticketId;
  final String tokenLabel;
  final IssueKind kind;
  final DateTime createdAt;
  final String? serviceName;
  final String? note;
}
