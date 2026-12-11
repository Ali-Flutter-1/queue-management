import 'package:queue_domain/queue_rules.dart' as d;
import 'package:queue_domain/schedule.dart' as d;
import 'package:queue_domain/ticket_status.dart' as d;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'branch_ctx.dart';
import 'core.dart';

/// Lookups around the queue: who am I, search, branch and public pages,
/// saved places, and the staff console's branches, services and counters.
/// Customers only ever see counts and estimates, never other customers.
class DirectoryService {
  const DirectoryService();

  static const maxSavedPlaces = 100;

  // ------------------------------------------------------------ account

  Future<MeInfo> me(Session s) async {
    final u = await currentUser(s);
    final ms = await Membership.db.find(s, where: (t) => t.userId.equals(u.id!));
    return MeInfo(
      userId: u.id!,
      phone: u.phone,
      name: u.name,
      isPlatformAdmin: u.isPlatformAdmin,
      memberships: [
        for (final m in ms)
          StaffAt(businessId: m.businessId, role: m.role, branchId: m.branchId, canManageBeds: m.canManageBeds),
      ],
    );
  }

  // ---------------------------------------------------------- discovery

  /// Approved, listed businesses (FR-35). [category] is a BusinessType name.
  Future<List<BranchCard>> search(Session s, {String? query, String? category}) async {
    final q = query?.trim().toLowerCase() ?? '';
    final businesses = {
      for (final b in await Business.db.find(s, where: (t) => t.status.equals('approved') & t.listedInDiscovery.equals(true)))
        if (category == null || b.type == category) b.id!: b,
    };
    if (businesses.isEmpty) return [];
    final branches = await Branch.db.find(s, where: (t) => t.businessId.inSet(businesses.keys.toSet()), orderBy: (t) => t.id);
    return [
      for (final br in branches)
        if (q.isEmpty || businesses[br.businessId]!.name.toLowerCase().contains(q) || br.name.toLowerCase().contains(q))
          await card(s, br.id!),
    ];
  }

  Future<BranchCard> card(Session s, int branchId) => readBranch(s, branchId, (ctx) async {
        final best = ctx.shortestWait();
        final open = d.openStateAt(ctx.schedule, ctx.wallNow);
        return BranchCard(
          business: ctx.business,
          branch: ctx.branch,
          waitingCount: ctx.today.values.where((t) => t.status == d.TicketStatus.waiting.wire).length,
          estimateMinMinutes: best?.minMinutes,
          estimateMaxMinutes: best?.maxMinutes,
          openStatus: open.status.name,
          openChangesAt: open.changesAt == null ? null : toInstant(ctx.branch, open.changesAt!),
          openBreakNext: open.breakNext,
        );
      });

  /// Branch page. NOT_FOUND for unknown, BUSINESS_NOT_APPROVED for pending
  /// or suspended businesses.
  Future<BranchInfo> branchDetails(Session s, int branchId) => readBranch(s, branchId, (ctx) async {
        if (ctx.business.status != 'approved') throw fail('BUSINESS_NOT_APPROVED');
        final wall = ctx.wallNow;
        return BranchInfo(
          business: ctx.business,
          branch: ctx.branch,
          isOpenNow: ctx.isOpenNow,
          isHolidayToday: ctx.schedule.isHoliday(wall),
          scheduleJson: d.encodeSchedule(ctx.schedule),
          localWeekday: wall.weekday,
          services: [
            for (final svc in ctx.services.values.where((x) => x.isActive).toList()..sort((a, b) => a.id!.compareTo(b.id!)))
              () {
                final e = ctx.joinEstimate(svc);
                return ServiceInfo(
                  service: svc,
                  waitingCount: ctx.waitingFor(svc.id!).length,
                  openCounters: ctx.openCountersFor(svc.id!),
                  estimateMinMinutes: e.minMinutes,
                  estimateMaxMinutes: e.maxMinutes,
                  providers: !ctx.branch.customerChoosesStaff
                      ? []
                      : [
                          for (final c in ctx.counters.values.where((c) => c.serviceIds.contains(svc.id)))
                            () {
                              final ahead = ctx.active
                                  .where((t) =>
                                      t.serviceId == svc.id &&
                                      d.isCallCandidate(toDomain(t),
                                          serviceIds: {for (final id in c.serviceIds) '$id'},
                                          requireCheckIn: false,
                                          counterId: '${c.id}'))
                                  .length;
                              final pe = ctx.etaJoinNow(svc.id!, preferredCounterId: c.id) ??
                                  d.estimateWait(peopleAhead: ahead, avgMinutes: ctx.avgMinutes(svc), openCounters: 1);
                              return ProviderInfo(
                                counterId: c.id!,
                                name: c.name,
                                isOpen: c.status == 'open',
                                peopleAhead: ahead,
                                estimateMinMinutes: pe.minMinutes,
                                estimateMaxMinutes: pe.maxMinutes,
                              );
                            }(),
                        ],
                );
              }(),
          ],
        );
      });

  /// Public page by link name (FR-26): approved businesses, listed or not.
  Future<BranchInfo> businessPage(Session s, String slug) async {
    final b = await Business.db.findFirstRow(s, where: (t) => t.slug.equals(slug.trim().toLowerCase()));
    if (b == null || b.status != 'approved') throw fail('NOT_FOUND', 'Page not found');
    // Phase 1: one branch per business (ADR-022).
    final br = await Branch.db.findFirstRow(s, where: (t) => t.businessId.equals(b.id!), orderBy: (t) => t.id);
    if (br == null) throw fail('NOT_FOUND');
    return branchDetails(s, br.id!);
  }

  // ------------------------------------------------------ saved places

  /// FR-33, newest first; places no longer approved drop out.
  Future<List<BranchCard>> savedPlaces(Session s) async {
    final u = await currentUser(s);
    final rows = await SavedPlace.db.find(
      s,
      where: (t) => t.userId.equals(u.id!),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
    );
    final out = <BranchCard>[];
    for (final r in rows) {
      final c = await card(s, r.branchId);
      if (c.business.status == 'approved') out.add(c);
    }
    return out;
  }

  /// Save or unsave. Saving an unknown or unapproved branch is NOT_FOUND;
  /// unsaving always works. Idempotent by nature.
  Future<void> setSaved(Session s, int branchId, bool saved) async {
    final u = await currentUser(s);
    await s.db.transaction((tx) async {
      await SavedPlace.db.deleteWhere(s, where: (t) => t.userId.equals(u.id!) & t.branchId.equals(branchId), transaction: tx);
      if (!saved) return;
      final br = await Branch.db.findById(s, branchId, transaction: tx);
      final biz = br == null ? null : await Business.db.findById(s, br.businessId, transaction: tx);
      if (biz == null || biz.status != 'approved') throw fail('NOT_FOUND');
      if (await SavedPlace.db.count(s, where: (t) => t.userId.equals(u.id!), transaction: tx) >= maxSavedPlaces) {
        throw fail('INVALID_INPUT');
      }
      await SavedPlace.db.insertRow(s, SavedPlace(userId: u.id!, branchId: branchId, createdAt: serverClock()), transaction: tx);
    });
  }

  // -------------------------------------------------------------- staff

  Future<List<StaffBranchInfo>> myBranches(Session s) async {
    final u = await currentUser(s);
    final out = <StaffBranchInfo>[];
    for (final m in await Membership.db.find(s, where: (t) => t.userId.equals(u.id!), orderBy: (t) => t.businessId)) {
      final biz = (await Business.db.findById(s, m.businessId))!;
      for (final br in await Branch.db.find(s, where: (t) => t.businessId.equals(m.businessId), orderBy: (t) => t.id)) {
        if (m.branchId != null && m.branchId != br.id) continue;
        out.add(StaffBranchInfo(business: biz, branch: br, role: m.role, canManageBeds: m.canManageBeds));
      }
    }
    return out;
  }

  Future<List<Service>> services(Session s, int branchId) async {
    await _staffOfBranch(s, branchId);
    return Service.db.find(s, where: (t) => t.branchId.equals(branchId), orderBy: (t) => t.id);
  }

  Future<List<Counter>> counters(Session s, int branchId) async {
    await _staffOfBranch(s, branchId);
    return Counter.db.find(s, where: (t) => t.branchId.equals(branchId), orderBy: (t) => t.name);
  }

  Future<Branch> _staffOfBranch(Session s, int branchId) async {
    final u = await currentUser(s);
    final br = await Branch.db.findById(s, branchId);
    if (br == null) throw fail('NOT_FOUND');
    await requireStaffAt(s, u, br.businessId, branchId: branchId);
    return br;
  }
}
