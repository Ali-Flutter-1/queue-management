import 'package:queue_domain/appointments.dart' as d;
import 'package:queue_domain/entities.dart' as d;
import 'package:queue_domain/issue_report.dart' as d;
import 'package:queue_domain/queue_rules.dart' as d;
import 'package:queue_domain/ticket_status.dart' as d;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'branch_ctx.dart';
import 'core.dart';

/// Ticket operations for customers, web guests (FR-25) and staff. Ordering
/// and estimates come from queue_domain via [BranchCtx], never re-implemented
/// here. Every mutation: branch lock → idempotency → audit row → announce.
class QueueService {
  const QueueService();

  // ----------------------------------------------------------- customer

  Future<Ticket> joinQueue(Session s,
      {required int branchId, required int serviceId, int? preferredCounterId, required String key}) async {
    final user = await currentUser(s);
    return _ticketResult(s, branchId, (ctx) async {
      return once(s, ctx.tx, key: key, userId: user.id, operation: 'joinQueue', run: () async {
        final t = await _create(ctx,
            serviceId: serviceId,
            customerId: user.id,
            source: 'app',
            preferredCounterId: preferredCounterId,
            enforceHours: true);
        return t.id!;
      });
    });
  }

  /// Own ticket (or staff of its business).
  Future<Ticket> cancel(Session s, {required int ticketId, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _ticket(s, ticketId);
    if (ticket.customerId != user.id) await requireStaffAt(s, user, ticket.businessId, branchId: ticket.branchId);
    return _act(s, user.id, ticket, d.TicketAction.cancel, key);
  }

  Future<List<Ticket>> myActiveTickets(Session s) async {
    final user = await currentUser(s);
    final rows = await Ticket.db.find(
      s,
      where: (t) => t.customerId.equals(user.id!) & t.status.inSet(activeStatuses),
      orderBy: (t) => t.createdAt,
    );
    return rows.map(forClient).toList();
  }

  /// Finished tickets (completed, cancelled, no-show), newest first.
  Future<List<VisitInfo>> myHistory(Session s, int limit) async {
    final user = await currentUser(s);
    final rows = await Ticket.db.find(
      s,
      where: (t) => t.customerId.equals(user.id!) & t.status.inSet(terminalStatuses),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
      limit: limit.clamp(1, 200),
    );
    final names = await _names(s, rows);
    return [
      for (final t in rows)
        VisitInfo(
          ticket: forClient(t),
          businessName: names.businesses[t.businessId] ?? '',
          branchName: names.branches[t.branchId] ?? '',
          serviceName: names.services[t.serviceId] ?? '',
        ),
    ];
  }

  /// Own ticket, or staff of its business.
  Future<TicketPosition> position(Session s, int ticketId) async {
    final user = await currentUser(s);
    final ticket = await _ticket(s, ticketId);
    if (ticket.customerId != user.id) await requireStaffAt(s, user, ticket.businessId, branchId: ticket.branchId);
    return readBranch(s, ticket.branchId, (ctx) async => ctx.positionOf(await _reread(ctx, ticketId)));
  }

  Future<Ticket> checkIn(Session s, {required int ticketId, required String code, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _own(s, user, ticketId);
    return _ticketResult(s, ticket.branchId, (ctx) => once(s, ctx.tx, key: key, userId: user.id, operation: 'checkIn',
        run: () async => (await _checkInWithCode(ctx, await _reread(ctx, ticketId), code)).id!));
  }

  /// FR-18: alerts staff only; never changes the order.
  Future<Ticket> flagUrgent(Session s, {required int ticketId, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _own(s, user, ticketId);
    return _ticketResult(s, ticket.branchId, (ctx) async {
      if (!hasModule(ctx.business, d.BusinessModule.triage)) throw fail('FORBIDDEN', 'Triage module is off');
      return once(s, ctx.tx, key: key, userId: user.id, operation: 'flagUrgent', run: () async {
        final t = await _reread(ctx, ticketId);
        if (!activeStatuses.contains(t.status)) throw fail('INVALID_TRANSITION');
        return (await ctx.save(t, t.copyWith(urgentFlag: true), 'flag_urgent', byUserId: user.id)).id!;
      });
    });
  }

  Future<Ticket> pushBack(Session s, {required int ticketId, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _own(s, user, ticketId);
    return _ticketResult(s, ticket.branchId, (ctx) => once(s, ctx.tx, key: key, userId: user.id, operation: 'pushBack',
        run: () async => (await _pushBack(ctx, await _reread(ctx, ticketId), user.id)).id!));
  }

  Future<void> reportIssue(Session s,
      {required int ticketId, required String kind, String? note, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _own(s, user, ticketId);
    await s.db.transaction((tx) => once(s, tx, key: key, userId: user.id, operation: 'reportIssue',
        run: () async => _fileIssue(s, tx, ticket, kind, note)));
  }

  // ------------------------------------------------------- appointments

  /// FR-14. Slots of one service on the branch-local day containing [date].
  Future<List<SlotInfo>> slots(Session s, {required int branchId, required int serviceId, required DateTime date}) =>
      readBranch(s, branchId, (ctx) async {
        final svc = ctx.services[serviceId];
        if (ctx.business.status != 'approved' || svc == null || !svc.isActive || !svc.allowsAppointments) {
          return <SlotInfo>[];
        }
        final out = <SlotInfo>[];
        for (final start in _slotStarts(ctx, svc, toWall(ctx.branch, date))) {
          final instant = toInstant(ctx.branch, start);
          out.add(SlotInfo(start: instant, remaining: svc.slotCapacity - await _bookedAt(ctx, serviceId, instant)));
        }
        return out;
      });

  Future<Ticket> bookAppointment(Session s,
      {required int branchId, required int serviceId, required DateTime slotStart, required String key}) async {
    final user = await currentUser(s);
    return _ticketResult(s, branchId, (ctx) => once(s, ctx.tx, key: key, userId: user.id, operation: 'book', run: () async {
          final start = slotStart.toUtc();
          final svc = await _requireBookable(ctx, serviceId, start);
          await _checkCustomerLimits(ctx, user.id!);
          final date = localDateOf(ctx.branch, start);
          final t = await ctx.insert(Ticket(
            businessId: ctx.business.id!,
            branchId: branchId,
            serviceId: svc.id!,
            customerId: user.id,
            source: 'app',
            kind: 'appointment',
            serviceDate: date,
            tokenNo: await ctx.nextToken(date),
            status: d.TicketStatus.booked.wire,
            slotTime: start,
            createdAt: ctx.now,
          ));
          await _event(ctx, t, 'book', user.id);
          return t.id!;
        }));
  }

  Future<Ticket> reschedule(Session s, {required int ticketId, required DateTime slotStart, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _own(s, user, ticketId);
    return _ticketResult(s, ticket.branchId, (ctx) => once(s, ctx.tx, key: key, userId: user.id, operation: 'reschedule',
        run: () async {
          final t = await _reread(ctx, ticketId);
          if (t.status != d.TicketStatus.booked.wire || t.slotTime == null) throw fail('INVALID_TRANSITION');
          if (t.slotTime!.isBefore(ctx.now.add(d.bookingLeadTime))) {
            throw fail('SLOT_UNAVAILABLE', 'Too close to the current slot');
          }
          final start = slotStart.toUtc();
          await _requireBookable(ctx, t.serviceId, start, exceptTicketId: t.id);
          final date = localDateOf(ctx.branch, start);
          final after = t.copyWith(
            slotTime: start,
            serviceDate: date,
            // Token numbers are per day: a new day means a new number.
            tokenNo: date == t.serviceDate ? t.tokenNo : await ctx.nextToken(date),
          );
          return (await ctx.save(t, after, 'reschedule', byUserId: user.id)).id!;
        }));
  }

  // ------------------------------------------------- no-install web guest

  Future<GuestJoin> joinAsGuest(Session s,
      {required int branchId,
      required int serviceId,
      required String name,
      String? phone,
      int? preferredCounterId,
      required String key}) async {
    requireText(name, max: 60);
    final cleanPhone = normalizeGuestPhone(phone);
    // No sign-in here, so limit by address and cap web joins per branch.
    await rateLimitIp(s, 'guest_join', max: guestJoinsPerIp, window: const Duration(hours: 1));
    await rateLimit(s, 'guest_join:branch:$branchId', max: guestJoinsPerBranch, window: const Duration(minutes: 10));
    final ticket = await _ticketResult(s, branchId, (ctx) => once(s, ctx.tx, key: key, userId: null, operation: 'joinAsGuest',
        run: () async => (await _create(ctx,
                serviceId: serviceId,
                walkInName: name.trim(),
                walkInPhone: cleanPhone,
                source: 'web',
                preferredCounterId: preferredCounterId,
                enforceHours: true))
            .id!));
    return GuestJoin(ticket: ticket, accessToken: guestSecretFor(s, ticket.id!));
  }

  Future<Ticket> _guestTicket(Session s, int ticketId, String accessToken) async {
    final t = await Ticket.db.findById(s, ticketId);
    if (t == null || t.source != 'web' || !sameSecret(accessToken, guestSecretFor(s, ticketId))) {
      throw fail('FORBIDDEN', 'Invalid ticket link');
    }
    return t;
  }

  Future<TicketPosition> guestPosition(Session s, int ticketId, String accessToken) async {
    final t = await _guestTicket(s, ticketId, accessToken);
    return readBranch(s, t.branchId, (ctx) async => ctx.positionOf(await _reread(ctx, ticketId)));
  }

  Future<Ticket> guestCancel(Session s, int ticketId, String accessToken, String key) async =>
      _act(s, null, await _guestTicket(s, ticketId, accessToken), d.TicketAction.cancel, key);

  Future<Ticket> guestCheckIn(Session s, int ticketId, String accessToken, String code, String key) async {
    final t = await _guestTicket(s, ticketId, accessToken);
    return _ticketResult(s, t.branchId, (ctx) => once(s, ctx.tx, key: key, userId: null, operation: 'checkIn',
        run: () async => (await _checkInWithCode(ctx, await _reread(ctx, ticketId), code)).id!));
  }

  Future<Ticket> guestPushBack(Session s, int ticketId, String accessToken, String key) async {
    final t = await _guestTicket(s, ticketId, accessToken);
    return _ticketResult(s, t.branchId, (ctx) => once(s, ctx.tx, key: key, userId: null, operation: 'pushBack',
        run: () async => (await _pushBack(ctx, await _reread(ctx, ticketId), null)).id!));
  }

  Future<void> guestReportIssue(Session s, int ticketId, String accessToken, String kind, String? note, String key) async {
    final t = await _guestTicket(s, ticketId, accessToken);
    await s.db.transaction((tx) => once(s, tx, key: key, userId: null, operation: 'reportIssue',
        run: () async => _fileIssue(s, tx, t, kind, note)));
  }

  // -------------------------------------------------------------- staff

  /// FLOW.md §5: atomic per branch. Two counters calling at once get two
  /// different customers.
  Future<Ticket> callNext(Session s, {required int counterId, required String key}) async {
    final user = await currentUser(s);
    final counter = await _counter(s, counterId);
    await requireStaffAt(s, user, counter.businessId, branchId: counter.branchId);
    return _ticketResult(s, counter.branchId, (ctx) async {
      await ctx.sweep();
      return once(s, ctx.tx, key: key, userId: user.id, operation: 'callNext', run: () async {
        if (ctx.business.status != 'approved') throw fail('BUSINESS_NOT_APPROVED');
        final c = ctx.counters[counterId]!;
        if (c.status != 'open') throw fail('INVALID_TRANSITION', 'counter is not open');
        if (ctx.isBusy(counterId)) throw fail('COUNTER_BUSY');
        final next = ctx.nextFor(c);
        if (next == null) throw fail('QUEUE_EMPTY');
        return (await ctx.transition(next, d.TicketAction.call, counterId: counterId, byUserId: user.id)).id!;
      });
    });
  }

  /// FR-29 manual assignment: call this waiting ticket to the counter.
  Future<Ticket> callTicket(Session s, {required int counterId, required int ticketId, required String key}) async {
    final user = await currentUser(s);
    final counter = await _counter(s, counterId);
    await requireStaffAt(s, user, counter.businessId, branchId: counter.branchId);
    return _ticketResult(s, counter.branchId, (ctx) async {
      await ctx.sweep();
      return once(s, ctx.tx, key: key, userId: user.id, operation: 'callTicket', run: () async {
        if (ctx.business.status != 'approved') throw fail('BUSINESS_NOT_APPROVED');
        final c = ctx.counters[counterId]!;
        if (c.status != 'open') throw fail('INVALID_TRANSITION', 'counter is not open');
        if (ctx.isBusy(counterId)) throw fail('COUNTER_BUSY');
        final t = ctx.today[ticketId];
        if (t == null) throw fail('FORBIDDEN');
        if (t.status != d.TicketStatus.waiting.wire) throw fail('INVALID_TRANSITION');
        if (!c.serviceIds.contains(t.serviceId) || (t.preferredCounterId != null && t.preferredCounterId != counterId)) {
          throw fail('WRONG_COUNTER');
        }
        if (ctx.branch.requireCheckIn && t.checkedInAt == null) throw fail('NOT_CHECKED_IN');
        return (await ctx.transition(t, d.TicketAction.call, counterId: counterId, byUserId: user.id)).id!;
      });
    });
  }

  /// recall, start, skip, no_show, complete, cancel.
  Future<Ticket> staffAct(Session s, {required int ticketId, required String action, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _ticket(s, ticketId);
    await requireStaffAt(s, user, ticket.businessId, branchId: ticket.branchId);
    final a = d.TicketAction.values.where((x) => x.wire == action).firstOrNull;
    const supported = {
      d.TicketAction.recall,
      d.TicketAction.start,
      d.TicketAction.skip,
      d.TicketAction.noShow,
      d.TicketAction.complete,
      d.TicketAction.cancel,
    };
    if (a == null || !supported.contains(a)) throw fail('INVALID_INPUT', 'action');
    return _act(s, user.id, ticket, a, key);
  }

  Future<Ticket> transfer(Session s, {required int ticketId, required int toServiceId, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _ticket(s, ticketId);
    await requireStaffAt(s, user, ticket.businessId, branchId: ticket.branchId);
    return _ticketResult(s, ticket.branchId, (ctx) async {
      if (ctx.services[toServiceId]?.isActive != true) throw fail('NOT_FOUND', 'Service not found');
      return once(s, ctx.tx, key: key, userId: user.id, operation: 'transfer', run: () async {
        final t = await _reread(ctx, ticketId);
        return (await ctx.transition(t, d.TicketAction.transfer, toServiceId: toServiceId, byUserId: user.id)).id!;
      });
    });
  }

  Future<Ticket> addWalkIn(Session s,
      {required int branchId,
      required int serviceId,
      required String name,
      String? phone,
      int? preferredCounterId,
      required String key}) async {
    final user = await currentUser(s);
    final branch = await Branch.db.findById(s, branchId);
    if (branch == null) throw fail('NOT_FOUND');
    await requireStaffAt(s, user, branch.businessId, branchId: branchId);
    requireText(name, max: 60);
    final cleanPhone = normalizeGuestPhone(phone);
    return _ticketResult(s, branchId, (ctx) => once(s, ctx.tx, key: key, userId: user.id, operation: 'addWalkIn',
        run: () async => (await _create(ctx,
                serviceId: serviceId,
                walkInName: name.trim(),
                walkInPhone: cleanPhone,
                source: 'staff',
                preferredCounterId: preferredCounterId,
                byUserId: user.id))
            .id!));
  }

  /// Hospital triage (ADR-010): staff set 1 (most urgent) to 5.
  Future<Ticket> setPriority(Session s, {required int ticketId, required int level, required String key}) async {
    final user = await currentUser(s);
    final ticket = await _ticket(s, ticketId);
    await requireStaffAt(s, user, ticket.businessId, branchId: ticket.branchId);
    if (level < 1 || level > 5) throw fail('INVALID_INPUT', 'level');
    return _ticketResult(s, ticket.branchId, (ctx) async {
      if (!hasModule(ctx.business, d.BusinessModule.triage)) throw fail('FORBIDDEN', 'Triage module is off');
      return once(s, ctx.tx, key: key, userId: user.id, operation: 'setPriority', run: () async {
        final t = await _reread(ctx, ticketId);
        if (!activeStatuses.contains(t.status)) throw fail('INVALID_TRANSITION');
        return (await ctx.save(t, t.copyWith(priority: level), 'set_priority', byUserId: user.id)).id!;
      });
    });
  }

  /// Today's active tickets of a branch, in call order (staff only).
  Future<List<BoardRow>> board(Session s, int branchId) async {
    final user = await currentUser(s);
    final branch = await Branch.db.findById(s, branchId);
    if (branch == null) throw fail('NOT_FOUND');
    await requireStaffAt(s, user, branch.businessId, branchId: branchId);
    return readBranch(s, branchId, (ctx) async {
      final ordered = d.sortForCall(ctx.active.map(toDomain), ctx.now);
      return [
        for (final x in ordered)
          await () async {
            final t = ctx.today[int.parse(x.id)]!;
            return BoardRow(
              ticket: forClient(t),
              displayName: await ctx.displayName(t),
              serviceName: ctx.services[t.serviceId]?.name ?? '',
              counterName: t.counterId == null ? null : ctx.counters[t.counterId]?.name,
              preferredCounterName: t.preferredCounterId == null ? null : ctx.counters[t.preferredCounterId]?.name,
            );
          }(),
      ];
    });
  }

  /// Today's completed services at one counter (console footer).
  Future<CounterDay> counterToday(Session s, int counterId) async {
    final user = await currentUser(s);
    final c = await _counter(s, counterId);
    await requireStaffAt(s, user, c.businessId, branchId: c.branchId);
    return readBranch(s, c.branchId, (ctx) async {
      final done = ctx.today.values
          .where((t) => t.counterId == counterId && t.status == d.TicketStatus.completed.wire)
          .toList();
      final secs = [
        for (final t in done)
          if (t.startedAt != null && t.completedAt != null) t.completedAt!.difference(t.startedAt!).inSeconds,
      ];
      return CounterDay(
        served: done.length,
        revenue: done.fold<double>(0, (sum, t) => sum + (ctx.services[t.serviceId]?.price ?? 0)),
        avgServiceSeconds: secs.isEmpty ? null : secs.reduce((a, b) => a + b) ~/ secs.length,
      );
    });
  }

  /// Open, pause or close a counter. Opening records who staffs it.
  Future<Counter> setCounterStatus(Session s, int counterId, String status, {required String key}) async {
    if (!const {'open', 'paused', 'closed'}.contains(status)) throw fail('INVALID_INPUT', 'status');
    final user = await currentUser(s);
    final c = await _counter(s, counterId);
    await requireStaffAt(s, user, c.businessId, branchId: c.branchId);
    return withBranch(s, c.branchId, (ctx) async {
      await once(s, ctx.tx, key: key, userId: user.id, operation: 'setCounterStatus', run: () async {
        // Finish (or no-show) the current customer first; pausing is fine.
        if (status == 'closed' && ctx.isBusy(counterId)) throw fail('COUNTER_BUSY');
        final saved = await Counter.db.updateRow(
          s,
          ctx.counters[counterId]!.copyWith(status: status, currentStaffId: status == 'open' ? user.id : null),
          transaction: ctx.tx,
        );
        ctx.counters[counterId] = saved;
        ctx.changed = true;
        return saved.id!;
      });
      return ctx.counters[counterId]!;
    });
  }


  // ------------------------------------------------------------ helpers

  /// Runs [body] (returning a ticket id) under the branch lock, then reads
  /// the committed ticket.
  Future<Ticket> _ticketResult(Session s, int branchId, Future<int> Function(BranchCtx ctx) body) async {
    final id = await withBranch(s, branchId, body);
    return forClient((await Ticket.db.findById(s, id))!);
  }

  Future<Ticket> _act(Session s, int? userId, Ticket ticket, d.TicketAction action, String key) =>
      _ticketResult(s, ticket.branchId, (ctx) => once(s, ctx.tx, key: key, userId: userId, operation: 'act:${action.wire}',
          run: () async =>
              (await ctx.transition(await _reread(ctx, ticket.id!), action, byUserId: userId)).id!));

  Future<Ticket> _ticket(Session s, int id) async =>
      await Ticket.db.findById(s, id) ?? (throw fail('NOT_FOUND', 'Ticket not found'));

  Future<Ticket> _own(Session s, AppUser user, int id) async {
    final t = await _ticket(s, id);
    if (t.customerId != user.id) throw fail('FORBIDDEN');
    return t;
  }

  Future<Counter> _counter(Session s, int id) async =>
      await Counter.db.findById(s, id) ?? (throw fail('NOT_FOUND', 'Counter not found'));

  /// Current row inside the locked transaction.
  Future<Ticket> _reread(BranchCtx ctx, int id) async =>
      ctx.today[id] ?? await Ticket.db.findById(ctx.s, id, transaction: ctx.tx) ?? (throw fail('NOT_FOUND'));

  Future<void> _event(BranchCtx ctx, Ticket t, String action, int? by) => TicketEvent.db.insertRow(
        ctx.s,
        TicketEvent(businessId: t.businessId, ticketId: t.id!, toStatus: t.status, action: action, byUserId: by, at: ctx.now),
        transaction: ctx.tx,
      );

  Future<Ticket> _create(
    BranchCtx ctx, {
    required int serviceId,
    int? customerId,
    String? walkInName,
    String? walkInPhone,
    required String source,
    int? preferredCounterId,
    bool enforceHours = false,
    int? byUserId,
  }) async {
    if (ctx.business.status != 'approved') throw fail('BUSINESS_NOT_APPROVED');
    // FR-5: customers can only join while open. Staff may still add walk-ins.
    if (enforceHours && !ctx.isOpenNow) throw fail('BRANCH_CLOSED');
    final svc = ctx.services[serviceId];
    if (svc == null || !svc.isActive) throw fail('NOT_FOUND', 'Service not found');
    if (preferredCounterId != null) {
      final pc = ctx.counters[preferredCounterId];
      if (pc == null || !pc.serviceIds.contains(serviceId)) throw fail('INVALID_INPUT', 'Counter does not offer this service');
      // Customers may choose only when the branch allows it; staff always may.
      if (source != 'staff' && !ctx.branch.customerChoosesStaff) throw fail('INVALID_INPUT', 'Choosing staff is off');
    }
    if (customerId != null) await _checkCustomerLimits(ctx, customerId);
    // Web guests are limited by phone when they give one (ADR-032).
    if (source == 'web' && walkInPhone != null) await _checkPhoneLimits(ctx, walkInPhone);
    // FR-12: max queue size per service.
    if (svc.maxQueue != null && ctx.waitingFor(serviceId).length >= svc.maxQueue!) throw fail('QUEUE_FULL');

    final created = await ctx.insert(Ticket(
      businessId: ctx.business.id!,
      branchId: ctx.branchId,
      serviceId: serviceId,
      customerId: customerId,
      walkInName: walkInName,
      walkInPhone: walkInPhone,
      source: source,
      kind: 'queue',
      serviceDate: ctx.serviceDate,
      tokenNo: await ctx.nextToken(ctx.serviceDate),
      status: d.TicketStatus.waiting.wire,
      preferredCounterId: preferredCounterId,
      queueEnteredAt: ctx.now,
      checkedInAt: ctx.branch.requireCheckIn ? null : ctx.now,
      createdAt: ctx.now,
    ));
    // Q-14: remember what we promised, to measure accuracy later.
    final eta = ctx.etaFor(created);
    final stored = eta == null
        ? created
        : await ctx.save(created, created.copyWith(etaMinAtJoin: eta.minMinutes, etaMaxAtJoin: eta.maxMinutes), 'update');
    await _event(ctx, stored, 'join', byUserId ?? customerId);
    return stored;
  }

  /// FR-12 (one active ticket per business) and FLOW §7 (repeat no-shows).
  Future<void> _checkCustomerLimits(BranchCtx ctx, int customerId) async {
    await lockBusiness(ctx.s, ctx.tx, ctx.business.id!);
    final mine = await Ticket.db.find(
      ctx.s,
      where: (t) => t.customerId.equals(customerId) & t.businessId.equals(ctx.business.id!),
      transaction: ctx.tx,
    );
    final dm = mine.map(toDomain).toList();
    if (d.recentNoShows(dm, '$customerId', '${ctx.business.id}', ctx.now) >= d.noShowLimit) throw fail('TOO_MANY_NO_SHOWS');
    if (mine.any((t) => activeStatuses.contains(t.status))) throw fail('ALREADY_HAS_ACTIVE_TICKET');
  }

  Future<void> _checkPhoneLimits(BranchCtx ctx, String phone) async {
    await lockBusiness(ctx.s, ctx.tx, ctx.business.id!);
    final mine = await Ticket.db.find(
      ctx.s,
      where: (t) => t.walkInPhone.equals(phone) & t.businessId.equals(ctx.business.id!),
      transaction: ctx.tx,
    );
    final since = ctx.now.subtract(d.noShowWindow);
    final noShows =
        mine.where((t) => t.status == d.TicketStatus.noShow.wire && (t.calledAt ?? t.serviceDate).isAfter(since)).length;
    if (noShows >= d.noShowLimit) throw fail('TOO_MANY_NO_SHOWS');
    if (mine.any((t) => activeStatuses.contains(t.status))) throw fail('ALREADY_HAS_ACTIVE_TICKET');
  }

  Future<Ticket> _checkInWithCode(BranchCtx ctx, Ticket t, String code) async {
    if (t.serviceDate != ctx.serviceDate) throw fail('TOO_EARLY');
    final payload = d.CheckInPayload.parse(code, fallbackBranchId: '${t.branchId}');
    if (payload == null || payload.branchId != '${t.branchId}' || payload.code != checkInCodeFor(ctx.s, ctx.branch, ctx.now)) {
      throw fail('INVALID_CHECK_IN_CODE');
    }
    if (t.checkedInAt != null && t.status == d.TicketStatus.waiting.wire) return t;
    return ctx.transition(t, d.TicketAction.checkIn);
  }

  Future<Ticket> _pushBack(BranchCtx ctx, Ticket t, int? by) async {
    if (!d.canPushBack(toDomain(t))) throw fail('INVALID_TRANSITION');
    return ctx.save(t, t.copyWith(heldUntil: ctx.now.add(d.pushbackDuration)), 'push_back', byUserId: by);
  }

  Future<int> _fileIssue(Session s, Transaction tx, Ticket t, String kind, String? note) async {
    if (!d.IssueKind.values.any((k) => k.wire == kind) || !d.isValidIssueNote(note)) throw fail('INVALID_INPUT');
    final at = t.queueEnteredAt ?? t.slotTime ?? t.serviceDate;
    if (serverClock().difference(at) > d.issueReportWindow) throw fail('INVALID_INPUT');
    final existing = await IssueReport.db.findFirstRow(s, where: (r) => r.ticketId.equals(t.id!), transaction: tx);
    if (existing != null) throw fail('ALREADY_REPORTED');
    final svc = await Service.db.findById(s, t.serviceId, transaction: tx);
    final r = await IssueReport.db.insertRow(
      s,
      IssueReport(
        businessId: t.businessId,
        branchId: t.branchId,
        ticketId: t.id!,
        tokenNo: t.tokenNo,
        kind: kind,
        serviceName: svc?.name,
        note: d.cleanIssueNote(note),
        createdAt: serverClock(),
      ),
      transaction: tx,
    );
    return r.id!;
  }

  /// Wall-clock slot starts on the branch-local day of [wallDate].
  List<DateTime> _slotStarts(BranchCtx ctx, Service svc, DateTime wallDate) => d.slotStarts(
        schedule: ctx.schedule,
        date: wallDate,
        slotMinutes: svc.slotMinutes ?? svc.avgMinutes,
        now: ctx.wallNow,
      );

  Future<int> _bookedAt(BranchCtx ctx, int serviceId, DateTime instant, {int? exceptTicketId}) async {
    final rows = await Ticket.db.find(
      ctx.s,
      where: (t) =>
          t.serviceId.equals(serviceId) &
          t.kind.equals('appointment') &
          t.slotTime.equals(instant) &
          t.status.inSet(activeStatuses),
      transaction: ctx.tx,
    );
    return rows.where((t) => t.id != exceptTicketId).length;
  }

  Future<Service> _requireBookable(BranchCtx ctx, int serviceId, DateTime start, {int? exceptTicketId}) async {
    if (ctx.business.status != 'approved') throw fail('BUSINESS_NOT_APPROVED');
    final svc = ctx.services[serviceId];
    if (svc == null || !svc.isActive || !svc.allowsAppointments || !hasModule(ctx.business, d.BusinessModule.appointments)) {
      throw fail('NOT_FOUND', 'Service not bookable');
    }
    final wall = toWall(ctx.branch, start);
    if (!_slotStarts(ctx, svc, wall).contains(wall) ||
        await _bookedAt(ctx, serviceId, start, exceptTicketId: exceptTicketId) >= svc.slotCapacity) {
      throw fail('SLOT_UNAVAILABLE');
    }
    return svc;
  }

  Future<({Map<int, String> businesses, Map<int, String> branches, Map<int, String> services})> _names(
      Session s, List<Ticket> rows) async {
    if (rows.isEmpty) return (businesses: <int, String>{}, branches: <int, String>{}, services: <int, String>{});
    final biz = {for (final t in rows) t.businessId}, br = {for (final t in rows) t.branchId}, sv = {for (final t in rows) t.serviceId};
    return (
      businesses: {for (final x in await Business.db.find(s, where: (t) => t.id.inSet(biz))) x.id!: x.name},
      branches: {for (final x in await Branch.db.find(s, where: (t) => t.id.inSet(br))) x.id!: x.name},
      services: {for (final x in await Service.db.find(s, where: (t) => t.id.inSet(sv))) x.id!: x.name},
    );
  }
}
