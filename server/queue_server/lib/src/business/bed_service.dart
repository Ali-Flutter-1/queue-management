import 'package:queue_domain/bed_status.dart' as d;
import 'package:queue_domain/entities.dart' as d;
import 'package:queue_domain/hospital.dart' as d;
import 'package:queue_domain/ticket_status.dart' as d;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'branch_ctx.dart';
import 'core.dart';

/// Hospital beds (FR-19–21, ADR-030). Reading the board: any staff; moving
/// patients: business_admin or can_manage_beds; wards and beds themselves:
/// business_admin. Needs the beds module. Bed changes hold the branch lock,
/// so two people can't take the same bed (FLOW.md §5.3).
class BedService {
  const BedService();

  // -------------------------------------------------------------- reads

  Future<List<WardInfo>> bedBoard(Session s, int branchId) async {
    final u = await currentUser(s);
    final br = await _branch(s, branchId);
    await requireStaffAt(s, u, br.businessId, branchId: branchId);
    return withBranch(s, branchId, (ctx) async {
      _requireModule(ctx.business);
      await _cleanWaitlist(ctx);
      final wards = await Ward.db.find(s, where: (t) => t.branchId.equals(branchId), orderBy: (t) => t.name, transaction: ctx.tx);
      final out = <WardInfo>[];
      for (final w in wards) {
        final beds = await _bedsOf(ctx, w.id!);
        final views = <BedInfo>[];
        for (final b in beds) {
          final a = await _openAllocationOfBed(ctx, b.id!);
          final t = a == null ? null : await _ticket(ctx, a.ticketId);
          final held = b.reservedForTicketId == null ? null : await _ticket(ctx, b.reservedForTicketId!);
          views.add(BedInfo(
            bed: b,
            ticketId: a?.ticketId,
            patientName: t == null ? null : await ctx.displayName(t),
            since: a?.startedAt,
            triage: t?.priority,
            reservedForTicketId: held?.id,
            reservedForName: held == null ? null : await ctx.displayName(held),
          ));
        }
        final waitlist = <WaitlistInfo>[];
        for (final e in await _waitlistOf(ctx, w.id!)) {
          final t = (await _ticket(ctx, e.ticketId))!;
          waitlist.add(WaitlistInfo(
            entryId: e.id!,
            ticketId: e.ticketId,
            name: await ctx.displayName(t),
            priority: t.priority,
            addedAt: e.addedAt,
            offeredBedLabel: e.offeredBedId == null ? null : beds.where((b) => b.id == e.offeredBedId).firstOrNull?.label,
          ));
        }
        out.add(WardInfo(ward: w, beds: views, waitlist: waitlist));
      }
      return out;
    });
  }

  /// Today's patients who could be admitted, most urgent first.
  Future<List<CandidateInfo>> admissionCandidates(Session s, int branchId) async {
    final u = await currentUser(s);
    final br = await _branch(s, branchId);
    await _requireBedManager(s, u, br);
    return readBranch(s, branchId, (ctx) async {
      final list = <Ticket>[];
      for (final t in ctx.today.values) {
        if ((activeStatuses.contains(t.status) || t.status == d.TicketStatus.completed.wire) &&
            await _openAllocationOfTicket(ctx, t.id!) == null) {
          list.add(t);
        }
      }
      list.sort((a, b) {
        final byPriority = a.priority.compareTo(b.priority);
        return byPriority != 0 ? byPriority : a.tokenNo.compareTo(b.tokenNo);
      });
      return [
        for (final t in list)
          CandidateInfo(
            ticketId: t.id!,
            name: await ctx.displayName(t),
            tokenNo: t.tokenNo,
            priority: t.priority,
            serviceName: ctx.services[t.serviceId]?.name ?? '',
          ),
      ];
    });
  }

  // ---------------------------------------------------- wards and beds

  Future<Ward> saveWard(Session s, {int? id, required int branchId, required String name, required String type, required String key}) async {
    final u = await currentUser(s);
    final br = await _branch(s, branchId);
    await requireAdminAt(s, u, br.businessId);
    requireText(name);
    if (!d.WardType.values.any((w) => w.name == type)) throw fail('INVALID_INPUT', 'type');
    final wardId = await withBranch(s, branchId, (ctx) async {
      _requireModule(ctx.business);
      return once(s, ctx.tx, key: key, userId: u.id, operation: 'saveWard', run: () async {
        if (id != null) {
          final w = await Ward.db.findById(s, id, transaction: ctx.tx);
          if (w == null || w.branchId != branchId) throw fail('NOT_FOUND');
          return (await Ward.db.updateRow(s, w.copyWith(name: name.trim(), type: type), transaction: ctx.tx)).id!;
        }
        final w = await Ward.db.insertRow(
            s, Ward(businessId: br.businessId, branchId: branchId, name: name.trim(), type: type), transaction: ctx.tx);
        ctx.changed = true;
        return w.id!;
      });
    });
    return (await Ward.db.findById(s, wardId))!;
  }

  Future<Bed> addBed(Session s, {required int wardId, required String label, required String key}) async {
    final u = await currentUser(s);
    final w = await Ward.db.findById(s, wardId) ?? (throw fail('NOT_FOUND', 'Ward not found'));
    await requireAdminAt(s, u, w.businessId);
    requireText(label, max: 40);
    final bedId = await withBranch(s, w.branchId, (ctx) => once(s, ctx.tx, key: key, userId: u.id, operation: 'addBed',
        run: () async {
          final wardIds = {
            for (final x in await Ward.db.find(s, where: (t) => t.branchId.equals(w.branchId), transaction: ctx.tx)) x.id!,
          };
          final clash = await Bed.db.find(s, where: (t) => t.wardId.inSet(wardIds), transaction: ctx.tx);
          if (clash.any((b) => b.label.toLowerCase() == label.trim().toLowerCase())) {
            throw fail('INVALID_INPUT', 'Bed label already used');
          }
          final b = await Bed.db.insertRow(
              s, Bed(businessId: w.businessId, wardId: wardId, label: label.trim(), status: d.BedStatus.available.wire),
              transaction: ctx.tx);
          await _offerFreeBeds(ctx, wardId);
          ctx.changed = true;
          return b.id!;
        }));
    return (await Bed.db.findById(s, bedId))!;
  }

  // ---------------------------------------------------------- patients

  Future<Bed> assignBed(Session s, int bedId, int ticketId, String key) =>
      _bedOp(s, bedId, key, 'assignBed', (ctx, u, bed) async {
        final t = await _ticket(ctx, ticketId) ?? (throw fail('NOT_FOUND'));
        await _requireAdmissible(ctx, t);
        // Conditional update: only from AVAILABLE/RESERVED (FLOW §5.3).
        _requireAssignableTo(bed, ticketId);
        await _setStatus(ctx, bed, d.BedAction.assign);
        await BedAllocation.db.insertRow(
            s,
            BedAllocation(businessId: bed.businessId, bedId: bedId, ticketId: ticketId, startedAt: ctx.now, assignedBy: u.id!),
            transaction: ctx.tx);
        await _onAdmitted(ctx, bedId, ticketId);
      });

  Future<Bed> releaseBed(Session s, int bedId, String key) => _bedOp(s, bedId, key, 'releaseBed', (ctx, u, bed) async {
        final a = await _openAllocationOfBed(ctx, bedId);
        if (a == null || bed.status != d.BedStatus.occupied.wire) throw fail('INVALID_TRANSITION');
        await BedAllocation.db.updateRow(s, a.copyWith(endedAt: ctx.now), transaction: ctx.tx);
        await _setStatus(ctx, bed, d.BedAction.release);
      });

  Future<Bed> transferBed(Session s, int fromBedId, int toBedId, String key) async {
    final to = await Bed.db.findById(s, toBedId) ?? (throw fail('NOT_FOUND', 'Bed not found'));
    final fromBed = await Bed.db.findById(s, fromBedId) ?? (throw fail('NOT_FOUND', 'Bed not found'));
    final wFrom = (await Ward.db.findById(s, fromBed.wardId))!, wTo = (await Ward.db.findById(s, to.wardId))!;
    if (wFrom.branchId != wTo.branchId) throw fail('FORBIDDEN');
    await _bedOp(s, fromBedId, key, 'transferBed', (ctx, u, from) async {
      final a = await _openAllocationOfBed(ctx, fromBedId);
      if (a == null) throw fail('INVALID_TRANSITION');
      final target = (await Bed.db.findById(s, toBedId, transaction: ctx.tx))!;
      _requireAssignableTo(target, a.ticketId);
      await BedAllocation.db.updateRow(s, a.copyWith(endedAt: ctx.now), transaction: ctx.tx);
      await _setStatus(ctx, from, d.BedAction.release);
      await _setStatus(ctx, target, d.BedAction.assign);
      await BedAllocation.db.insertRow(
          s,
          BedAllocation(businessId: target.businessId, bedId: toBedId, ticketId: a.ticketId, startedAt: ctx.now, assignedBy: u.id!),
          transaction: ctx.tx);
      await _onAdmitted(ctx, toBedId, a.ticketId);
    });
    return (await Bed.db.findById(s, toBedId))!;
  }

  Future<Bed> markBedCleaned(Session s, int bedId, String key) => _bedOp(s, bedId, key, 'markBedCleaned', (ctx, u, bed) async {
        await _setStatus(ctx, bed, d.BedAction.markCleaned);
        await _offerFreeBeds(ctx, bed.wardId);
      });

  Future<Bed> setBedMaintenance(Session s, int bedId, bool on, String key) =>
      _bedOp(s, bedId, key, 'setBedMaintenance', (ctx, u, bed) async {
        await _setStatus(ctx, bed, on ? d.BedAction.startMaintenance : d.BedAction.endMaintenance);
        if (!on) await _offerFreeBeds(ctx, bed.wardId);
      });

  Future<Bed> reserveBed(Session s, int bedId, int ticketId, String key) =>
      _bedOp(s, bedId, key, 'reserveBed', (ctx, u, bed) async {
        final t = await _ticket(ctx, ticketId) ?? (throw fail('NOT_FOUND'));
        await _requireAdmissible(ctx, t);
        if (bed.status != d.BedStatus.available.wire) throw fail('BED_TAKEN');
        if (await _holdsBed(ctx, ticketId)) throw fail('INVALID_INPUT', 'Patient already holds a bed');
        final reserved = await _setStatus(ctx, bed, d.BedAction.reserve);
        await Bed.db.updateRow(s, reserved.copyWith(reservedForTicketId: ticketId), transaction: ctx.tx);
      });

  Future<Bed> cancelReservation(Session s, int bedId, String key) =>
      _bedOp(s, bedId, key, 'cancelReservation', (ctx, u, bed) async {
        if (bed.status != d.BedStatus.reserved.wire) throw fail('INVALID_TRANSITION');
        final ticketId = bed.reservedForTicketId;
        if (ticketId != null) {
          for (final e in await _activeEntriesOf(ctx, ticketId)) {
            await BedWaitlistEntry.db.updateRow(s, e.copyWith(status: 'cancelled', offeredBedId: null), transaction: ctx.tx);
          }
        }
        await _setStatus(ctx, bed, d.BedAction.cancelReservation);
        await _offerFreeBeds(ctx, bed.wardId);
      });

  // ------------------------------------------------------ FR-21 waitlist

  Future<void> addToWaitlist(Session s, int wardId, int ticketId, String key) async {
    final u = await currentUser(s);
    final w = await Ward.db.findById(s, wardId) ?? (throw fail('NOT_FOUND', 'Ward not found'));
    await _requireBedManager(s, u, await _branch(s, w.branchId));
    await withBranch(s, w.branchId, (ctx) => once(s, ctx.tx, key: key, userId: u.id, operation: 'addToWaitlist',
        run: () async {
          await _cleanWaitlist(ctx);
          final t = await _ticket(ctx, ticketId) ?? (throw fail('NOT_FOUND'));
          await _requireAdmissible(ctx, t);
          if ((await _activeEntriesOf(ctx, ticketId)).isNotEmpty || await _holdsBed(ctx, ticketId)) {
            throw fail('INVALID_INPUT', 'Already waiting or holding a bed');
          }
          final e = await BedWaitlistEntry.db.insertRow(
              s,
              BedWaitlistEntry(businessId: w.businessId, wardId: wardId, ticketId: ticketId, addedAt: ctx.now, status: 'waiting'),
              transaction: ctx.tx);
          await _offerFreeBeds(ctx, wardId);
          ctx.changed = true;
          return e.id!;
        }));
  }

  Future<void> removeFromWaitlist(Session s, int entryId, String key) async {
    final u = await currentUser(s);
    final e = await BedWaitlistEntry.db.findById(s, entryId) ?? (throw fail('NOT_FOUND'));
    final w = (await Ward.db.findById(s, e.wardId))!;
    await _requireBedManager(s, u, await _branch(s, w.branchId));
    await withBranch(s, w.branchId, (ctx) => once(s, ctx.tx, key: key, userId: u.id, operation: 'removeFromWaitlist',
        run: () async {
          final current = (await BedWaitlistEntry.db.findById(s, entryId, transaction: ctx.tx))!;
          if (!_isActive(current)) return entryId;
          final freedWard = await _dropEntry(ctx, current);
          if (freedWard != null) await _offerFreeBeds(ctx, freedWard);
          ctx.changed = true;
          return entryId;
        }));
  }

  // ------------------------------------------------------------ helpers

  Future<Bed> _bedOp(Session s, int bedId, String key, String op,
      Future<void> Function(BranchCtx ctx, AppUser u, Bed bed) body) async {
    final u = await currentUser(s);
    final bed = await Bed.db.findById(s, bedId) ?? (throw fail('NOT_FOUND', 'Bed not found'));
    final ward = (await Ward.db.findById(s, bed.wardId))!;
    await _requireBedManager(s, u, await _branch(s, ward.branchId));
    await withBranch(s, ward.branchId, (ctx) => once(s, ctx.tx, key: key, userId: u.id, operation: op, run: () async {
          await body(ctx, u, (await Bed.db.findById(s, bedId, transaction: ctx.tx))!);
          ctx.changed = true;
          return bedId;
        }));
    return (await Bed.db.findById(s, bedId))!;
  }

  void _requireModule(Business b) {
    if (!hasModule(b, d.BusinessModule.beds)) throw fail('FORBIDDEN', 'Beds module is off');
  }

  Future<void> _requireBedManager(Session s, AppUser u, Branch br) async {
    final biz = (await Business.db.findById(s, br.businessId))!;
    _requireModule(biz);
    final m = await requireStaffAt(s, u, br.businessId, branchId: br.id);
    if (!(m.role == 'business_admin' || m.canManageBeds)) throw fail('FORBIDDEN');
  }

  Future<Branch> _branch(Session s, int id) async => await Branch.db.findById(s, id) ?? (throw fail('NOT_FOUND'));

  Future<Ticket?> _ticket(BranchCtx ctx, int id) async =>
      ctx.today[id] ?? await Ticket.db.findById(ctx.s, id, transaction: ctx.tx);

  Future<List<Bed>> _bedsOf(BranchCtx ctx, int wardId) async =>
      (await Bed.db.find(ctx.s, where: (t) => t.wardId.equals(wardId), transaction: ctx.tx))
        ..sort((a, b) => _naturalCompare(a.label, b.label));

  Future<BedAllocation?> _openAllocationOfBed(BranchCtx ctx, int bedId) => BedAllocation.db.findFirstRow(ctx.s,
      where: (t) => t.bedId.equals(bedId) & t.endedAt.equals(null), transaction: ctx.tx);

  Future<BedAllocation?> _openAllocationOfTicket(BranchCtx ctx, int ticketId) => BedAllocation.db.findFirstRow(ctx.s,
      where: (t) => t.ticketId.equals(ticketId) & t.endedAt.equals(null), transaction: ctx.tx);

  Future<bool> _holdsBed(BranchCtx ctx, int ticketId) async =>
      await Bed.db.count(ctx.s, where: (t) => t.reservedForTicketId.equals(ticketId), transaction: ctx.tx) > 0;

  bool _isActive(BedWaitlistEntry e) => e.status == 'waiting' || e.status == 'offered';

  Future<List<BedWaitlistEntry>> _activeEntriesOf(BranchCtx ctx, int ticketId) => BedWaitlistEntry.db.find(ctx.s,
      where: (t) => t.ticketId.equals(ticketId) & t.status.inSet({'waiting', 'offered'}), transaction: ctx.tx);

  /// Active entries of a ward: most urgent first, then earliest (ADR-030).
  Future<List<BedWaitlistEntry>> _waitlistOf(BranchCtx ctx, int wardId, {String? only}) async {
    final rows = await BedWaitlistEntry.db.find(ctx.s,
        where: (t) => t.wardId.equals(wardId) & t.status.inSet(only == null ? {'waiting', 'offered'} : {only}),
        transaction: ctx.tx);
    final priority = <int, int>{for (final e in rows) e.ticketId: (await _ticket(ctx, e.ticketId))?.priority ?? d.defaultPriority};
    d.BedWaitlistEntry dom(BedWaitlistEntry e) =>
        d.BedWaitlistEntry(id: '${e.id}', wardId: '${e.wardId}', ticketId: '${e.ticketId}', addedAt: e.addedAt);
    return rows..sort((a, b) => d.compareWaitlist(dom(a), dom(b), priorityOf: (id) => priority[int.parse(id)]!));
  }

  Future<Bed> _setStatus(BranchCtx ctx, Bed b, d.BedAction action) async {
    final to = d.nextBedStatus(d.BedStatus.fromWire(b.status), action);
    if (to == null) throw fail('INVALID_TRANSITION', '${b.status} -/-> ${action.name}');
    return Bed.db.updateRow(
      ctx.s,
      b.copyWith(status: to.wire, reservedForTicketId: to == d.BedStatus.reserved ? b.reservedForTicketId : null),
      transaction: ctx.tx,
    );
  }

  /// RESERVED beds only go to the patient they are held for (ADR-030).
  void _requireAssignableTo(Bed bed, int ticketId) {
    if (!d.BedStatus.fromWire(bed.status).canBeAssigned) throw fail('BED_TAKEN');
    if (bed.status == d.BedStatus.reserved.wire && bed.reservedForTicketId != ticketId) {
      throw fail('BED_TAKEN', 'Bed is held for another patient');
    }
  }

  Future<void> _requireAdmissible(BranchCtx ctx, Ticket t) async {
    if (t.branchId != ctx.branchId) throw fail('FORBIDDEN');
    if (!(activeStatuses.contains(t.status) || t.status == d.TicketStatus.completed.wire)) throw fail('INVALID_TRANSITION');
    if (await _openAllocationOfTicket(ctx, t.id!) != null) throw fail('INVALID_INPUT', 'Patient already has a bed');
  }

  /// After a patient gets a bed: finish their waitlist entry and release
  /// any other bed that was held for them.
  Future<void> _onAdmitted(BranchCtx ctx, int bedId, int ticketId) async {
    for (final e in await _activeEntriesOf(ctx, ticketId)) {
      await BedWaitlistEntry.db.updateRow(ctx.s, e.copyWith(status: 'done', offeredBedId: null), transaction: ctx.tx);
    }
    final held = await Bed.db.find(ctx.s,
        where: (t) => t.reservedForTicketId.equals(ticketId) & t.id.notEquals(bedId), transaction: ctx.tx);
    for (final b in held) {
      await _setStatus(ctx, b, d.BedAction.cancelReservation);
      await _offerFreeBeds(ctx, b.wardId);
    }
  }

  /// Gives each AVAILABLE bed in the ward to the next WAITING patient.
  Future<void> _offerFreeBeds(BranchCtx ctx, int wardId) async {
    while (true) {
      final free = (await _bedsOf(ctx, wardId)).where((b) => b.status == d.BedStatus.available.wire).toList();
      final next = await _waitlistOf(ctx, wardId, only: 'waiting');
      if (free.isEmpty || next.isEmpty) return;
      final bed = free.first, entry = next.first;
      final reserved = await _setStatus(ctx, bed, d.BedAction.reserve);
      await Bed.db.updateRow(ctx.s, reserved.copyWith(reservedForTicketId: entry.ticketId), transaction: ctx.tx);
      await BedWaitlistEntry.db.updateRow(ctx.s, entry.copyWith(status: 'offered', offeredBedId: bed.id), transaction: ctx.tx);
    }
  }

  /// Patients whose ticket was cancelled or no-show leave the list; a bed
  /// held for them goes to the next patient.
  Future<void> _cleanWaitlist(BranchCtx ctx) async {
    final wardIds = {
      for (final w in await Ward.db.find(ctx.s, where: (t) => t.branchId.equals(ctx.branchId), transaction: ctx.tx)) w.id!,
    };
    if (wardIds.isEmpty) return;
    final freed = <int>{};
    for (final e in await BedWaitlistEntry.db.find(ctx.s,
        where: (t) => t.wardId.inSet(wardIds) & t.status.inSet({'waiting', 'offered'}), transaction: ctx.tx)) {
      final st = (await _ticket(ctx, e.ticketId))?.status;
      if (st == d.TicketStatus.cancelled.wire || st == d.TicketStatus.noShow.wire) {
        // Other screens must refetch: a held bed may be freed or re-offered.
        ctx.changed = true;
        final w = await _dropEntry(ctx, e);
        if (w != null) freed.add(w);
      }
    }
    for (final w in freed) {
      await _offerFreeBeds(ctx, w);
    }
  }

  /// Cancels an entry; frees the bed held for it (without re-offering).
  Future<int?> _dropEntry(BranchCtx ctx, BedWaitlistEntry e) async {
    await BedWaitlistEntry.db.updateRow(ctx.s, e.copyWith(status: 'cancelled', offeredBedId: null), transaction: ctx.tx);
    final bedId = e.offeredBedId;
    if (bedId == null) return null;
    final bed = await Bed.db.findById(ctx.s, bedId, transaction: ctx.tx);
    if (bed == null || bed.reservedForTicketId != e.ticketId) return null;
    await _setStatus(ctx, bed, d.BedAction.cancelReservation);
    return bed.wardId;
  }

  static int _naturalCompare(String a, String b) {
    final re = RegExp(r'(\d+)|(\D+)');
    final pa = re.allMatches(a).map((m) => m.group(0)!).toList();
    final pb = re.allMatches(b).map((m) => m.group(0)!).toList();
    for (var i = 0; i < pa.length && i < pb.length; i++) {
      final na = int.tryParse(pa[i]), nb = int.tryParse(pb[i]);
      final c = na != null && nb != null ? na.compareTo(nb) : pa[i].compareTo(pb[i]);
      if (c != 0) return c;
    }
    return pa.length.compareTo(pb.length);
  }
}
