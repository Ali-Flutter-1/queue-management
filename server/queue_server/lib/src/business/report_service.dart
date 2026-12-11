import 'package:queue_domain/entities.dart' as d;
import 'package:queue_domain/notifications.dart' as d;
import 'package:queue_domain/queue_rules.dart' as d;
import 'package:queue_domain/reports.dart' as d;
import 'package:queue_domain/ticket_status.dart' as d;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'branch_ctx.dart';
import 'core.dart';

/// Reports (admins), the message log, customer reports and the public
/// waiting-room board.
class ReportService {
  const ReportService();

  /// Branch-local dates [from]..[to] (UTC midnights), at most maxReportDays.
  Future<(Branch, DateTime, DateTime)> _range(Session s, int branchId, DateTime from, DateTime to) async {
    final u = await currentUser(s);
    final br = await Branch.db.findById(s, branchId) ?? (throw fail('NOT_FOUND'));
    await requireAdminAt(s, u, br.businessId);
    // The app sends local midnights; read them as branch-local dates.
    final f = toWall(br, from), t = toWall(br, to);
    final start = DateTime.utc(f.year, f.month, f.day), end = DateTime.utc(t.year, t.month, t.day);
    if (end.isBefore(start) || end.difference(start).inDays + 1 > d.maxReportDays) throw fail('INVALID_INPUT');
    return (br, start, end);
  }

  /// Inputs for queue_domain's buildReport, which the app runs (the same
  /// function the demo backend uses). Tickets carry no names or phones.
  Future<ReportData> reportData(Session s, int branchId, DateTime from, DateTime to) async {
    final (br, start, end) = await _range(s, branchId, from, to);
    final biz = (await Business.db.findById(s, br.businessId))!;
    final tickets = await Ticket.db.find(
      s,
      where: (t) => t.branchId.equals(branchId) & t.serviceDate.between(start, end),
      orderBy: (t) => t.id,
    );
    final hasBeds = hasModule(biz, d.BusinessModule.beds);
    var bedCount = 0;
    final stays = <StaySpan>[];
    if (hasBeds) {
      final wards = {for (final w in await Ward.db.find(s, where: (t) => t.branchId.equals(branchId))) w.id!};
      final beds = wards.isEmpty ? <Bed>[] : await Bed.db.find(s, where: (t) => t.wardId.inSet(wards));
      bedCount = beds.length;
      if (beds.isNotEmpty) {
        final rangeEnd = end.add(const Duration(days: 1));
        for (final a in await BedAllocation.db.find(s,
            where: (t) => t.bedId.inSet(<int>{for (final b in beds) b.id!}) & (t.startedAt < rangeEnd))) {
          stays.add(StaySpan(startedAt: a.startedAt, endedAt: a.endedAt));
        }
      }
    }
    return ReportData(
      tickets: [
        for (final t in tickets)
          forClient(t).copyWith(walkInName: t.walkInName == null ? null : '-', walkInPhone: null),
      ],
      services: await Service.db.find(s, where: (t) => t.branchId.equals(branchId)),
      counters: await Counter.db.find(s, where: (t) => t.branchId.equals(branchId)),
      hasBeds: hasBeds,
      bedCount: bedCount,
      stays: stays,
    );
  }

  /// FR-36 reports in the range, newest first.
  Future<List<IssueReport>> customerReports(Session s, int branchId, DateTime from, DateTime to) async {
    final (br, start, end) = await _range(s, branchId, from, to);
    final off = Duration(minutes: br.utcOffsetMinutes);
    return IssueReport.db.find(
      s,
      where: (t) =>
          t.branchId.equals(branchId) &
          (t.createdAt >= start.subtract(off)) &
          (t.createdAt < end.add(const Duration(days: 1)).subtract(off)),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
    );
  }

  /// FR-27 outbox log, newest first; phones masked (no names ever).
  Future<List<OutboundMessage>> messageLog(Session s, int branchId, DateTime from, DateTime to) async {
    final u = await currentUser(s);
    final br = await Branch.db.findById(s, branchId) ?? (throw fail('NOT_FOUND'));
    await requireAdminAt(s, u, br.businessId);
    final rows = await OutboundMessage.db.find(
      s,
      where: (t) => t.branchId.equals(branchId) & (t.createdAt >= from) & (t.createdAt < to),
      orderBy: (t) => t.id,
      orderDescending: true,
      limit: 500,
    );
    return [for (final m in rows) m.copyWith(to: m.to == null ? null : d.maskPhone(m.to!))];
  }

  /// Public board, authenticated by the branch display token. Token numbers
  /// only, never names (ADR-013).
  Future<DisplayInfo> displayBoard(Session s, int branchId, String token) async {
    final br = await Branch.db.findById(s, branchId);
    if (br == null || br.displayToken == null || br.displayToken != token) throw fail('FORBIDDEN');
    return readBranch(s, branchId, (ctx) async {
      final serving = ctx.today.values
          .where((t) => t.status == d.TicketStatus.called.wire || t.status == d.TicketStatus.inService.wire)
          .toList()
        ..sort((a, b) => (b.calledAt ?? b.serviceDate).compareTo(a.calledAt ?? a.serviceDate));
      final waiting = d.sortForCall(ctx.waitingAll.map(toDomain), ctx.now);
      return DisplayInfo(
        businessName: ctx.business.name,
        branchName: br.name,
        nowServing: [
          for (final t in serving)
            ServingInfo(
              tokenNo: t.tokenNo,
              counterName: ctx.counters[t.counterId]?.name ?? '',
              isCalled: t.status == d.TicketStatus.called.wire,
            ),
        ],
        upNext: [for (final t in waiting.take(6)) t.tokenNo],
        waitingCount: waiting.length,
        isOpen: ctx.isOpenNow,
        checkInPayload:
            br.requireCheckIn ? d.CheckInPayload('$branchId', checkInCodeFor(s, br, ctx.now)).encode() : null,
      );
    });
  }
}

extension on BranchCtx {
  Iterable<Ticket> get waitingAll => today.values.where((t) => t.status == d.TicketStatus.waiting.wire);
}
