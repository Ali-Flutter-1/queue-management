import 'package:queue_domain/entities.dart' as d;
import 'package:queue_domain/geo.dart' as d;
import 'package:queue_domain/notifications.dart' as d;
import 'package:queue_domain/schedule.dart' as d;
import 'package:queue_domain/ticket_status.dart' as d;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'branch_ctx.dart';
import 'core.dart';
import 'phone_auth.dart';

/// Business owner operations (FR-2 registration, FR-3 staff, FR-4 services
/// and counters, FR-5 hours, FR-26/27/29 settings) and the platform admin
/// (approval, overview). All but [registerBusiness] need business_admin.
class SetupService {
  const SetupService();

  // ------------------------------------------------------- registration

  /// A PENDING business with one branch; the caller becomes its admin.
  Future<Business> registerBusiness(Session s,
      {required String name,
      required String type,
      required String branchName,
      required String address,
      double? lat,
      double? lng,
      required String key}) async {
    final u = await currentUser(s);
    for (final v in [name, branchName, address]) {
      requireText(v, max: 200);
    }
    _requirePin(lat, lng);
    final businessType = d.BusinessType.values.where((t) => t.name == type).firstOrNull;
    if (businessType == null) throw fail('INVALID_INPUT', 'type');
    final id = await s.db.transaction((tx) => once(s, tx, key: key, userId: u.id, operation: 'registerBusiness',
        run: () async {
          final base = d.slugify(name.trim());
          var slug = base;
          for (var i = 2; await Business.db.count(s, where: (t) => t.slug.equals(slug), transaction: tx) > 0; i++) {
            slug = '$base-$i';
          }
          final biz = await Business.db.insertRow(
            s,
            Business(
              name: name.trim(),
              slug: slug,
              type: businessType.name,
              status: 'pending',
              modules: [for (final m in d.defaultModulesFor(businessType)) m.name],
              ownerUserId: u.id,
              createdAt: serverClock(),
            ),
            transaction: tx,
          );
          await Branch.db.insertRow(
            s,
            Branch(
              businessId: biz.id!,
              name: branchName.trim(),
              address: address.trim(),
              lat: lat,
              lng: lng,
              scheduleJson: d.encodeSchedule(d.BranchSchedule.defaultHours()),
            ),
            transaction: tx,
          );
          await Membership.db.insertRow(s, Membership(userId: u.id!, businessId: biz.id!, role: 'business_admin'), transaction: tx);
          return biz.id!;
        }));
    return (await Business.db.findById(s, id))!;
  }

  /// Both or neither, and on Earth.
  void _requirePin(double? lat, double? lng) {
    if ((lat == null) != (lng == null)) throw fail('INVALID_INPUT', 'pin');
    if (lat != null && !d.isValidCoordinate(lat, lng!)) throw fail('INVALID_INPUT', 'pin');
  }

  Future<Branch> saveBranchLocation(Session s, int branchId,
      {required String address, double? lat, double? lng, required String key}) async {
    requireText(address, max: 200);
    _requirePin(lat, lng);
    return _branchEdit(s, branchId, key, 'saveBranchLocation',
        // Saving without a pin clears it.
        (b) => b.copyWith(address: address.trim(), lat: lat, lng: lng));
  }

  Future<Branch> saveBranchSettings(Session s, int branchId,
      {required bool requireCheckIn,
      required int noShowMinutes,
      bool? customerChoosesStaff,
      String? assignmentMode,
      String? notifyChannel,
      int? nearTurnAt,
      required String key}) async {
    if (noShowMinutes < 1 || noShowMinutes > 120) throw fail('INVALID_INPUT');
    if (nearTurnAt != null && !d.nearTurnOptions.contains(nearTurnAt)) throw fail('INVALID_INPUT');
    if (assignmentMode != null && !const {'manual', 'auto'}.contains(assignmentMode)) throw fail('INVALID_INPUT');
    if (notifyChannel != null && !d.NotifyChannel.values.any((c) => c.name == notifyChannel)) throw fail('INVALID_INPUT');
    return _branchEdit(
      s,
      branchId,
      key,
      'saveBranchSettings',
      (b) => b.copyWith(
        requireCheckIn: requireCheckIn,
        noShowMinutes: noShowMinutes,
        customerChoosesStaff: customerChoosesStaff ?? b.customerChoosesStaff,
        assignmentMode: assignmentMode ?? b.assignmentMode,
        notifyChannel: notifyChannel ?? b.notifyChannel,
        nearTurnAt: nearTurnAt ?? b.nearTurnAt,
      ),
    );
  }

  /// Opening hours, breaks and holidays (FR-5) as schedule JSON.
  Future<String> saveSchedule(Session s, int branchId, String scheduleJson, String key) async {
    final d.BranchSchedule schedule;
    try {
      schedule = d.decodeSchedule(scheduleJson);
    } catch (_) {
      throw fail('INVALID_INPUT', 'schedule');
    }
    if (schedule.validate().isNotEmpty) throw fail('INVALID_INPUT', 'schedule');
    final b = await _branchEdit(s, branchId, key, 'saveSchedule', (b) => b.copyWith(scheduleJson: d.encodeSchedule(schedule)));
    return b.scheduleJson!;
  }

  Future<String> scheduleOfBranch(Session s, int branchId) async {
    final u = await currentUser(s);
    final b = await _branch(s, branchId);
    await requireStaffAt(s, u, b.businessId, branchId: branchId);
    return d.encodeSchedule(scheduleOf(b));
  }

  Future<Branch> _branchEdit(Session s, int branchId, String key, String op, Branch Function(Branch) edit) async {
    final u = await currentUser(s);
    final b = await _branch(s, branchId);
    await requireAdminAt(s, u, b.businessId);
    await withBranch(s, branchId, (ctx) async {
      await once(s, ctx.tx, key: key, userId: u.id, operation: op, run: () async {
        ctx.branch = await Branch.db.updateRow(s, edit(ctx.branch), transaction: ctx.tx);
        ctx.changed = true;
        return branchId;
      });
    });
    return (await Branch.db.findById(s, branchId))!;
  }

  // ------------------------------------------------------- admin lookups

  Future<List<Business>> myAdminBusinesses(Session s) async {
    final u = await currentUser(s);
    final ms = await Membership.db.find(s, where: (t) => t.userId.equals(u.id!) & t.role.equals('business_admin'));
    if (ms.isEmpty) return [];
    return Business.db.find(s, where: (t) => t.id.inSet(<int>{for (final m in ms) m.businessId}), orderBy: (t) => t.id);
  }

  Future<List<Branch>> branchesOf(Session s, int businessId) async {
    final u = await currentUser(s);
    await requireStaffAt(s, u, businessId);
    return Branch.db.find(s, where: (t) => t.businessId.equals(businessId), orderBy: (t) => t.id);
  }

  // ----------------------------------------------- services and counters

  Future<Service> saveService(Session s, Service input, String key) async {
    final u = await currentUser(s);
    final branch = await _branch(s, input.branchId);
    await requireAdminAt(s, u, branch.businessId);
    requireText(input.name);
    final price = input.price, maxQueue = input.maxQueue, slot = input.slotMinutes;
    if (input.avgMinutes < 1 ||
        input.avgMinutes > 480 ||
        (price != null && price < 0) ||
        (maxQueue != null && maxQueue < 1) ||
        (slot != null && (slot < 5 || slot > 480)) ||
        input.slotCapacity < 1 ||
        input.slotCapacity > 50) {
      throw fail('INVALID_INPUT');
    }
    final id = await withBranch(s, branch.id!, (ctx) => once(s, ctx.tx, key: key, userId: u.id, operation: 'saveService',
        run: () async {
          if (input.id != null && ctx.services[input.id] == null) throw fail('NOT_FOUND', 'Service not found');
          final row = input.copyWith(businessId: branch.businessId, name: input.name.trim());
          final saved = input.id == null
              ? await Service.db.insertRow(s, row, transaction: ctx.tx)
              : await Service.db.updateRow(s, row, transaction: ctx.tx);
          ctx.services[saved.id!] = saved;
          ctx.changed = true;
          return saved.id!;
        }));
    return (await Service.db.findById(s, id))!;
  }

  Future<Counter> saveCounter(Session s,
      {int? id, required int branchId, required String name, required String kind, required List<int> serviceIds, required String key}) async {
    final u = await currentUser(s);
    final branch = await _branch(s, branchId);
    await requireAdminAt(s, u, branch.businessId);
    requireText(name);
    if (!d.CounterKind.values.any((k) => k.name == kind)) throw fail('INVALID_INPUT', 'kind');
    final saved = await withBranch(s, branchId, (ctx) => once(s, ctx.tx, key: key, userId: u.id, operation: 'saveCounter',
        run: () async {
          if (serviceIds.isEmpty || serviceIds.any((x) => ctx.services[x] == null)) throw fail('INVALID_INPUT');
          final existing = id == null ? null : ctx.counters[id];
          if (id != null && existing == null) throw fail('NOT_FOUND', 'Counter not found');
          final row = existing == null
              ? await Counter.db.insertRow(
                  s,
                  Counter(
                      businessId: branch.businessId,
                      branchId: branchId,
                      name: name.trim(),
                      kind: kind,
                      status: 'closed',
                      serviceIds: serviceIds.toSet().toList()),
                  transaction: ctx.tx)
              : await Counter.db.updateRow(
                  s, existing.copyWith(name: name.trim(), kind: kind, serviceIds: serviceIds.toSet().toList()),
                  transaction: ctx.tx);
          ctx.counters[row.id!] = row;
          ctx.changed = true;
          return row.id!;
        }));
    return (await Counter.db.findById(s, saved))!;
  }

  // --------------------------------------------------- public profile

  Future<Business> savePublicProfile(Session s, int businessId,
      {required String slug, required bool listedInDiscovery, required String key}) async {
    final u = await currentUser(s);
    await requireAdminAt(s, u, businessId);
    final clean = slug.trim().toLowerCase();
    if (!d.isValidSlug(clean)) throw fail('INVALID_INPUT', 'slug');
    await s.db.transaction((tx) => once(s, tx, key: key, userId: u.id, operation: 'savePublicProfile', run: () async {
          final taken = await Business.db.count(s, where: (t) => t.slug.equals(clean) & t.id.notEquals(businessId), transaction: tx);
          if (taken > 0) throw fail('SLUG_TAKEN');
          final b = (await Business.db.findById(s, businessId, transaction: tx))!;
          await Business.db.updateRow(s, b.copyWith(slug: clean, listedInDiscovery: listedInDiscovery), transaction: tx);
          return businessId;
        }));
    return (await Business.db.findById(s, businessId))!;
  }

  Future<String> displayToken(Session s, int branchId) async {
    final u = await currentUser(s);
    final b = await _branch(s, branchId);
    await requireAdminAt(s, u, b.businessId);
    if (b.displayToken != null) return b.displayToken!;
    return s.db.transaction((tx) async {
      final fresh = (await Branch.db.findById(s, branchId, transaction: tx))!;
      if (fresh.displayToken != null) return fresh.displayToken!;
      final token = randomCode(24);
      await Branch.db.updateRow(s, fresh.copyWith(displayToken: token), transaction: tx);
      return token;
    });
  }

  Future<String> rotateDisplayToken(Session s, int branchId, String key) async {
    final b = await _branchEdit(s, branchId, key, 'rotateDisplayToken', (b) => b.copyWith(displayToken: randomCode(24)));
    return b.displayToken!;
  }

  // -------------------------------------------------------------- staff

  Future<List<StaffMember>> staffOf(Session s, int businessId) async {
    final u = await currentUser(s);
    await requireAdminAt(s, u, businessId);
    final ms = await Membership.db.find(s, where: (t) => t.businessId.equals(businessId), orderBy: (t) => t.id);
    if (ms.isEmpty) return [];
    final users = {
      for (final x in await AppUser.db.find(s, where: (t) => t.id.inSet(<int>{for (final m in ms) m.userId}))) x.id!: x,
    };
    return [
      for (final m in ms)
        StaffMember(
          phone: users[m.userId]!.phone,
          name: users[m.userId]!.name,
          role: m.role,
          branchId: m.branchId,
          isPending: users[m.userId]!.signedInAt == null,
          canManageBeds: m.canManageBeds,
        ),
    ];
  }

  /// Invites are by phone; the person may not have signed up yet.
  Future<void> inviteStaff(Session s,
      {required int businessId,
      required String phone,
      required String role,
      int? branchId,
      required bool canManageBeds,
      required String key}) async {
    final u = await currentUser(s);
    await requireAdminAt(s, u, businessId);
    if (!const {'business_admin', 'staff'}.contains(role)) throw fail('INVALID_INPUT', 'role');
    // Admins run the whole business; admin checks are not branch-scoped.
    if (role == 'business_admin' && branchId != null) throw fail('INVALID_INPUT', 'Admins cover every branch');
    final p = normalizeLoginPhone(phone);
    if (branchId != null) {
      final br = await Branch.db.findById(s, branchId);
      if (br?.businessId != businessId) throw fail('NOT_FOUND', 'Branch not found');
    }
    final person = await findOrCreateUser(s, p);
    await s.db.transaction((tx) => once(s, tx, key: key, userId: u.id, operation: 'inviteStaff', run: () async {
          // Re-inviting replaces the role; never demote the only admin.
          await lockBusiness(s, tx, businessId);
          if (role != 'business_admin') await _requireAnotherAdmin(s, tx, businessId, person.id!);
          await Membership.db.deleteWhere(s,
              where: (t) => t.userId.equals(person.id!) & t.businessId.equals(businessId), transaction: tx);
          final m = await Membership.db.insertRow(
            s,
            Membership(userId: person.id!, businessId: businessId, role: role, branchId: branchId, canManageBeds: canManageBeds),
            transaction: tx,
          );
          return m.id!;
        }));
  }

  /// LAST_ADMIN if [userId] is the business's only admin. Call under
  /// [lockBusiness] so two admins can't remove each other at once.
  Future<void> _requireAnotherAdmin(Session s, Transaction tx, int businessId, int userId) async {
    final admins = await Membership.db.find(s,
        where: (t) => t.businessId.equals(businessId) & t.role.equals('business_admin'), transaction: tx);
    if (admins.length == 1 && admins.single.userId == userId) throw fail('LAST_ADMIN');
  }

  Future<void> removeStaff(Session s, {required int businessId, required String phone, required String key}) async {
    final u = await currentUser(s);
    await requireAdminAt(s, u, businessId);
    final person = await AppUser.db.findFirstRow(s, where: (t) => t.phone.equals(normalizeLoginPhone(phone)));
    if (person == null) return;
    await s.db.transaction((tx) => once(s, tx, key: key, userId: u.id, operation: 'removeStaff', run: () async {
          await lockBusiness(s, tx, businessId);
          await _requireAnotherAdmin(s, tx, businessId, person.id!);
          await Membership.db.deleteWhere(s,
              where: (t) => t.userId.equals(person.id!) & t.businessId.equals(businessId), transaction: tx);
          return person.id!;
        }));
  }

  // ------------------------------------------------------ platform admin

  Future<List<BusinessListingInfo>> businesses(Session s, String? status) async {
    requirePlatformAdmin(await currentUser(s));
    final list = await Business.db.find(s, where: status == null ? null : (t) => t.status.equals(status));
    final owners = {
      for (final x in await AppUser.db.find(s, where: (t) => t.id.inSet(<int>{for (final b in list) ?b.ownerUserId}))) x.id!: x,
    };
    final out = <BusinessListingInfo>[];
    for (final b in list) {
      final br = await Branch.db.findFirstRow(s, where: (t) => t.businessId.equals(b.id!), orderBy: (t) => t.id);
      var owner = owners[b.ownerUserId]?.phone;
      if (owner == null) {
        final m = await Membership.db.findFirstRow(s,
            where: (t) => t.businessId.equals(b.id!) & t.role.equals('business_admin'), orderBy: (t) => t.id);
        owner = m == null ? '' : (await AppUser.db.findById(s, m.userId))?.phone ?? '';
      }
      out.add(BusinessListingInfo(business: b, ownerPhone: owner, branchName: br?.name, address: br?.address));
    }
    // Pending first, then by name.
    const order = ['pending', 'approved', 'suspended'];
    out.sort((a, b) {
      final byStatus = order.indexOf(a.business.status).compareTo(order.indexOf(b.business.status));
      return byStatus != 0 ? byStatus : a.business.name.compareTo(b.business.name);
    });
    return out;
  }

  Future<Business> setBusinessStatus(Session s, int businessId, String status, String key) async {
    final u = await currentUser(s);
    requirePlatformAdmin(u);
    if (!const {'pending', 'approved', 'suspended'}.contains(status)) throw fail('INVALID_INPUT', 'status');
    await s.db.transaction((tx) => once(s, tx, key: key, userId: u.id, operation: 'setBusinessStatus', run: () async {
          final b = await Business.db.findById(s, businessId, transaction: tx);
          if (b == null) throw fail('NOT_FOUND', 'Business not found');
          if (!d.canChangeBusinessStatus(d.BusinessStatus.values.byName(b.status), d.BusinessStatus.values.byName(status))) {
            throw fail('INVALID_TRANSITION', '${b.status} -/-> $status');
          }
          await Business.db.updateRow(s, b.copyWith(status: status), transaction: tx);
          if (b.status != status) {
            await AdminAuditEvent.db.insertRow(
              s,
              AdminAuditEvent(
                actorUserId: u.id!,
                businessId: businessId,
                action: 'set_business_status',
                fromValue: b.status,
                toValue: status,
                at: serverClock(),
              ),
              transaction: tx,
            );
          }
          return businessId;
        }));
    // ADR-049: a suspended business's waiting and booked customers are told
    // their ticket is cancelled instead of watching a queue nobody serves.
    // Tickets already called or in service finish normally. Safe to repeat.
    for (final br in await Branch.db.find(s, where: (t) => t.businessId.equals(businessId))) {
      if (status == 'suspended') {
        await withBranch(s, br.id!, (ctx) async {
          final open = await Ticket.db.find(s,
              where: (t) => t.branchId.equals(br.id!) & t.status.inSet({'BOOKED', 'WAITING'}), transaction: ctx.tx);
          for (final t in open) {
            await ctx.transition(t, d.TicketAction.cancel, byUserId: u.id);
          }
        });
      }
      // Open branch pages and consoles refetch and see the new status.
      await announce(s, br.id!);
    }
    return (await Business.db.findById(s, businessId))!;
  }

  /// Counts only, never customer data (ADR-039).
  Future<OverviewInfo> overview(Session s) async {
    requirePlatformAdmin(await currentUser(s));
    // Counts are done by the database (no per-branch loads), so this stays
    // fast with many businesses. Branch "today" is each branch's local day.
    final now = serverClock();
    final nowSql = now.toIso8601String().replaceFirst('Z', '');
    var approvedCount = 0, pendingCount = 0;
    final byType = <String, int>{};
    for (final r in await s.db.unsafeQuery(
        'SELECT "status", "type", count(*)::int FROM "business" GROUP BY "status", "type"')) {
      final status = r[0] as String, type = r[1] as String, n = r[2] as int;
      if (status == 'approved') {
        approvedCount += n;
        byType[type] = (byType[type] ?? 0) + n;
      } else if (status == 'pending') {
        pendingCount += n;
      }
    }
    final businesses = {
      for (final b in await Business.db.find(s, where: (t) => t.status.equals('approved'))) b.id!: b,
    };
    final branches = businesses.isEmpty
        ? <Branch>[]
        : await Branch.db.find(s, where: (t) => t.businessId.inSet(businesses.keys.toSet()));
    final stats = <int, List<Object?>>{
      for (final r in await s.db.unsafeQuery(
        'SELECT b."id", '
        '(SELECT count(*)::int FROM "counter" c WHERE c."branchId" = b."id"), '
        '(SELECT count(*)::int FROM "counter" c WHERE c."branchId" = b."id" AND c."status" = \'open\'), '
        '(count(t."id") FILTER (WHERE t."status" = @waiting))::int, '
        '(count(t."id") FILTER (WHERE t."status" = @completed))::int, '
        '(avg(floor(extract(epoch FROM (t."calledAt" - t."queueEnteredAt")) / 60)) '
        '  FILTER (WHERE t."calledAt" IS NOT NULL AND t."queueEnteredAt" IS NOT NULL))::float8 '
        'FROM "branch" b JOIN "business" z ON z."id" = b."businessId" AND z."status" = \'approved\' '
        'LEFT JOIN "ticket" t ON t."branchId" = b."id" '
        '  AND t."serviceDate" = date_trunc(\'day\', @now::timestamp + make_interval(mins => b."utcOffsetMinutes"::int)) '
        'GROUP BY b."id"',
        parameters: QueryParameters.named({
          'now': nowSql,
          'waiting': d.TicketStatus.waiting.wire,
          'completed': d.TicketStatus.completed.wire,
        }),
      ))
        r[0] as int: r,
    };
    final venues = <VenueInfo>[];
    var waitingNow = 0, served = 0;
    for (final br in branches) {
      final r = stats[br.id!];
      final waiting = (r?[3] as int?) ?? 0;
      final avg = r?[5] as double?;
      waitingNow += waiting;
      served += (r?[4] as int?) ?? 0;
      venues.add(VenueInfo(
        business: businesses[br.businessId]!,
        branch: br,
        totalCounters: (r?[1] as int?) ?? 0,
        openCounters: (r?[2] as int?) ?? 0,
        waiting: waiting,
        isOpenNow: scheduleOf(br).isOpenAt(toWall(br, now)),
        avgWaitMinutesToday: avg?.round(),
      ));
    }
    venues.sort((a, b) => b.waiting.compareTo(a.waiting));
    // Messages since each branch's own local midnight.
    final messages = <String, int>{
      for (final r in await s.db.unsafeQuery(
        'SELECT m."channel", count(*)::int FROM "outbound_message" m JOIN "branch" b ON b."id" = m."branchId" '
        'WHERE m."createdAt" + make_interval(mins => b."utcOffsetMinutes"::int) '
        '  >= date_trunc(\'day\', @now::timestamp + make_interval(mins => b."utcOffsetMinutes"::int)) '
        'GROUP BY m."channel"',
        parameters: QueryParameters.named({'now': nowSql}),
      ))
        r[0] as String: r[1] as int,
    };
    return OverviewInfo(
      approvedBusinesses: approvedCount,
      pendingApprovals: pendingCount,
      waitingNow: waitingNow,
      servedToday: served,
      messagesToday: messages,
      businessesByType: byType,
      venues: venues,
    );
  }


  Future<Branch> _branch(Session s, int id) async =>
      await Branch.db.findById(s, id) ?? (throw fail('NOT_FOUND', 'Branch not found'));
}
