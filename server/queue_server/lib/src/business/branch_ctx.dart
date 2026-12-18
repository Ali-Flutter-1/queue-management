import 'package:queue_domain/entities.dart' as d;
import 'package:queue_domain/eta.dart' as d;
import 'package:queue_domain/notifications.dart' as d;
import 'package:queue_domain/queue_rules.dart' as d;
import 'package:queue_domain/schedule.dart' as d;
import 'package:queue_domain/ticket_status.dart' as d;
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'core.dart';
import 'db_guards.dart';

/// One branch's day, loaded inside a transaction (normally after
/// [lockBranch]). Ticket writes go through [save] / [insert] so the snapshot
/// stays current for the rules that run after them (auto-assign, messages).
///
/// Ordering, estimates and message rules all come from queue_domain, the
/// same code the demo backend runs (ADR-042).
class BranchCtx {
  BranchCtx._(this.s, this.tx, this.branch, this.business, this.services, this.counters, this.now);

  final Session s;
  final Transaction tx;
  Branch branch;
  final Business business;
  final Map<int, Service> services;
  final Map<int, Counter> counters;
  final DateTime now;

  /// Today's tickets of the branch (every status), by id.
  final Map<int, Ticket> today = {};

  /// service id → recent completed durations (minutes), oldest first.
  final Map<int, List<double>> _durations = {};

  /// counter id → recent actual ÷ expected ratios, oldest first.
  final Map<int, List<double>> _ratios = {};

  final Map<int, AppUser?> _users = {};

  bool changed = false;

  static Future<BranchCtx> load(Session s, Transaction tx, int branchId) async {
    final branch = await Branch.db.findById(s, branchId, transaction: tx);
    if (branch == null) throw fail('NOT_FOUND');
    final business = (await Business.db.findById(s, branch.businessId, transaction: tx))!;
    final ctx = BranchCtx._(
      s,
      tx,
      branch,
      business,
      {for (final x in await Service.db.find(s, where: (t) => t.branchId.equals(branchId), transaction: tx)) x.id!: x},
      {
        for (final x in await Counter.db.find(s, where: (t) => t.branchId.equals(branchId), orderBy: (t) => t.name, transaction: tx))
          x.id!: x,
      },
      serverClock(),
    );
    for (final t in await Ticket.db.find(
      s,
      where: (t) => t.branchId.equals(branchId) & t.serviceDate.equals(ctx.serviceDate),
      transaction: tx,
    )) {
      ctx.today[t.id!] = t;
    }
    // FR-30: rolling averages from the last completed services.
    final done = await Ticket.db.find(
      s,
      where: (t) => t.branchId.equals(branchId) & t.status.equals(d.TicketStatus.completed.wire),
      orderBy: (t) => t.completedAt,
      orderDescending: true,
      limit: 200,
      transaction: tx,
    );
    for (final t in done.reversed) {
      if (t.startedAt == null || t.completedAt == null) continue;
      final minutes = t.completedAt!.difference(t.startedAt!).inSeconds / 60;
      ctx._durations.putIfAbsent(t.serviceId, () => []).add(minutes);
      final svc = ctx.services[t.serviceId];
      if (t.counterId != null && svc != null) {
        ctx._ratios.putIfAbsent(t.counterId!, () => []).add(minutes / svc.avgMinutes);
      }
    }
    return ctx;
  }

  int get branchId => branch.id!;
  DateTime get wallNow => toWall(branch, now);
  DateTime get serviceDate => localDateOf(branch, now);
  d.BranchSchedule get schedule => scheduleOf(branch);
  bool get isOpenNow => schedule.isOpenAt(wallNow);

  Iterable<Ticket> get active => today.values.where((t) => activeStatuses.contains(t.status));

  Iterable<Ticket> waitingFor(int serviceId) =>
      today.values.where((t) => t.serviceId == serviceId && t.status == d.TicketStatus.waiting.wire);

  int openCountersFor(int serviceId) =>
      counters.values.where((c) => c.status == 'open' && c.serviceIds.contains(serviceId)).length;

  Future<AppUser?> userOf(int? id) async {
    if (id == null) return null;
    return _users.putIfAbsent(id, () => null) ?? (_users[id] = await AppUser.db.findById(s, id, transaction: tx));
  }

  Future<String> displayName(Ticket t) async => staffDisplayName(t, await userOf(t.customerId));

  // ------------------------------------------------------------- writes

  Future<Ticket> insert(Ticket t) async {
    final row = await Ticket.db.insertRow(s, t, transaction: tx);
    if (row.serviceDate == serviceDate) today[row.id!] = row;
    changed = true;
    return row;
  }

  /// Saves [after] and its audit row (AGENTS.md rule 8).
  Future<Ticket> save(Ticket before, Ticket after, String action, {int? byUserId}) async {
    final saved = await Ticket.db.updateRow(s, after, transaction: tx);
    if (saved.serviceDate == serviceDate) today[saved.id!] = saved;
    if (before.status != saved.status || action != 'update') {
      await TicketEvent.db.insertRow(
        s,
        TicketEvent(
          businessId: saved.businessId,
          ticketId: saved.id!,
          fromStatus: before.status,
          toStatus: saved.status,
          action: action,
          byUserId: byUserId,
          at: now,
        ),
        transaction: tx,
      );
    }
    changed = true;
    return saved;
  }

  /// Next token number for [date] (UTC midnight), under the branch lock.
  Future<int> nextToken(DateTime date) async {
    final last = await Ticket.db.findFirstRow(
      s,
      where: (t) => t.branchId.equals(branchId) & t.serviceDate.equals(date),
      orderBy: (t) => t.tokenNo,
      orderDescending: true,
      transaction: tx,
    );
    return (last?.tokenNo ?? 0) + 1;
  }

  /// Applies a state-machine action (FLOW.md §1). INVALID_TRANSITION if not
  /// allowed from the current status.
  Future<Ticket> transition(Ticket t, d.TicketAction action, {int? counterId, int? toServiceId, int? byUserId}) async {
    final to = d.nextStatus(d.TicketStatus.fromWire(t.status), action);
    if (to == null) throw fail('INVALID_TRANSITION', '${t.status} -/-> ${action.wire}');
    final after = switch (action) {
      d.TicketAction.call => t.copyWith(status: to.wire, counterId: counterId, calledAt: now),
      d.TicketAction.recall => t.copyWith(calledAt: now),
      d.TicketAction.start => t.copyWith(status: to.wire, startedAt: now),
      // Manual mode keeps the place (Q-2). Auto mode sends the ticket to the
      // back, or the free counter would get it again at once (ADR-033).
      d.TicketAction.skip => t.copyWith(
          status: to.wire,
          counterId: null,
          calledAt: null,
          queueEnteredAt: branch.assignmentMode == 'auto' ? _backOfLine(t) : t.queueEnteredAt,
        ),
      d.TicketAction.noShow => t.copyWith(status: to.wire),
      d.TicketAction.complete => t.copyWith(status: to.wire, completedAt: now),
      d.TicketAction.transfer => t.copyWith(
          status: to.wire,
          serviceId: toServiceId,
          // Keep the chosen counter only if it offers the new service, or no
          // counter could ever call this ticket.
          preferredCounterId:
              counters[t.preferredCounterId]?.serviceIds.contains(toServiceId) == true ? t.preferredCounterId : null,
          counterId: null,
          calledAt: null,
          startedAt: null,
          queueEnteredAt: now,
        ),
      d.TicketAction.cancel => t.copyWith(status: to.wire, cancelledAt: now),
      // An appointment checking in early keeps its slot time as its place.
      d.TicketAction.checkIn => t.copyWith(
          status: to.wire,
          checkedInAt: now,
          queueEnteredAt: t.queueEnteredAt ?? t.slotTime ?? now,
        ),
    };
    return save(t, after, action.wire, byUserId: byUserId);
  }

  DateTime _backOfLine(Ticket t) {
    var latest = now;
    for (final x in waitingFor(t.serviceId)) {
      final e = x.queueEnteredAt;
      if (x.id != t.id && e != null && !e.isBefore(latest)) latest = e.add(const Duration(microseconds: 1));
    }
    return latest;
  }

  // ---------------------------------------------------------- calling

  bool isBusy(int counterId) => today.values.any((t) =>
      t.counterId == counterId &&
      (t.status == d.TicketStatus.called.wire || t.status == d.TicketStatus.inService.wire));

  Ticket? nextFor(Counter c) {
    final candidates = active.map(toDomain).where((t) =>
        !d.isHeld(t, now) &&
        d.isCallCandidate(t,
            serviceIds: {for (final id in c.serviceIds) '$id'},
            requireCheckIn: branch.requireCheckIn,
            counterId: '${c.id}'));
    if (candidates.isEmpty) return null;
    return today[int.parse(d.sortForCall(candidates, now).first.id)];
  }

  /// FR-29 auto mode: every open, idle counter gets its next customer.
  Future<void> autoAssign() async {
    if (branch.assignmentMode != 'auto') return;
    for (final c in counters.values.where((c) => c.status == 'open')) {
      if (isBusy(c.id!)) continue;
      final next = nextFor(c);
      if (next != null) await transition(next, d.TicketAction.call, counterId: c.id);
    }
  }

  // -------------------------------------------------------- estimates

  double avgMinutes(Service svc) => d.averageServiceMinutes(_durations[svc.id] ?? const [], svc.avgMinutes);

  Duration durationOf(String serviceId) {
    final svc = services[int.parse(serviceId)];
    return Duration(seconds: ((svc == null ? 10 : avgMinutes(svc)) * 60).round());
  }

  List<d.EtaCounter> etaCounters() => [
        for (final c in counters.values.where((c) => c.status == 'open'))
          () {
            final speed = d.counterSpeed(_ratios[c.id] ?? const []);
            final current = today.values
                .where((t) =>
                    t.counterId == c.id &&
                    (t.status == d.TicketStatus.called.wire || t.status == d.TicketStatus.inService.wire))
                .firstOrNull;
            var busy = Duration.zero;
            if (current != null) {
              final full = Duration(seconds: (durationOf('${current.serviceId}').inSeconds * speed).round());
              final elapsed = current.startedAt == null ? Duration.zero : now.difference(current.startedAt!);
              busy = full > elapsed ? full - elapsed : Duration.zero;
            }
            return d.EtaCounter(
                id: '${c.id}', serviceIds: {for (final id in c.serviceIds) '$id'}, busyFor: busy, speed: speed);
          }(),
      ];

  /// Callable waiting tickets, in call order.
  List<d.Ticket> callableLine() => d.sortForCall(
        today.values
            .where((t) =>
                t.status == d.TicketStatus.waiting.wire && (!branch.requireCheckIn || t.checkedInAt != null))
            .map(toDomain),
        now,
      );

  /// Simulated wait for an existing ticket (null: no open counter for it).
  d.WaitEstimate? etaFor(Ticket t) {
    final line = callableLine();
    final i = line.indexWhere((x) => x.id == '${t.id}');
    final ahead = i < 0 ? line : line.sublist(0, i);
    final w = d.simulateWait(
      counters: etaCounters(),
      lineAhead: [for (final x in ahead) d.EtaTicket(serviceId: x.serviceId, preferredCounterId: x.preferredCounterId)],
      target: d.EtaTicket(serviceId: '${t.serviceId}', preferredCounterId: t.preferredCounterId?.toString()),
      durationOf: durationOf,
    );
    return w == null ? null : d.estimateFrom(w).atLeast(d.holdMinutesLeft(toDomain(t), now));
  }

  /// Simulated wait for someone joining now.
  d.WaitEstimate? etaJoinNow(int serviceId, {int? preferredCounterId}) {
    final w = d.simulateWait(
      counters: etaCounters(),
      lineAhead: [
        for (final x in callableLine()) d.EtaTicket(serviceId: x.serviceId, preferredCounterId: x.preferredCounterId),
      ],
      target: d.EtaTicket(serviceId: '$serviceId', preferredCounterId: preferredCounterId?.toString()),
      durationOf: durationOf,
    );
    return w == null ? null : d.estimateFrom(w);
  }

  /// Join-now estimate, falling back to the simple formula with no counter open.
  d.WaitEstimate joinEstimate(Service svc) =>
      etaJoinNow(svc.id!) ??
      d.estimateWait(
        peopleAhead: waitingFor(svc.id!).length,
        avgMinutes: avgMinutes(svc),
        openCounters: openCountersFor(svc.id!),
      );

  /// Best "join now" wait across services; null when closed or nothing open.
  d.WaitEstimate? shortestWait() {
    if (!isOpenNow) return null;
    d.WaitEstimate? best;
    for (final svc in services.values.where((x) => x.isActive)) {
      final e = etaJoinNow(svc.id!);
      if (e != null && (best == null || e.maxMinutes < best.maxMinutes)) best = e;
    }
    return best;
  }

  int peopleAhead(Ticket t) {
    if (t.status != d.TicketStatus.waiting.wire) return 0;
    final preferred = t.preferredCounterId;
    final line = d.sortForCall(waitingFor(t.serviceId).map(toDomain), now);
    var ahead = 0;
    for (final x in line) {
      if (x.id == '${t.id}') break;
      if (d.isCallCandidate(x,
          serviceIds: {'${t.serviceId}'}, requireCheckIn: branch.requireCheckIn, counterId: preferred?.toString())) {
        ahead++;
      }
    }
    return ahead;
  }

  /// A customer's view of their place (no other customers' data).
  TicketPosition positionOf(Ticket t) {
    final svc = services[t.serviceId];
    final ahead = peopleAhead(t);
    final preferred = t.preferredCounterId == null ? null : counters[t.preferredCounterId];
    final eta = (t.status == d.TicketStatus.waiting.wire ? etaFor(t) : null) ??
        d.estimateWait(
          peopleAhead: ahead,
          avgMinutes: svc == null ? 10 : avgMinutes(svc),
          openCounters: preferred != null ? 1 : openCountersFor(t.serviceId),
        );
    final deadline = d.noShowDeadline(toDomain(t), branch.noShowMinutes);
    return TicketPosition(
      ticket: forClient(t),
      peopleAhead: ahead,
      estimateMinMinutes: eta.minMinutes,
      estimateMaxMinutes: eta.maxMinutes,
      serviceName: svc?.name,
      counterName: t.counterId == null ? null : counters[t.counterId]?.name,
      requiresCheckIn: branch.requireCheckIn &&
          t.checkedInAt == null &&
          activeStatuses.contains(t.status) &&
          t.serviceDate == serviceDate,
      noShowDeadline: deadline,
      triageEnabled: hasModule(business, d.BusinessModule.triage),
      preferredCounterName: preferred?.name,
    );
  }

  // -------------------------------------------------------- timed jobs

  /// FR-16 no-shows, FR-14 appointment activation and check-in no-shows,
  /// and holds that ran out. Run by the minutely job and before staff reads.
  Future<void> sweep() async {
    for (final t in today.values.toList()) {
      final dt = toDomain(t);
      if (d.isOverdueNoShow(dt, branch.noShowMinutes, now)) {
        await transition(t, d.TicketAction.noShow);
        continue;
      }
      final slot = t.slotTime;
      if (t.kind != 'appointment' || slot == null) continue;
      if (t.status == d.TicketStatus.booked.wire && !now.isBefore(slot.subtract(_activationLead))) {
        await save(
          t,
          t.copyWith(
            status: d.TicketStatus.waiting.wire,
            queueEnteredAt: slot,
            checkedInAt: branch.requireCheckIn ? null : now,
          ),
          'activate',
        );
      } else if (t.status == d.TicketStatus.waiting.wire &&
          branch.requireCheckIn &&
          t.checkedInAt == null &&
          !now.isBefore(slot.add(Duration(minutes: branch.noShowMinutes)))) {
        await transition(t, d.TicketAction.noShow);
      }
    }
    // A hold that just ran out makes the ticket callable again.
    for (final t in today.values) {
      final h = t.heldUntil;
      if (h != null && t.status == d.TicketStatus.waiting.wire && !h.isAfter(now) && now.difference(h) < _jobPeriod * 2) {
        changed = true;
      }
    }
  }

  static const _activationLead = Duration(minutes: 30);
  static const _jobPeriod = Duration(seconds: 30);

  /// After any queue change: auto-assign, then decide messages (FR-27).
  Future<void> settle() async {
    await autoAssign();
    await _notifySweep();
  }

  /// Looks at each active ticket and queues what messagesDue says.
  Future<void> _notifySweep() async {
    final channel = d.NotifyChannel.values.where((c) => c.name == branch.notifyChannel).firstOrNull ?? d.NotifyChannel.off;
    for (final t in active.toList()) {
      final status = d.TicketStatus.fromWire(t.status);
      final sent = {
        for (final w in t.sentMessageTypes ?? const <String>[]) ?d.MessageType.values.where((m) => m.wire == w).firstOrNull,
      };
      final waiting = status == d.TicketStatus.waiting;
      final ahead = waiting ? peopleAhead(t) : 0;
      final pos = waiting ? (etaFor(t) ?? const d.WaitEstimate(0, 0)) : null;
      final joinedAt = t.queueEnteredAt, promised = t.etaMaxAtJoin;
      final delayed = pos != null &&
          joinedAt != null &&
          promised != null &&
          d.isDelayed(joinedAt: joinedAt, promisedMaxMinutes: promised, now: now, current: pos);
      final due = d.messagesDue(
        status: status,
        peopleAhead: ahead,
        nearTurnAt: branch.nearTurnAt,
        alreadySent: sent,
        aheadWhenConfirmed: t.aheadWhenConfirmed,
        delayed: delayed,
      );
      if (due.isEmpty) continue;
      final phone = t.customerId != null ? (await userOf(t.customerId))?.phone : t.walkInPhone;
      final via = d.channelFor(hasApp: t.customerId != null, phone: phone, branchChannel: channel);
      // Remember even when not sent, so turning WhatsApp on later doesn't
      // send stale "confirmed" messages to people already in line.
      final after = t.copyWith(
        sentMessageTypes: [for (final m in {...sent, ...due}) m.wire],
        aheadWhenConfirmed: due.contains(d.MessageType.confirmed) && waiting ? ahead : t.aheadWhenConfirmed,
      );
      await Ticket.db.updateRow(s, after, transaction: tx);
      today[t.id!] = after;
      if (via == null) continue;
      for (final type in due) {
        await OutboundMessage.db.insertRow(
          s,
          OutboundMessage(
            businessId: t.businessId,
            branchId: t.branchId,
            ticketId: t.id!,
            tokenNo: t.tokenNo,
            channel: via.wire,
            type: type.wire,
            to: via == d.MessageChannel.push ? null : phone,
            peopleAhead: waiting ? ahead : null,
            counterName: t.counterId == null ? null : counters[t.counterId]?.name,
            estimateMinMinutes: type == d.MessageType.delayed ? pos?.minMinutes : null,
            estimateMaxMinutes: type == d.MessageType.delayed ? pos?.maxMinutes : null,
            // No provider yet (ADR-037): logged as sent, nothing leaves.
            status: 'sent',
            createdAt: now,
          ),
          transaction: tx,
        );
      }
    }
  }
}

/// Runs [body] on branch [branchId] under its lock, then settles
/// (auto-assign, messages) and announces the change after commit.
Future<T> withBranch<T>(Session s, int branchId, Future<T> Function(BranchCtx ctx) body) async {
  var changed = false;
  final T result;
  try {
    result = await s.db.transaction((tx) async {
      await lockBranch(s, tx, branchId);
      final ctx = await BranchCtx.load(s, tx, branchId);
      final r = await body(ctx);
      if (ctx.changed) await ctx.settle();
      changed = ctx.changed;
      return r;
    });
  } catch (e, st) {
    rethrowAsAppFailure(e, st);
  }
  if (changed) await announce(s, branchId);
  return result;
}

/// Read-only snapshot of a branch (no lock).
Future<T> readBranch<T>(Session s, int branchId, Future<T> Function(BranchCtx ctx) body) =>
    s.db.transaction((tx) async => body(await BranchCtx.load(s, tx, branchId)));

/// The minutely job (no-shows, appointments, holds, "delayed" messages) for
/// every branch with tickets today.
Future<void> runTimedJobs(Session s) async {
  final now = serverClock();
  await RateBucket.db.deleteWhere(s, where: (t) => t.windowStart < now.subtract(const Duration(days: 1)));
  final ids = <int>{
    for (final t in await Ticket.db.find(
      s,
      where: (t) =>
          t.status.inSet(activeStatuses) &
          t.serviceDate.between(now.subtract(const Duration(days: 1)), now.add(const Duration(days: 1))),
    ))
      t.branchId,
  };
  for (final id in ids) {
    var changed = false;
    await s.db.transaction((tx) async {
      await lockBranch(s, tx, id);
      final ctx = await BranchCtx.load(s, tx, id);
      await ctx.sweep();
      changed = ctx.changed;
      // Also when nothing moved: "delayed" depends on the clock.
      await ctx.settle();
    });
    if (changed) await announce(s, id);
  }
}
