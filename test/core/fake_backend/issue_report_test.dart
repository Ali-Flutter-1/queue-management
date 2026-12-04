import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/issue_report.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

Matcher _fails(AppErrorCode code) => throwsA(isA<AppFailure>().having((f) => f.code, 'code', code));

void main() {
  var n = 0;
  String key() => 'k${n++}';

  test('customer reports own ticket once; business admin sees it; others cannot', () async {
    var now = DateTime(2026, 11, 25, 12);
    final backend = FakeBackend(clock: () => now);
    addTearDown(backend.dispose);
    await backend.verifyOtp('03001111111', fakeOtpCode);
    final t = await backend.joinQueue(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-beard', idempotencyKey: key());

    await expectLater(
        backend.reportIssue(t.id, IssueKind.other, note: 'x' * (maxIssueNoteLength + 1), idempotencyKey: key()),
        _fails(AppErrorCode.invalidInput));

    final k = key();
    await backend.reportIssue(t.id, IssueKind.wrongWait, note: '  Waited an hour  ', idempotencyKey: k);
    await backend.reportIssue(t.id, IssueKind.wrongWait, note: '  Waited an hour  ', idempotencyKey: k); // retry
    expect(backend.issueReports, hasLength(1));
    expect(backend.issueReports.single.note, 'Waited an hour');
    expect(backend.issueReports.single.tokenLabel, t.tokenLabel);
    await expectLater(backend.reportIssue(t.id, IssueKind.missedTurn, idempotencyKey: key()),
        _fails(AppErrorCode.alreadyReported));

    // Someone else's ticket.
    await backend.actAs('03002222222', () async {
      await expectLater(backend.reportIssue(t.id, IssueKind.other, idempotencyKey: key()), _fails(AppErrorCode.forbidden));
    });

    final day = DateTime(2026, 11, 25);
    final seen = await backend.actAs(
        fakeStaffPhone, () => backend.customerReports(FakeBackend.demoBranchId, from: day, to: day));
    expect(seen.single.kind, IssueKind.wrongWait);
    // Another business's admin.
    await backend.actAs(fakeClinicStaffPhone, () async {
      await expectLater(backend.customerReports(FakeBackend.demoBranchId, from: day, to: day), _fails(AppErrorCode.forbidden));
    });

    // Too old.
    final old = await backend.joinQueue(
        branchId: FakeBackend.clinicBranchId, serviceId: 'svc-opd', idempotencyKey: key());
    now = now.add(issueReportWindow + const Duration(hours: 1));
    await expectLater(backend.reportIssue(old.id, IssueKind.other, idempotencyKey: key()), _fails(AppErrorCode.invalidInput));
  });

  test('web guest reports with the ticket link secret', () async {
    final backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12));
    addTearDown(backend.dispose);
    final g = await backend.joinAsGuest(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-haircut', name: 'G', idempotencyKey: key());
    await expectLater(backend.guestReportIssue(g.ticket.id, 'wrong', IssueKind.missedTurn, idempotencyKey: key()),
        throwsA(isA<AppFailure>()));
    await backend.guestReportIssue(g.ticket.id, backend.guestTokenFor(g.ticket.id)!, IssueKind.missedTurn,
        idempotencyKey: key());
    expect(backend.issueReports.single.ticketId, g.ticket.id);
    expect(backend.issueReports.single.note, isNull);
  });
}
