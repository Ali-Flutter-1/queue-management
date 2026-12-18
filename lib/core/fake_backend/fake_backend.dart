/// In-memory backend for building UI and tests before ADR-004 is decided.
///
/// It enforces the same rules the real server must (FLOW.md §5): token numbers
/// per branch per day, one active ticket per customer per business, queue
/// limits, state machine, idempotency, tenant checks. It is NOT a reference for
/// how to implement them on a real server (no transactions/locks here: Dart is
/// single-threaded, so each method is atomic by construction).
///
/// Demo logins (any phone works, OTP is always [fakeOtpCode]):
/// - `03000000001` → business_admin at "Fade Barbers"
/// - `03000000002` → business_admin at "City Clinic"
/// - `03000000003` → business_admin at "Green Valley Hospital" (triage + beds)
/// - `03000000009` → platform admin
/// - anything else  → customer (can register a business, or be invited as staff)
library;

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:uuid/uuid.dart';

import '../../features/auth/domain/auth_repository.dart';
import '../../features/beds/domain/bed_repository.dart';
import '../../features/booking/domain/ticket_repository.dart';
import '../../features/business_setup/domain/business_setup_repository.dart';
import '../../features/discovery/domain/discovery_repository.dart';
import '../../features/display/domain/display_repository.dart';
import '../../features/platform_admin/domain/platform_admin_repository.dart';
import '../../features/public_web/domain/public_repository.dart';
import '../../features/reports/domain/reports_repository.dart';
import '../../features/staff_console/domain/staff_queue_repository.dart';
import '../auth/session.dart';
import '../domain/issue_report.dart';
import '../domain/appointments.dart';
import '../domain/bed_status.dart';
import '../domain/entities.dart';
import '../domain/eta.dart';
import '../domain/geo.dart';
import '../domain/hospital.dart';
import '../domain/notifications.dart';
import '../domain/queue_rules.dart';
import '../domain/reports.dart';
import '../domain/roles.dart';
import '../domain/schedule.dart';
import '../domain/ticket_status.dart';
import '../errors/app_failure.dart';
import '../realtime/realtime_client.dart';

const fakeOtpCode = '123456';
const fakeStaffPhone = '03000000001';
const fakeClinicStaffPhone = '03000000002';
const fakeHospitalStaffPhone = '03000000003';
const fakeAdminPhone = '03000000009';

/// With seedHistory, this customer has past visits (profile demo).
const fakeCustomerPhone = '03001234567';
const _demoCustomerId = 'usr-demo-customer';

class FakeBackend
    implements
        AuthRepository,
        DiscoveryRepository,
        TicketRepository,
        StaffQueueRepository,
        BusinessSetupRepository,
        PlatformAdminRepository,
        DisplayRepository,
        ReportsRepository,
        BedRepository,
        PublicRepository,
        RealtimeClient {
  /// [sweepEvery] runs the FR-16 no-show job periodically (the app passes it;
  /// tests leave it null and rely on the lazy sweep before each read).
  ///
  /// [seedHistory] adds 14 past days of finished tickets so reports have data
  /// (the app passes it; most tests don't, to keep numbers predictable).
  FakeBackend({DateTime Function()? clock, bool seed = true, bool seedHistory = false, Duration? sweepEvery})
      : _now = clock ?? DateTime.now {
    if (seed) _seed();
    if (seed && seedHistory) _seedHistory();
    if (sweepEvery != null) _sweepTimer = Timer.periodic(sweepEvery, (_) => sweepNoShows());
  }

  Timer? _sweepTimer;
  final _random = Random.secure();

  /// (branchId, yyyy-mm-dd) → today's check-in code (ADR-024).
  final Map<(String, String), String> _checkInCodes = {};
  final Map<String, String> _displayTokens = {};

  /// ticketId → secret for the no-install ticket page (FR-25).
  final Map<String, String> _guestTokens = {};

  final DateTime Function() _now;
  final _uuid = const Uuid();

  final Map<String, Business> businessRows = {};
  final Map<String, Branch> branches = {};
  final Map<String, Service> serviceRows = {};
  final Map<String, Counter> counterRows = {};
  final Map<String, Ticket> tickets = {};

  /// Signed-up users by phone. Memberships are NOT stored here; they are
  /// derived from [_staffRows] so invites take effect on next session read.
  final Map<String, Session> _users = {};

  /// `staff_members`, keyed by phone so a person can be invited before signing up.
  final List<_StaffRow> _staffRows = [];
  final Map<String, String> _ownerPhone = {};
  final Map<String, BranchSchedule> _schedules = {};

  /// (branchId, yyyy-mm-dd) → last token number.
  final Map<(String, String), int> _dailyTokens = {};

  /// idempotency key → stored result.
  final Map<String, Object> _idempotency = {};

  /// Completed service durations in minutes, per service.
  final Map<String, List<double>> _durations = {};

  final Map<String, int> _branchVersion = {};
  final _events = StreamController<BranchEvent>.broadcast();

  String? _currentPhone;

  Session? get _session => _currentPhone == null ? null : _sessionFor(_currentPhone!);

  Session _sessionFor(String phone) {
    final base = _users[phone]!;
    return Session(
      userId: base.userId,
      phone: base.phone,
      name: base.name,
      isPlatformAdmin: base.isPlatformAdmin,
      memberships: [
        for (final r in _staffRows)
          if (r.phone == phone)
            Membership(
              businessId: r.businessId,
              branchId: r.branchId,
              role: r.role,
              canManageBeds: r.canManageBeds,
            ),
      ],
    );
  }

  // ---------------------------------------------------------------- seed data

  static const demoBusinessId = 'biz-fade';
  static const demoBranchId = 'br-fade-main';
  static const clinicBusinessId = 'biz-city-clinic';
  static const clinicBranchId = 'br-city-clinic';
  static const hospitalBusinessId = 'biz-green-valley';
  static const hospitalBranchId = 'br-green-valley';

  final Map<String, Ward> wards = {};
  final Map<String, Bed> beds = {};
  final Map<String, BedAllocation> allocations = {};
  final Map<String, BedWaitlistEntry> waitlist = {};

  /// bedId → ticketId the RESERVED bed is held for.
  final Map<String, String> _reservedFor = {};

  void _seed() {
    businessRows[demoBusinessId] = const Business(
      id: demoBusinessId,
      slug: 'fade-barbers',
      name: 'Fade Barbers',
      type: BusinessType.barber,
      status: BusinessStatus.approved,
      modules: {BusinessModule.queue, BusinessModule.appointments},
    );
    branches[demoBranchId] = const Branch(
      id: demoBranchId,
      businessId: demoBusinessId,
      name: 'Gulberg',
      address: 'Main Boulevard, Gulberg, Lahore',
      lat: 31.5204,
      lng: 74.3587,
      // Demo: walk-ins and web guests with a phone get WhatsApp (FR-27).
      notifyChannel: NotifyChannel.whatsapp,
    );
    serviceRows['svc-haircut'] = const Service(
      id: 'svc-haircut',
      businessId: demoBusinessId,
      branchId: demoBranchId,
      name: 'Haircut',
      avgMinutes: 20,
      price: 800,
      maxQueue: 30,
      allowsAppointments: true,
      slotMinutes: 30,
    );
    serviceRows['svc-beard'] = const Service(
      id: 'svc-beard',
      businessId: demoBusinessId,
      branchId: demoBranchId,
      name: 'Beard trim',
      avgMinutes: 10,
      price: 400,
    );
    counterRows['ctr-1'] = const Counter(
      id: 'ctr-1',
      businessId: demoBusinessId,
      branchId: demoBranchId,
      name: 'Chair 1',
      serviceIds: {'svc-haircut', 'svc-beard'},
      status: CounterStatus.open,
    );
    counterRows['ctr-2'] = const Counter(
      id: 'ctr-2',
      businessId: demoBusinessId,
      branchId: demoBranchId,
      name: 'Chair 2',
      serviceIds: {'svc-haircut'},
    );

    businessRows[clinicBusinessId] = const Business(
      id: clinicBusinessId,
      slug: 'city-clinic',
      name: 'City Clinic',
      type: BusinessType.clinic,
      status: BusinessStatus.approved,
      modules: {BusinessModule.queue, BusinessModule.appointments},
    );
    branches[clinicBranchId] = const Branch(
      id: clinicBranchId,
      businessId: clinicBusinessId,
      name: 'Model Town',
      address: 'Link Road, Model Town, Lahore',
      lat: 31.4835,
      lng: 74.3240,
    );
    serviceRows['svc-opd'] = const Service(
      id: 'svc-opd',
      businessId: clinicBusinessId,
      branchId: clinicBranchId,
      name: 'General OPD',
      avgMinutes: 12,
      price: 1500,
      allowsAppointments: true,
      slotMinutes: 15,
      slotCapacity: 2,
    );
    counterRows['ctr-dr-1'] = const Counter(
      id: 'ctr-dr-1',
      businessId: clinicBusinessId,
      branchId: clinicBranchId,
      name: 'Dr. Room 1',
      serviceIds: {'svc-opd'},
      status: CounterStatus.open,
    );

    _users[fakeStaffPhone] =
        const Session(userId: 'usr-staff', phone: fakeStaffPhone, name: 'Ali (owner)');
    _users[fakeClinicStaffPhone] =
        const Session(userId: 'usr-clinic', phone: fakeClinicStaffPhone, name: 'Dr. Ayesha');
    _staffRows
      ..add(const _StaffRow(fakeStaffPhone, demoBusinessId, null, StaffRole.businessAdmin))
      ..add(const _StaffRow(fakeClinicStaffPhone, clinicBusinessId, null, StaffRole.businessAdmin));
    _ownerPhone[demoBusinessId] = fakeStaffPhone;
    _ownerPhone[clinicBusinessId] = fakeClinicStaffPhone;
    // Demo branches are always open so the demo works at any hour.
    _schedules[demoBranchId] = BranchSchedule.alwaysOpen();
    _schedules[clinicBranchId] = BranchSchedule.alwaysOpen();

    _users[fakeAdminPhone] = const Session(
      userId: 'usr-admin',
      phone: fakeAdminPhone,
      name: 'Platform admin',
      isPlatformAdmin: true,
    );

    _seedHospital();

    for (final name in ['Walk-in Bilal', 'Walk-in Sara']) {
      _createTicket(
        branchId: demoBranchId,
        serviceId: 'svc-haircut',
        walkInName: name,
      );
    }
  }

  void _seedHospital() {
    const biz = hospitalBusinessId, br = hospitalBranchId;
    businessRows[biz] = Business(
      id: biz,
      slug: 'green-valley-hospital',
      name: 'Green Valley Hospital',
      type: BusinessType.hospital,
      status: BusinessStatus.approved,
      modules: defaultModulesFor(BusinessType.hospital),
    );
    branches[br] = const Branch(
      id: br,
      businessId: biz,
      name: 'Main Campus',
      address: 'Canal Road, Lahore',
      lat: 31.4697,
      lng: 74.2728,
      noShowMinutes: 15,
    );
    _schedules[br] = BranchSchedule.alwaysOpen();
    serviceRows['svc-er'] =
        const Service(id: 'svc-er', businessId: biz, branchId: br, name: 'Emergency', avgMinutes: 15);
    serviceRows['svc-gp'] = const Service(
        id: 'svc-gp', businessId: biz, branchId: br, name: 'General OPD', avgMinutes: 10,
        allowsAppointments: true, slotMinutes: 15, slotCapacity: 2);
    counterRows['ctr-er-1'] = const Counter(
        id: 'ctr-er-1', businessId: biz, branchId: br, name: 'ER Bay 1', serviceIds: {'svc-er'},
        kind: CounterKind.doctor, status: CounterStatus.open);
    counterRows['ctr-gp-1'] = const Counter(
        id: 'ctr-gp-1', businessId: biz, branchId: br, name: 'OPD Room 1', serviceIds: {'svc-gp'},
        kind: CounterKind.doctor, status: CounterStatus.open);
    _users[fakeHospitalStaffPhone] =
        const Session(userId: 'usr-hospital', phone: fakeHospitalStaffPhone, name: 'Dr. Hamid (admin)');
    _staffRows.add(const _StaffRow(fakeHospitalStaffPhone, biz, null, StaffRole.businessAdmin));
    _ownerPhone[biz] = fakeHospitalStaffPhone;

    wards['ward-gen'] = const Ward(id: 'ward-gen', businessId: biz, branchId: br, name: 'General Ward', type: WardType.general);
    wards['ward-icu'] = const Ward(id: 'ward-icu', businessId: biz, branchId: br, name: 'ICU', type: WardType.icu);
    for (var i = 1; i <= 6; i++) {
      beds['bed-g$i'] = Bed(id: 'bed-g$i', businessId: biz, wardId: 'ward-gen', label: 'G-$i', status: BedStatus.available);
    }
    for (var i = 1; i <= 3; i++) {
      beds['bed-icu$i'] =
          Bed(id: 'bed-icu$i', businessId: biz, wardId: 'ward-icu', label: 'ICU-$i', status: BedStatus.available);
    }
    beds['bed-g5'] = beds['bed-g5']!.copyWith(status: BedStatus.cleaning);
    beds['bed-icu3'] = beds['bed-icu3']!.copyWith(status: BedStatus.maintenance);

    // One admitted patient (seen in ER earlier today) in G-2.
    final now = _now();
    final today = _today();
    final admitted = Ticket(
      id: 'tkt-nadia',
      businessId: biz,
      branchId: br,
      serviceId: 'svc-er',
      walkInName: 'Nadia S.',
      kind: TicketKind.queue,
      serviceDate: today,
      tokenNo: _nextToken(br, today),
      status: TicketStatus.completed,
      priority: 2,
      queueEnteredAt: now.subtract(const Duration(hours: 3)),
      checkedInAt: now.subtract(const Duration(hours: 3)),
      calledAt: now.subtract(const Duration(hours: 2, minutes: 50)),
      startedAt: now.subtract(const Duration(hours: 2, minutes: 50)),
      completedAt: now.subtract(const Duration(hours: 2, minutes: 20)),
    );
    tickets[admitted.id] = admitted;
    allocations['alloc-nadia'] = BedAllocation(
      id: 'alloc-nadia', bedId: 'bed-g2', ticketId: admitted.id,
      startedAt: now.subtract(const Duration(hours: 2)), assignedBy: 'usr-hospital');
    beds['bed-g2'] = beds['bed-g2']!.copyWith(status: BedStatus.occupied);

    // One patient waiting in the ER.
    final waiting = _createTicket(branchId: br, serviceId: 'svc-er', walkInName: 'Imran K.');
    tickets[waiting.id] = waiting.copyWith(priority: 2);
  }

  /// Deterministic past tickets for the two demo branches. Does not feed the
  /// live rolling average, so today's estimates are unaffected.
  void _seedHistory() {
    _users[fakeCustomerPhone] = const Session(userId: _demoCustomerId, phone: fakeCustomerPhone);
    final rnd = Random(7);
    // Relative weights per hour: busier late morning and early evening.
    const weights = [0, 0, 0, 0, 0, 0, 0, 0, 1, 3, 5, 7, 8, 6, 4, 4, 5, 7, 8, 6, 3, 1, 0, 0];
    final weighted = [for (var h = 0; h < 24; h++) for (var i = 0; i < weights[h]; i++) h];
    final today = _today();
    var n = 0;
    for (final (branchId, serviceIds) in [
      (demoBranchId, ['svc-haircut', 'svc-haircut', 'svc-beard']),
      (clinicBranchId, ['svc-opd']),
    ]) {
      final branch = branches[branchId]!;
      for (var back = 14; back >= 1; back--) {
        final day = DateTime(today.year, today.month, today.day - back);
        final count = 12 + rnd.nextInt(18);
        for (var i = 0; i < count; i++) {
          final serviceId = serviceIds[rnd.nextInt(serviceIds.length)];
          final entered = day.add(Duration(hours: weighted[rnd.nextInt(weighted.length)], minutes: rnd.nextInt(60)));
          final roll = rnd.nextInt(100);
          final kind = roll < 15 ? TicketKind.appointment : TicketKind.queue;
          final isWalkIn = kind == TicketKind.queue && roll < 60;
          final called = entered.add(Duration(minutes: 2 + rnd.nextInt(25)));
          final outcome = rnd.nextInt(100);
          final status = outcome < 84
              ? TicketStatus.completed
              : outcome < 94
                  ? TicketStatus.noShow
                  : TicketStatus.cancelled;
          final started = called.add(Duration(minutes: rnd.nextInt(3)));
          final promised = called.difference(entered).inMinutes * (0.7 + rnd.nextDouble() * 0.6);
          // Beards only on Chair 1; haircuts split; Chair 2 is a bit slower.
          String counterFor(String svc) => branchId == clinicBranchId
              ? 'ctr-dr-1'
              : (svc == 'svc-beard' || i.isEven ? 'ctr-1' : 'ctr-2');
          final t = Ticket(
            id: 'hist-${n++}',
            businessId: branch.businessId,
            branchId: branchId,
            serviceId: serviceId,
            // Every ~20th app ticket belongs to the demo customer.
            customerId: isWalkIn ? null : (n % 20 == 0 ? _demoCustomerId : 'usr-demo-$n'),
            walkInName: isWalkIn ? 'Walk-in' : null,
            kind: kind,
            serviceDate: day,
            tokenNo: _nextToken(branchId, day),
            slotTime: kind == TicketKind.appointment ? entered : null,
            status: status,
            queueEnteredAt: entered,
            checkedInAt: entered,
            calledAt: status == TicketStatus.cancelled ? null : called,
            startedAt: status == TicketStatus.completed ? started : null,
            counterId: status == TicketStatus.cancelled ? null : counterFor(serviceId),
            completedAt: status == TicketStatus.completed
                ? started.add(Duration(
                    minutes: serviceRows[serviceId]!.avgMinutes - 5 + rnd.nextInt(11) +
                        (counterFor(serviceId) == 'ctr-2' ? 4 : 0)))
                : null,
            cancelledAt: status == TicketStatus.cancelled ? entered.add(const Duration(minutes: 5)) : null,
            // What we would have promised: the real wait ±30 %, shown ±20 %.
            etaMinAtJoin: kind == TicketKind.queue ? (promised * 0.8).floor() : null,
            etaMaxAtJoin: kind == TicketKind.queue ? (promised * 1.2).ceil() : null,
          );
          tickets[t.id] = t;
        }
      }
    }
  }

  // --------------------------------------------------------------- helpers

  String _dateKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Branch-local "today". The fake ignores `Branch.timezone` and uses device
  /// local time; the real server must use the branch timezone (ADR-012).
  DateTime _today() {
    final n = _now();
    return DateTime(n.year, n.month, n.day);
  }

  Session _requireSession() =>
      _session ?? (throw const AppFailure(AppErrorCode.forbidden, 'Not signed in'));

  /// Tenant + role check (NFR-5).
  /// Like the server's requireStaffAt: staff limited to one branch may only
  /// act there ([branchId] given for branch-level actions).
  void _requireStaffAt(String businessId, {String? branchId}) {
    final s = _requireSession();
    final m = s.membershipFor(businessId);
    if (m == null || (branchId != null && m.branchId != null && m.branchId != branchId)) {
      throw const AppFailure(AppErrorCode.forbidden);
    }
  }

  void _requireAdminAt(String businessId) {
    final s = _requireSession();
    if (s.membershipFor(businessId)?.role != StaffRole.businessAdmin) {
      throw const AppFailure(AppErrorCode.forbidden);
    }
  }

  void _requirePlatformAdmin() {
    if (!_requireSession().isPlatformAdmin) throw const AppFailure(AppErrorCode.forbidden);
  }

  Branch _branch(String id) =>
      branches[id] ?? (throw const AppFailure(AppErrorCode.notFound, 'Branch not found'));

  BranchSchedule _scheduleOf(String branchId) =>
      _schedules[branchId] ?? BranchSchedule.defaultHours();

  static void _requireText(String? v) {
    if (v == null || v.trim().isEmpty) throw const AppFailure(AppErrorCode.invalidInput);
  }

  T _once<T extends Object>(String key, T Function() run) {
    final stored = _idempotency[key];
    if (stored != null) return stored as T;
    final result = run();
    _idempotency[key] = result;
    return result;
  }

  /// Delivered on a later event-loop turn, like a real network push.
  void _emit(BranchEvent e) => Timer.run(() {
        if (!_events.isClosed) _events.add(e);
      });

  void _emitQueueUpdated(String branchId, String serviceId) {
    final v = _branchVersion[branchId] = (_branchVersion[branchId] ?? 0) + 1;
    _emit(QueueUpdated(branchId, v, serviceId: serviceId));
    _autoAssign(branchId);
    _notifySweep(branchId);
  }

  // ------------------------------------------------------ FR-27 messages

  /// The `notifications` outbox. A real sender (WhatsApp / SMS provider, FCM)
  /// drains it; here messages are marked sent at once.
  @visibleForTesting
  final List<OutboundMessage> outbox = [];
  final Map<String, Set<MessageType>> _sentTypes = {};
  final Map<String, int> _aheadWhenConfirmed = {};

  /// Runs after every queue change: like a server trigger, it looks at each
  /// active ticket of the branch and queues what [messagesDue] says.
  void _notifySweep(String branchId) {
    final branch = branches[branchId];
    if (branch == null) return;
    for (final t in tickets.values.toList()) {
      if (t.branchId != branchId || !t.status.isActive) continue;
      final sent = _sentTypes[t.id] ?? const <MessageType>{};
      final pos = t.status == TicketStatus.waiting ? _positionOf(t) : null;
      final ahead = pos?.peopleAhead ?? 0;
      final joinedAt = t.queueEnteredAt, promised = t.etaMaxAtJoin;
      final delayed = pos != null &&
          joinedAt != null &&
          promised != null &&
          isDelayed(joinedAt: joinedAt, promisedMaxMinutes: promised, now: _now(), current: pos.estimate);
      final due = messagesDue(status: t.status, peopleAhead: ahead, nearTurnAt: branch.nearTurnAt, alreadySent: sent,
          aheadWhenConfirmed: _aheadWhenConfirmed[t.id], delayed: delayed);
      if (due.isEmpty) continue;
      final phone = t.customerId != null ? _phoneOfUser(t.customerId!) : t.walkInPhone;
      final channel = channelFor(hasApp: t.customerId != null, phone: phone, branchChannel: branch.notifyChannel);
      // Remember even when not sent, so turning WhatsApp on later doesn't
      // send stale "confirmed" messages to people already in line.
      _sentTypes[t.id] = {...sent, ...due};
      if (due.contains(MessageType.confirmed) && t.status == TicketStatus.waiting) _aheadWhenConfirmed[t.id] = ahead;
      if (channel == null) continue;
      for (final type in due) {
        outbox.add(OutboundMessage(
          id: _uuid.v4(),
          businessId: t.businessId,
          branchId: branchId,
          ticketId: t.id,
          tokenLabel: t.tokenLabel,
          channel: channel,
          type: type,
          createdAt: _now(),
          to: channel == MessageChannel.push ? null : phone,
          peopleAhead: t.status == TicketStatus.waiting ? ahead : null,
          counterName: t.counterId == null ? null : counterRows[t.counterId]?.name,
          estimate: type == MessageType.delayed ? pos?.estimate : null,
          status: MessageStatus.sent,
        ));
      }
    }
  }

  String? _phoneOfUser(String userId) {
    for (final s in _users.values) {
      if (s.userId == userId) return s.phone;
    }
    return null;
  }

  /// A time that sorts after everyone currently waiting for [t]'s service.
  DateTime _backOfLine(Ticket t, DateTime now) {
    var latest = now;
    for (final x in _todayAt(t.branchId)) {
      final e = x.queueEnteredAt;
      if (x.id != t.id && x.status == TicketStatus.waiting && x.serviceId == t.serviceId && e != null && !e.isBefore(latest)) {
        latest = e.add(const Duration(microseconds: 1));
      }
    }
    return latest;
  }

  bool _assigning = false;

  /// FR-29 auto mode: every open, idle counter gets its next customer
  /// (ADR-033). Runs after any queue change; re-entrancy guarded.
  void _autoAssign(String branchId) {
    final branch = branches[branchId];
    if (_assigning || branch == null || branch.assignmentMode != AssignmentMode.auto) return;
    _assigning = true;
    try {
      final counters = counterRows.values
          .where((c) => c.branchId == branchId && c.status == CounterStatus.open)
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
      for (final c in counters) {
        if (_isBusy(c.id)) continue;
        final next = _nextFor(c);
        if (next != null) _callTo(c, next);
      }
    } finally {
      _assigning = false;
    }
  }

  bool _isBusy(String counterId) => tickets.values.any((t) =>
      t.counterId == counterId && (t.status == TicketStatus.called || t.status == TicketStatus.inService));

  Ticket? _nextFor(Counter c) {
    final branch = branches[c.branchId]!;
    final now = _now();
    final candidates = _todayAt(c.branchId).where((t) =>
        !isHeld(t, now) &&
        isCallCandidate(t, serviceIds: c.serviceIds, requireCheckIn: branch.requireCheckIn, counterId: c.id));
    return candidates.isEmpty ? null : sortForCall(candidates, _now()).first;
  }

  Ticket _callTo(Counter c, Ticket t) {
    final called = _transition(t, TicketAction.call, counterId: c.id);
    _emit(TicketCalled(
      c.branchId,
      _branchVersion[c.branchId]!,
      ticketId: called.id,
      tokenLabel: called.tokenLabel,
      counterName: c.name,
    ));
    return tickets[called.id]!;
  }

  Ticket _ticket(String id) =>
      tickets[id] ?? (throw const AppFailure(AppErrorCode.notFound, 'Ticket not found'));

  Counter _counter(String id) =>
      counterRows[id] ?? (throw const AppFailure(AppErrorCode.notFound, 'Counter not found'));

  Iterable<Ticket> _todayAt(String branchId) {
    final today = _today();
    return tickets.values.where((t) => t.branchId == branchId && t.serviceDate == today);
  }

  int _openCounters(String branchId, String serviceId) => counterRows.values
      .where((c) =>
          c.branchId == branchId &&
          c.status == CounterStatus.open &&
          c.serviceIds.contains(serviceId))
      .length;

  double _avgMinutes(Service service) =>
      averageServiceMinutes(_durations[service.id] ?? const [], service.avgMinutes);

  int _waitingFor(String branchId, String serviceId) => _todayAt(branchId)
      .where((t) => t.serviceId == serviceId && t.status == TicketStatus.waiting)
      .length;

  String _displayName(Ticket t) {
    if (t.walkInName != null) return t.walkInName!;
    for (final s in _users.values) {
      if (s.userId == t.customerId) {
        return s.name ?? '${s.phone.substring(0, 4)}•••${s.phone.substring(s.phone.length - 2)}';
      }
    }
    return t.customerId ?? '';
  }

  // ------------------------------------------------------ FR-30 estimates

  /// Recent actual ÷ expected durations at a counter (last 20 completed).
  double _counterSpeedOf(String counterId) {
    final done = tickets.values
        .where((t) =>
            t.counterId == counterId &&
            t.status == TicketStatus.completed &&
            t.startedAt != null &&
            t.completedAt != null)
        .toList()
      ..sort((a, b) => a.completedAt!.compareTo(b.completedAt!));
    return counterSpeed([
      for (final t in done)
        if (serviceRows[t.serviceId] case final svc?)
          t.completedAt!.difference(t.startedAt!).inSeconds / 60 / svc.avgMinutes,
    ]);
  }

  List<EtaCounter> _etaCounters(String branchId) {
    final now = _now();
    return [
      for (final c in counterRows.values)
        if (c.branchId == branchId && c.status == CounterStatus.open)
          () {
            final speed = _counterSpeedOf(c.id);
            final current = tickets.values
                .where((t) =>
                    t.counterId == c.id && (t.status == TicketStatus.called || t.status == TicketStatus.inService))
                .firstOrNull;
            var busy = Duration.zero;
            if (current != null) {
              final svc = serviceRows[current.serviceId]!;
              final full = Duration(seconds: (_avgMinutes(svc) * 60 * speed).round());
              final elapsed = current.startedAt == null ? Duration.zero : now.difference(current.startedAt!);
              busy = full > elapsed ? full - elapsed : Duration.zero;
            }
            return EtaCounter(id: c.id, serviceIds: c.serviceIds, busyFor: busy, speed: speed);
          }(),
    ];
  }

  /// Callable waiting tickets of the branch, in call order.
  List<Ticket> _callableLine(String branchId) {
    final branch = branches[branchId]!;
    return sortForCall(
      _todayAt(branchId).where((t) =>
          t.status == TicketStatus.waiting && (!branch.requireCheckIn || t.checkedInAt != null)),
      _now(),
    );
  }

  Duration _durationOf(String serviceId) =>
      Duration(seconds: (_avgMinutes(serviceRows[serviceId]!) * 60).round());

  /// Simulated wait for an existing ticket (null: no open counter for it).
  WaitEstimate? _etaFor(Ticket t) {
    final line = _callableLine(t.branchId);
    final i = line.indexWhere((x) => x.id == t.id);
    final ahead = i < 0 ? line : line.sublist(0, i);
    final w = simulateWait(
      counters: _etaCounters(t.branchId),
      lineAhead: [for (final x in ahead) EtaTicket(serviceId: x.serviceId, preferredCounterId: x.preferredCounterId)],
      target: EtaTicket(serviceId: t.serviceId, preferredCounterId: t.preferredCounterId),
      durationOf: _durationOf,
    );
    return w == null ? null : estimateFrom(w).atLeast(holdMinutesLeft(t, _now()));
  }

  /// Simulated wait for someone joining now.
  WaitEstimate? _etaJoinNow(String branchId, String serviceId, {String? preferredCounterId}) {
    final w = simulateWait(
      counters: _etaCounters(branchId),
      lineAhead: [
        for (final x in _callableLine(branchId))
          EtaTicket(serviceId: x.serviceId, preferredCounterId: x.preferredCounterId),
      ],
      target: EtaTicket(serviceId: serviceId, preferredCounterId: preferredCounterId),
      durationOf: _durationOf,
    );
    return w == null ? null : estimateFrom(w);
  }

  Ticket _createTicket({
    required String branchId,
    required String serviceId,
    String? customerId,
    String? walkInName,
    String? walkInPhone,
    TicketSource? source,
    String? preferredCounterId,
    bool enforceHours = false,
  }) {
    final branch = branches[branchId] ??
        (throw const AppFailure(AppErrorCode.notFound, 'Branch not found'));
    final business = businessRows[branch.businessId]!;
    if (business.status != BusinessStatus.approved) {
      throw const AppFailure(AppErrorCode.businessNotApproved);
    }
    // FR-5: customers can only join while open. Staff may still add walk-ins.
    if (enforceHours && !_scheduleOf(branchId).isOpenAt(_now())) {
      throw const AppFailure(AppErrorCode.branchClosed);
    }
    final service = serviceRows[serviceId];
    if (service == null || service.branchId != branchId || !service.isActive) {
      throw const AppFailure(AppErrorCode.notFound, 'Service not found');
    }
    if (preferredCounterId != null) {
      final pc = counterRows[preferredCounterId];
      if (pc == null || pc.branchId != branchId || !pc.serviceIds.contains(serviceId)) {
        throw const AppFailure(AppErrorCode.invalidInput, 'Counter does not offer this service');
      }
      // Customers may choose only when the branch allows it; staff always may.
      if (source != TicketSource.staff && !branch.customerChoosesStaff) {
        throw const AppFailure(AppErrorCode.invalidInput, 'Choosing staff is off');
      }
    }
    if (customerId != null) _checkCustomerLimits(customerId, business.id);
    // Web guests are limited by phone when they give one (ADR-032).
    if (source == TicketSource.web && walkInPhone != null) _checkPhoneLimits(walkInPhone, business.id);
    // FR-12: max queue size per service.
    final waiting = _waitingFor(branchId, serviceId);
    if (service.maxQueue != null && waiting >= service.maxQueue!) {
      throw const AppFailure(AppErrorCode.queueFull);
    }

    final today = _today();
    final token = _nextToken(branchId, today);
    final now = _now();
    final ticket = Ticket(
      id: _uuid.v4(),
      businessId: business.id,
      branchId: branchId,
      serviceId: serviceId,
      customerId: customerId,
      walkInName: walkInName,
      walkInPhone: walkInPhone,
      source: source,
      preferredCounterId: preferredCounterId,
      kind: TicketKind.queue,
      serviceDate: today,
      tokenNo: token,
      status: TicketStatus.waiting,
      queueEnteredAt: now,
      checkedInAt: branch.requireCheckIn ? null : now,
    );
    tickets[ticket.id] = ticket;
    // Q-14: remember what we promised, to measure accuracy later.
    final eta = _etaFor(ticket);
    final stored = tickets[ticket.id] = eta == null
        ? ticket
        : ticket.copyWith(etaMinAtJoin: eta.minMinutes, etaMaxAtJoin: eta.maxMinutes);
    _emitQueueUpdated(branchId, serviceId);
    return stored;
  }

  /// FR-12 (one active ticket per business) and FLOW §7 (repeat no-shows).
  void _checkCustomerLimits(String customerId, String businessId, {String? exceptTicketId}) {
    if (recentNoShows(tickets.values, customerId, businessId, _now()) >= noShowLimit) {
      throw const AppFailure(AppErrorCode.tooManyNoShows);
    }
    if (tickets.values.any((t) =>
        t.id != exceptTicketId &&
        t.customerId == customerId &&
        t.businessId == businessId &&
        t.status.isActive)) {
      throw const AppFailure(AppErrorCode.alreadyHasActiveTicket);
    }
  }

  void _checkPhoneLimits(String phone, String businessId) {
    final mine = tickets.values.where((t) => t.walkInPhone == phone && t.businessId == businessId);
    final now = _now();
    final noShows = mine
        .where((t) =>
            t.status == TicketStatus.noShow && (t.calledAt ?? t.serviceDate).isAfter(now.subtract(noShowWindow)))
        .length;
    if (noShows >= noShowLimit) throw const AppFailure(AppErrorCode.tooManyNoShows);
    if (mine.any((t) => t.status.isActive)) throw const AppFailure(AppErrorCode.alreadyHasActiveTicket);
  }

  static String? _normalizePhone(String? phone) {
    if (phone == null) return null;
    final p = phone.replaceAll(RegExp(r'[\s-]'), '');
    if (p.isEmpty) return null;
    if (!RegExp(r'^\+?\d{10,13}$').hasMatch(p)) throw const AppFailure(AppErrorCode.invalidInput);
    return p;
  }

  String _uniqueSlug(String base) {
    var candidate = base;
    var i = 2;
    while (businessRows.values.any((b) => b.slug == candidate)) {
      candidate = '$base-${i++}';
    }
    return candidate;
  }

  int _nextToken(String branchId, DateTime date) {
    final key = (branchId, _dateKey(date));
    return _dailyTokens[key] = (_dailyTokens[key] ?? 0) + 1;
  }

  /// Validates an appointment slot and returns the service (FR-14).
  Service _requireBookable(String branchId, String serviceId, DateTime slotStart, {String? exceptTicketId}) {
    final branch = _branch(branchId);
    final business = businessRows[branch.businessId]!;
    if (business.status != BusinessStatus.approved) {
      throw const AppFailure(AppErrorCode.businessNotApproved);
    }
    final service = serviceRows[serviceId];
    if (service == null ||
        service.branchId != branchId ||
        !service.isActive ||
        !service.allowsAppointments ||
        !business.has(BusinessModule.appointments)) {
      throw const AppFailure(AppErrorCode.notFound, 'Service not bookable');
    }
    final starts = slotStarts(
      schedule: _scheduleOf(branchId),
      date: slotStart,
      slotMinutes: slotLengthOf(service),
      now: _now(),
    );
    if (!starts.contains(slotStart) ||
        _bookedAt(serviceId, slotStart, exceptTicketId: exceptTicketId) >= service.slotCapacity) {
      throw const AppFailure(AppErrorCode.slotUnavailable);
    }
    return service;
  }

  int _bookedAt(String serviceId, DateTime start, {String? exceptTicketId}) => tickets.values
      .where((t) =>
          t.id != exceptTicketId &&
          t.serviceId == serviceId &&
          t.kind == TicketKind.appointment &&
          t.slotTime == start &&
          t.status.isActive)
      .length;

  Ticket _transition(Ticket t, TicketAction action, {String? counterId, String? toServiceId}) {
    final to = nextStatus(t.status, action) ??
        (throw AppFailure(AppErrorCode.invalidTransition, '${t.status.wire} -/-> ${action.wire}'));
    final now = _now();
    final updated = switch (action) {
      TicketAction.call => t.copyWith(status: to, counterId: () => counterId, calledAt: () => now),
      TicketAction.recall => t.copyWith(calledAt: () => now),
      TicketAction.start => t.copyWith(status: to, startedAt: () => now),
      // Q-2 default: skipped ticket keeps its original place in line.
      // Manual mode keeps the place (Q-2). Auto mode sends the ticket to the
      // back, or the free counter would get it again at once (ADR-033).
      TicketAction.skip => t.copyWith(
          status: to,
          counterId: () => null,
          calledAt: () => null,
          queueEnteredAt: branches[t.branchId]?.assignmentMode == AssignmentMode.auto ? () => _backOfLine(t, now) : null,
        ),
      TicketAction.noShow => t.copyWith(status: to),
      TicketAction.complete => t.copyWith(status: to, completedAt: () => now),
      TicketAction.transfer => t.copyWith(
          status: to,
          serviceId: toServiceId,
          // Keep the chosen counter only if it offers the new service.
          preferredCounterId: counterRows[t.preferredCounterId]?.serviceIds.contains(toServiceId) == true
              ? null
              : () => null,
          counterId: () => null,
          calledAt: () => null,
          startedAt: () => null,
          queueEnteredAt: () => now,
        ),
      TicketAction.cancel => t.copyWith(status: to, cancelledAt: () => now),
      // An appointment checking in early keeps its slot time as its place.
      TicketAction.checkIn => t.copyWith(
          status: to,
          checkedInAt: () => now,
          queueEnteredAt: () => t.queueEnteredAt ?? t.slotTime ?? now,
        ),
    };
    tickets[t.id] = updated;
    if (action == TicketAction.complete && t.startedAt != null) {
      _durations
          .putIfAbsent(t.serviceId, () => [])
          .add(now.difference(t.startedAt!).inSeconds / 60);
    }
    _emitQueueUpdated(t.branchId, updated.serviceId);
    return updated;
  }

  /// FR-16 job: CALLED tickets older than the branch's no-show limit become
  /// NO_SHOW. Real server: a scheduled job every minute.
  ///
  /// Also (FR-14, ADR-027): a BOOKED appointment joins the line
  /// [appointmentActivationLead] before its slot; at a check-in branch, an
  /// appointment not checked in by slot + no-show minutes becomes NO_SHOW.
  void sweepNoShows() {
    final now = _now();
    for (final t in tickets.values.toList()) {
      final branch = branches[t.branchId];
      if (branch == null) continue;
      if (isOverdueNoShow(t, branch.noShowMinutes, now)) {
        _transition(t, TicketAction.noShow);
        continue;
      }
      final slot = t.slotTime;
      if (t.kind != TicketKind.appointment || slot == null) continue;
      if (t.status == TicketStatus.booked && !now.isBefore(slot.subtract(appointmentActivationLead))) {
        tickets[t.id] = t.copyWith(
          status: TicketStatus.waiting,
          queueEnteredAt: () => slot,
          checkedInAt: () => branch.requireCheckIn ? null : now,
        );
        _emitQueueUpdated(t.branchId, t.serviceId);
      } else if (t.status == TicketStatus.waiting &&
          branch.requireCheckIn &&
          t.checkedInAt == null &&
          !now.isBefore(slot.add(Duration(minutes: branch.noShowMinutes)))) {
        _transition(t, TicketAction.noShow);
      }
    }
    // Holds that ran out: the ticket is callable again, so boards, ETAs and
    // auto-assign must refresh (the real server does this in the same job).
    for (final t in tickets.values.toList()) {
      if (t.heldUntil != null && !isHeld(t, now) && t.status == TicketStatus.waiting && _releasedHolds.add(t.id)) {
        _emitQueueUpdated(t.branchId, t.serviceId);
      }
    }
    // FR-27 "delayed" depends on the clock, not only on queue changes; the
    // real server runs this from the same minutely job (ADR-037).
    for (final id in {for (final t in tickets.values) if (t.status == TicketStatus.waiting) t.branchId}) {
      _notifySweep(id);
    }
  }

  static const _codeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I

  String _randomCode(int length) =>
      List.generate(length, (_) => _codeAlphabet[_random.nextInt(_codeAlphabet.length)]).join();

  /// Today's check-in code for a branch. Rotates daily.
  @visibleForTesting
  String checkInCodeFor(String branchId) =>
      _checkInCodes.putIfAbsent((branchId, _dateKey(_today())), () => _randomCode(6));

  /// Runs [body] signed in as [phone], then restores the previous session.
  /// Lets a test act as staff while a customer screen is open.
  @visibleForTesting
  Future<T> actAs<T>(String phone, Future<T> Function() body) async {
    final previous = _currentPhone;
    await verifyOtp(phone, fakeOtpCode);
    try {
      return await body();
    } finally {
      _currentPhone = previous;
    }
  }

  // ------------------------------------------------------------------- auth

  @override
  Future<void> requestOtp(String phone) async {}

  @override
  Future<Session> verifyOtp(String phone, String code) async {
    if (code != fakeOtpCode) throw const AppFailure(AppErrorCode.invalidOtp);
    _users.putIfAbsent(phone, () => Session(userId: 'usr-${_uuid.v4()}', phone: phone));
    _currentPhone = phone;
    return _session!;
  }

  /// Rebuilt on every call, so new memberships (invite, registration) show up.
  @override
  Future<Session?> currentSession() async => _session;

  @override
  Future<void> signOut() async => _currentPhone = null;

  // -------------------------------------------------------------- discovery

  @override
  Future<List<BranchSummary>> search({
    String? query,
    BusinessType? category,
    double? lat,
    double? lng,
  }) async {
    final q = query?.trim().toLowerCase() ?? '';
    return [
      for (final br in branches.values)
        if (businessRows[br.businessId] case final biz?)
          if (biz.status == BusinessStatus.approved &&
              biz.listedInDiscovery &&
              (category == null || biz.type == category) &&
              (q.isEmpty || biz.name.toLowerCase().contains(q) || br.name.toLowerCase().contains(q)))
            _summaryOf(biz, br, lat, lng),
    ];
  }

  BranchSummary _summaryOf(Business biz, Branch br, double? lat, double? lng) => BranchSummary(
        business: biz,
        branch: br,
        waitingCount: _todayAt(br.id).where((t) => t.status == TicketStatus.waiting).length,
        shortestWait: _shortestWait(br.id),
        // FR-28: only when the caller sent a location; never stored.
        distanceKm: lat == null || lng == null || br.lat == null || br.lng == null
            ? null
            : distanceKm(GeoPoint(lat, lng), GeoPoint(br.lat!, br.lng!)),
        openState: openStateAt(_scheduleOf(br.id), _now()),
      );

  /// FR-33: userId → saved branch ids, oldest first.
  final Map<String, List<String>> _saved = {};

  @override
  Future<List<BranchSummary>> savedPlaces({double? lat, double? lng}) async {
    final s = _requireSession();
    return [
      for (final id in (_saved[s.userId] ?? const <String>[]).reversed)
        if (branches[id] case final br?)
          if (businessRows[br.businessId] case final biz? when biz.status == BusinessStatus.approved)
            _summaryOf(biz, br, lat, lng),
    ];
  }

  @override
  Future<void> setSaved(String branchId, bool saved, {required String idempotencyKey}) async {
    final s = _requireSession();
    _once<bool>(idempotencyKey, () {
      final br = branches[branchId];
      if (saved && (br == null || businessRows[br.businessId]?.status != BusinessStatus.approved)) {
        throw const AppFailure(AppErrorCode.notFound);
      }
      final list = _saved.putIfAbsent(s.userId, () => []);
      list.remove(branchId);
      if (saved) {
        if (list.length >= maxSavedPlaces) throw const AppFailure(AppErrorCode.invalidInput);
        list.add(branchId);
      }
      return saved;
    });
  }

  WaitEstimate? _shortestWait(String branchId) {
    if (!_scheduleOf(branchId).isOpenAt(_now())) return null;
    WaitEstimate? best;
    for (final svc in serviceRows.values.where((s) => s.branchId == branchId && s.isActive)) {
      final e = _etaJoinNow(branchId, svc.id);
      if (e != null && (best == null || e.maxMinutes < best.maxMinutes)) best = e;
    }
    return best;
  }

  @override
  Future<BranchDetails> branchDetails(String branchId) async {
    sweepNoShows();
    final branch = branches[branchId] ??
        (throw const AppFailure(AppErrorCode.notFound, 'Branch not found'));
    final business = businessRows[branch.businessId]!;
    if (business.status != BusinessStatus.approved) {
      throw const AppFailure(AppErrorCode.businessNotApproved);
    }
    final now = _now();
    final schedule = _scheduleOf(branchId);
    return BranchDetails(
      business: business,
      branch: branch,
      isOpenNow: schedule.isOpenAt(now),
      today: schedule.day(now.weekday),
      isHolidayToday: schedule.isHoliday(now),
      services: [
        for (final svc in serviceRows.values)
          if (svc.branchId == branchId && svc.isActive)
            ServiceQueueInfo(
              service: svc,
              waitingCount: _waitingFor(branchId, svc.id),
              openCounters: _openCounters(branchId, svc.id),
              estimate: _etaJoinNow(branchId, svc.id) ??
                  estimateWait(
                    peopleAhead: _waitingFor(branchId, svc.id),
                    avgMinutes: _avgMinutes(svc),
                    openCounters: _openCounters(branchId, svc.id),
                  ),
              providers: !branch.customerChoosesStaff
                  ? const []
                  : [
                      for (final c in counterRows.values.where((c) => c.branchId == branchId && c.serviceIds.contains(svc.id)).toList()
                        ..sort((a, b) => a.name.compareTo(b.name)))
                        ProviderOption(
                          counterId: c.id,
                          name: c.name,
                          isOpen: c.status == CounterStatus.open,
                          peopleAhead: _todayAt(branchId)
                              .where((t) => t.serviceId == svc.id && isCallCandidate(t,
                                  serviceIds: c.serviceIds, requireCheckIn: false, counterId: c.id))
                              .length,
                          estimate: _etaJoinNow(branchId, svc.id, preferredCounterId: c.id) ??
                              estimateWait(
                            peopleAhead: _todayAt(branchId)
                                .where((t) => t.serviceId == svc.id && isCallCandidate(t,
                                    serviceIds: c.serviceIds, requireCheckIn: false, counterId: c.id))
                                .length,
                            avgMinutes: _avgMinutes(svc),
                            openCounters: 1,
                          ),
                        ),
                    ],
            ),
      ],
    );
  }

  // ---------------------------------------------------------------- tickets

  @override
  Future<Ticket> joinQueue({
    required String branchId,
    required String serviceId,
    String? preferredCounterId,
    required String idempotencyKey,
  }) async {
    final s = _requireSession();
    return _once(
        idempotencyKey,
        () => _createTicket(
            branchId: branchId,
            serviceId: serviceId,
            customerId: s.userId,
            source: TicketSource.app,
            preferredCounterId: preferredCounterId,
            enforceHours: true));
  }

  @override
  Future<Ticket> cancel(String ticketId, {required String idempotencyKey}) async {
    final s = _requireSession();
    return _once(idempotencyKey, () {
      final t = _ticket(ticketId);
      if (t.customerId != s.userId && s.membershipFor(t.businessId) == null) {
        throw const AppFailure(AppErrorCode.forbidden);
      }
      return _transition(t, TicketAction.cancel);
    });
  }

  @override
  Future<List<Ticket>> myActiveTickets() async {
    sweepNoShows();
    final s = _requireSession();
    return tickets.values.where((t) => t.customerId == s.userId && t.status.isActive).toList();
  }

  @override
  Future<List<VisitRecord>> myHistory({int limit = 50}) async {
    sweepNoShows();
    final s = _requireSession();
    final list = [
      for (final t in tickets.values)
        if (t.customerId == s.userId && t.status.isTerminal)
          VisitRecord(
            ticket: t,
            businessName: businessRows[t.businessId]?.name ?? '',
            branchName: branches[t.branchId]?.name ?? '',
            serviceName: serviceRows[t.serviceId]?.name ?? '',
          ),
    ]..sort((a, b) => b.when.compareTo(a.when));
    return list.take(limit).toList();
  }

  @override
  Future<TicketPosition> position(String ticketId) async {
    sweepNoShows();
    final s = _requireSession();
    final t = _ticket(ticketId);
    if (t.customerId != s.userId) throw const AppFailure(AppErrorCode.forbidden);
    return _positionOf(t);
  }

  TicketPosition _positionOf(Ticket t) {
    final branch = branches[t.branchId]!;
    final service = serviceRows[t.serviceId]!;
    final now = _now();
    final preferred = t.preferredCounterId == null ? null : counterRows[t.preferredCounterId];
    final openCounters = preferred != null ? 1 : _openCounters(t.branchId, t.serviceId);
    var ahead = 0;
    if (t.status == TicketStatus.waiting) {
      // Everyone waiting for this service, in call order. Only callable ones
      // (checked in, when required) count as "ahead" — ADR-024.
      final line = sortForCall(
        _todayAt(t.branchId)
            .where((x) => x.serviceId == t.serviceId && x.status == TicketStatus.waiting),
        now,
      );
      for (final x in line) {
        if (x.id == t.id) break;
        if (isCallCandidate(x,
            serviceIds: {t.serviceId}, requireCheckIn: branch.requireCheckIn, counterId: preferred?.id)) {
          ahead++;
        }
      }
    }
    return TicketPosition(
      ticket: t,
      peopleAhead: ahead,
      // FR-30 simulation; the simple formula only when no counter is open.
      estimate: (t.status == TicketStatus.waiting ? _etaFor(t) : null) ??
          estimateWait(
            peopleAhead: ahead,
            avgMinutes: _avgMinutes(service),
            openCounters: openCounters,
          ),
      fetchedAt: now,
      counterName: t.counterId == null ? null : counterRows[t.counterId]?.name,
      requiresCheckIn: branch.requireCheckIn &&
          t.checkedInAt == null &&
          t.status.isActive &&
          t.serviceDate == _today(),
      noShowDeadline: noShowDeadline(t, branch.noShowMinutes),
      triageEnabled: businessRows[t.businessId]!.has(BusinessModule.triage),
      preferredCounterName: preferred?.name,
      serviceName: service.name,
    );
  }

  @override
  Future<Ticket> checkIn(String ticketId, String code, {required String idempotencyKey}) async {
    final s = _requireSession();
    final t = _ticket(ticketId);
    if (t.customerId != s.userId) throw const AppFailure(AppErrorCode.forbidden);
    return _once(idempotencyKey, () => _checkInWithCode(t, code));
  }

  Ticket _checkInWithCode(Ticket t, String code) {
    if (t.serviceDate != _today()) throw const AppFailure(AppErrorCode.tooEarly);
    final payload = CheckInPayload.parse(code, fallbackBranchId: t.branchId);
    if (payload == null || payload.branchId != t.branchId || payload.code != checkInCodeFor(t.branchId)) {
      throw const AppFailure(AppErrorCode.invalidCheckInCode);
    }
    if (t.checkedInAt != null && t.status == TicketStatus.waiting) return t;
    return _transition(t, TicketAction.checkIn);
  }

  // ------------------------------------------------- public / no-install web

  Business _approvedBySlug(String slug) {
    final b = businessRows.values.where((b) => b.slug == slug).firstOrNull;
    if (b == null || b.status != BusinessStatus.approved) {
      throw const AppFailure(AppErrorCode.notFound, 'Page not found');
    }
    return b;
  }

  @override
  Future<BranchDetails> businessPage(String slug) async {
    final b = _approvedBySlug(slug);
    // Phase 1: one branch per business (ADR-022).
    final branch = branches.values.firstWhere((br) => br.businessId == b.id);
    return branchDetails(branch.id);
  }

  @override
  Future<GuestTicket> joinAsGuest({
    required String branchId,
    required String serviceId,
    required String name,
    String? phone,
    String? preferredCounterId,
    required String idempotencyKey,
  }) async {
    return _once(idempotencyKey, () {
      _requireText(name);
      if (name.trim().length > 60) throw const AppFailure(AppErrorCode.invalidInput);
      final ticket = _createTicket(
        branchId: branchId,
        serviceId: serviceId,
        walkInName: name.trim(),
        walkInPhone: _normalizePhone(phone),
        source: TicketSource.web,
        preferredCounterId: preferredCounterId,
        enforceHours: true,
      );
      final token = _guestTokens[ticket.id] = _randomCode(24);
      return GuestTicket(ticket: ticket, accessToken: token);
    });
  }

  Ticket _guestTicket(String ticketId, String accessToken) {
    final t = tickets[ticketId];
    final expected = _guestTokens[ticketId];
    if (t == null || expected == null || expected != accessToken) {
      throw const AppFailure(AppErrorCode.forbidden, 'Invalid ticket link');
    }
    return t;
  }

  @override
  Future<TicketPosition> guestPosition(String ticketId, String accessToken) async {
    sweepNoShows();
    return _positionOf(_guestTicket(ticketId, accessToken));
  }

  @override
  Future<Ticket> guestCancel(String ticketId, String accessToken, {required String idempotencyKey}) async {
    final t = _guestTicket(ticketId, accessToken);
    return _once(idempotencyKey, () => _transition(tickets[t.id]!, TicketAction.cancel));
  }

  @override
  Future<Ticket> guestCheckIn(String ticketId, String accessToken, String code,
      {required String idempotencyKey}) async {
    final t = _guestTicket(ticketId, accessToken);
    return _once(idempotencyKey, () => _checkInWithCode(tickets[t.id]!, code));
  }

  /// Test helper: the secret link token of a guest ticket.
  @visibleForTesting
  String? guestTokenFor(String ticketId) => _guestTokens[ticketId];

  @override
  Future<List<SlotAvailability>> slots({
    required String branchId,
    required String serviceId,
    required DateTime date,
  }) async {
    final branch = _branch(branchId);
    final business = businessRows[branch.businessId]!;
    final service = serviceRows[serviceId];
    if (business.status != BusinessStatus.approved ||
        service == null ||
        service.branchId != branchId ||
        !service.isActive ||
        !service.allowsAppointments) {
      return const [];
    }
    return [
      for (final start in slotStarts(
        schedule: _scheduleOf(branchId),
        date: date,
        slotMinutes: slotLengthOf(service),
        now: _now(),
      ))
        SlotAvailability(start: start, remaining: service.slotCapacity - _bookedAt(serviceId, start)),
    ];
  }

  @override
  Future<Ticket> bookAppointment({
    required String branchId,
    required String serviceId,
    required DateTime slotStart,
    required String idempotencyKey,
  }) async {
    final s = _requireSession();
    return _once(idempotencyKey, () {
      final service = _requireBookable(branchId, serviceId, slotStart);
      _checkCustomerLimits(s.userId, service.businessId);
      final date = dateOnly(slotStart);
      final ticket = Ticket(
        id: _uuid.v4(),
        businessId: service.businessId,
        branchId: branchId,
        serviceId: serviceId,
        customerId: s.userId,
        kind: TicketKind.appointment,
        serviceDate: date,
        tokenNo: _nextToken(branchId, date),
        slotTime: slotStart,
        status: TicketStatus.booked,
      );
      tickets[ticket.id] = ticket;
      _emitQueueUpdated(branchId, serviceId);
      return ticket;
    });
  }

  @override
  Future<Ticket> reschedule(String ticketId, DateTime slotStart, {required String idempotencyKey}) async {
    final s = _requireSession();
    final t = _ticket(ticketId);
    if (t.customerId != s.userId) throw const AppFailure(AppErrorCode.forbidden);
    return _once(idempotencyKey, () {
      if (t.status != TicketStatus.booked || t.slotTime == null) {
        throw const AppFailure(AppErrorCode.invalidTransition);
      }
      if (t.slotTime!.isBefore(_now().add(bookingLeadTime))) {
        throw const AppFailure(AppErrorCode.slotUnavailable, 'Too close to the current slot');
      }
      _requireBookable(t.branchId, t.serviceId, slotStart, exceptTicketId: t.id);
      final date = dateOnly(slotStart);
      final updated = t.copyWith(
        slotTime: () => slotStart,
        serviceDate: date,
        // Token numbers are per day: a new day means a new number.
        tokenNo: date == t.serviceDate ? null : _nextToken(t.branchId, date),
      );
      tickets[t.id] = updated;
      _emitQueueUpdated(t.branchId, t.serviceId);
      return updated;
    });
  }

  // ------------------------------------------------------------------ staff

  @override
  Future<List<StaffBranch>> myBranches() async {
    final s = _requireSession();
    return [
      for (final br in branches.values)
        for (final m in s.memberships)
          if (m.businessId == br.businessId && (m.branchId == null || m.branchId == br.id))
            StaffBranch(
              branch: br,
              business: businessRows[br.businessId]!,
              role: m.role,
              canManageBeds: m.canManageBeds,
            ),
    ];
  }

  @override
  Future<List<Service>> services(String branchId) async {
    _requireStaffAt(branches[branchId]?.businessId ?? '', branchId: branchId);
    return [for (final svc in serviceRows.values) if (svc.branchId == branchId) svc];
  }

  @override
  Future<List<Counter>> counters(String branchId) async {
    _requireStaffAt(branches[branchId]?.businessId ?? '', branchId: branchId);
    return counterRows.values.where((c) => c.branchId == branchId).toList();
  }

  @override
  Future<List<BoardEntry>> board(String branchId) async {
    sweepNoShows();
    _requireStaffAt(branches[branchId]?.businessId ?? '', branchId: branchId);
    final active = _todayAt(branchId).where((t) => t.status.isActive);
    return [
      for (final t in sortForCall(active, _now()))
        BoardEntry(
          ticket: t,
          displayName: _displayName(t),
          serviceName: serviceRows[t.serviceId]?.name ?? '',
          counterName: t.counterId == null ? null : counterRows[t.counterId]?.name,
          preferredCounterName: t.preferredCounterId == null ? null : counterRows[t.preferredCounterId]?.name,
        ),
    ];
  }

  @override
  Future<Counter> setCounterStatus(String counterId, CounterStatus status,
      {required String idempotencyKey}) async {
    final c = _counter(counterId);
    _requireStaffAt(c.businessId, branchId: c.branchId);
    return _once(idempotencyKey, () {
      if (status == CounterStatus.closed && _isBusy(counterId)) throw const AppFailure(AppErrorCode.counterBusy);
      final updated = c.copyWith(
        status: status,
        currentStaffId: () => status == CounterStatus.open ? _session!.userId : null,
      );
      counterRows[counterId] = updated;
      _emitQueueUpdated(c.branchId, c.serviceIds.first);
      return updated;
    });
  }

  @override
  Future<Ticket> callNext(String counterId, {required String idempotencyKey}) async {
    sweepNoShows();
    final c = _counter(counterId);
    _requireStaffAt(c.businessId, branchId: c.branchId);
    return _once(idempotencyKey, () {
      if (businessRows[c.businessId]?.status != BusinessStatus.approved) {
        throw const AppFailure(AppErrorCode.businessNotApproved);
      }
      if (c.status != CounterStatus.open) {
        throw const AppFailure(AppErrorCode.forbidden, 'Counter is not open');
      }
      if (_isBusy(counterId)) throw const AppFailure(AppErrorCode.counterBusy);
      final next = _nextFor(counterRows[counterId]!);
      if (next == null) throw const AppFailure(AppErrorCode.queueEmpty);
      return _callTo(counterRows[counterId]!, next);
    });
  }

  @override
  Future<CounterDaySummary> counterToday(String counterId) async {
    final c = _counter(counterId);
    _requireStaffAt(c.businessId, branchId: c.branchId);
    final done = _todayAt(c.branchId)
        .where((t) => t.counterId == counterId && t.status == TicketStatus.completed)
        .toList();
    final durations = [
      for (final t in done)
        if (t.startedAt != null && t.completedAt != null) t.completedAt!.difference(t.startedAt!),
    ];
    return CounterDaySummary(
      served: done.length,
      revenue: done.fold<num>(0, (sum, t) => sum + (serviceRows[t.serviceId]?.price ?? 0)),
      avgService: durations.isEmpty
          ? null
          : Duration(seconds: durations.fold<int>(0, (a, d) => a + d.inSeconds) ~/ durations.length),
    );
  }

  @override
  Future<Ticket> callTicket(String counterId, String ticketId, {required String idempotencyKey}) async {
    sweepNoShows();
    final c = _counter(counterId);
    _requireStaffAt(c.businessId, branchId: c.branchId);
    return _once(idempotencyKey, () {
      if (businessRows[c.businessId]?.status != BusinessStatus.approved) {
        throw const AppFailure(AppErrorCode.businessNotApproved);
      }
      if (c.status != CounterStatus.open) {
        throw const AppFailure(AppErrorCode.forbidden, 'Counter is not open');
      }
      if (_isBusy(counterId)) throw const AppFailure(AppErrorCode.counterBusy);
      final t = _ticket(ticketId);
      if (t.branchId != c.branchId) throw const AppFailure(AppErrorCode.forbidden);
      if (t.status != TicketStatus.waiting) throw const AppFailure(AppErrorCode.invalidTransition);
      if (!c.serviceIds.contains(t.serviceId) ||
          (t.preferredCounterId != null && t.preferredCounterId != counterId)) {
        throw const AppFailure(AppErrorCode.wrongCounter);
      }
      if (branches[c.branchId]!.requireCheckIn && t.checkedInAt == null) {
        throw const AppFailure(AppErrorCode.notCheckedIn);
      }
      return _callTo(c, t);
    });
  }

  @override
  Future<Ticket> act(String ticketId, TicketAction action, {required String idempotencyKey}) async {
    final t = _ticket(ticketId);
    _requireStaffAt(t.businessId, branchId: t.branchId);
    if (action == TicketAction.call || action == TicketAction.transfer) {
      throw ArgumentError('Use callNext() / transfer() for ${action.wire}');
    }
    return _once(idempotencyKey, () => _transition(t, action));
  }

  @override
  Future<Ticket> transfer(String ticketId,
      {required String toServiceId, required String idempotencyKey}) async {
    final t = _ticket(ticketId);
    _requireStaffAt(t.businessId, branchId: t.branchId);
    final target = serviceRows[toServiceId];
    if (target == null || target.branchId != t.branchId || !target.isActive) {
      throw const AppFailure(AppErrorCode.notFound, 'Service not found');
    }
    return _once(idempotencyKey,
        () => _transition(t, TicketAction.transfer, toServiceId: toServiceId));
  }

  @override
  Future<Ticket> addWalkIn({
    required String branchId,
    required String serviceId,
    required String name,
    String? phone,
    String? preferredCounterId,
    required String idempotencyKey,
  }) async {
    _requireStaffAt(branches[branchId]?.businessId ?? '', branchId: branchId);
    return _once(
        idempotencyKey,
        () => _createTicket(
            branchId: branchId,
            serviceId: serviceId,
            walkInName: name,
            walkInPhone: _normalizePhone(phone),
            preferredCounterId: preferredCounterId,
            source: TicketSource.staff));
  }

  @override
  Future<Ticket> setPriority(String ticketId, int level, {required String idempotencyKey}) async {
    final t = _ticket(ticketId);
    _requireStaffAt(t.businessId, branchId: t.branchId);
    if (!businessRows[t.businessId]!.has(BusinessModule.triage)) {
      throw const AppFailure(AppErrorCode.forbidden, 'Triage module is off');
    }
    if (level < 1 || level > 5) throw ArgumentError.value(level, 'level', 'must be 1–5');
    return _once(idempotencyKey, () {
      if (!t.status.isActive) throw const AppFailure(AppErrorCode.invalidTransition);
      final updated = t.copyWith(priority: level);
      tickets[t.id] = updated;
      _emitQueueUpdated(t.branchId, t.serviceId);
      return updated;
    });
  }

  // --------------------------------------------------------- business setup

  @override
  Future<Business> registerBusiness({
    required String name,
    required BusinessType type,
    required String branchName,
    required String address,
    double? lat,
    double? lng,
    required String idempotencyKey,
  }) async {
    final s = _requireSession();
    return _once(idempotencyKey, () {
      for (final v in [name, branchName, address]) {
        _requireText(v);
      }
      _requirePin(lat, lng);
      final business = Business(
        id: 'biz-${_uuid.v4()}',
        slug: _uniqueSlug(slugify(name.trim())),
        name: name.trim(),
        type: type,
        status: BusinessStatus.pending,
        modules: defaultModulesFor(type),
      );
      final branch = Branch(
        id: 'br-${_uuid.v4()}',
        businessId: business.id,
        name: branchName.trim(),
        address: address.trim(),
        lat: lat,
        lng: lng,
      );
      businessRows[business.id] = business;
      branches[branch.id] = branch;
      _schedules[branch.id] = BranchSchedule.defaultHours();
      _ownerPhone[business.id] = s.phone;
      _staffRows.add(_StaffRow(s.phone, business.id, null, StaffRole.businessAdmin));
      return business;
    });
  }

  /// Both or neither, and on Earth.
  void _requirePin(double? lat, double? lng) {
    if ((lat == null) != (lng == null)) throw const AppFailure(AppErrorCode.invalidInput);
    if (lat != null && !isValidCoordinate(lat, lng!)) throw const AppFailure(AppErrorCode.invalidInput);
  }

  @override
  Future<Branch> saveBranchLocation(
    String branchId, {
    required String address,
    double? lat,
    double? lng,
    required String idempotencyKey,
  }) async {
    final branch = _branch(branchId);
    _requireAdminAt(branch.businessId);
    return _once(idempotencyKey, () {
      _requireText(address);
      _requirePin(lat, lng);
      final updated = Branch(
        id: branch.id,
        businessId: branch.businessId,
        name: branch.name,
        address: address.trim(),
        // Saving without a pin clears it.
        lat: lat,
        lng: lng,
        timezone: branch.timezone,
        requireCheckIn: branch.requireCheckIn,
        noShowMinutes: branch.noShowMinutes,
        customerChoosesStaff: branch.customerChoosesStaff,
        assignmentMode: branch.assignmentMode,
        notifyChannel: branch.notifyChannel,
        nearTurnAt: branch.nearTurnAt,
      );
      branches[branchId] = updated;
      _emitQueueUpdated(branchId, '');
      return updated;
    });
  }

  @override
  Future<List<Business>> myAdminBusinesses() async {
    final s = _requireSession();
    return [
      for (final m in s.memberships)
        if (m.role == StaffRole.businessAdmin) businessRows[m.businessId]!,
    ];
  }

  @override
  Future<List<Branch>> branchesOf(String businessId) async {
    _requireStaffAt(businessId);
    return [for (final b in branches.values) if (b.businessId == businessId) b];
  }

  @override
  Future<List<Service>> servicesOf(String branchId) async {
    _requireAdminAt(_branch(branchId).businessId);
    return [for (final svc in serviceRows.values) if (svc.branchId == branchId) svc];
  }

  @override
  Future<Service> saveService({
    String? id,
    required String branchId,
    required String name,
    required int avgMinutes,
    num? price,
    int? maxQueue,
    bool isActive = true,
    bool allowsAppointments = false,
    int? slotMinutes,
    int slotCapacity = 1,
    required String idempotencyKey,
  }) async {
    final branch = _branch(branchId);
    _requireAdminAt(branch.businessId);
    return _once(idempotencyKey, () {
      _requireText(name);
      if (avgMinutes < 1 || avgMinutes > 480 || (price != null && price < 0) ||
          (maxQueue != null && maxQueue < 1) ||
          (slotMinutes != null && (slotMinutes < 5 || slotMinutes > 480)) ||
          slotCapacity < 1 ||
          slotCapacity > 50) {
        throw const AppFailure(AppErrorCode.invalidInput);
      }
      if (id != null && serviceRows[id]?.branchId != branchId) {
        throw const AppFailure(AppErrorCode.notFound, 'Service not found');
      }
      final svc = Service(
        id: id ?? 'svc-${_uuid.v4()}',
        businessId: branch.businessId,
        branchId: branchId,
        name: name.trim(),
        avgMinutes: avgMinutes,
        price: price,
        maxQueue: maxQueue,
        isActive: isActive,
        allowsAppointments: allowsAppointments,
        slotMinutes: slotMinutes,
        slotCapacity: slotCapacity,
      );
      serviceRows[svc.id] = svc;
      _emitQueueUpdated(branchId, svc.id);
      return svc;
    });
  }

  @override
  Future<List<Counter>> countersOf(String branchId) async {
    _requireAdminAt(_branch(branchId).businessId);
    return [for (final c in counterRows.values) if (c.branchId == branchId) c];
  }

  @override
  Future<Counter> saveCounter({
    String? id,
    required String branchId,
    required String name,
    required CounterKind kind,
    required Set<String> serviceIds,
    required String idempotencyKey,
  }) async {
    final branch = _branch(branchId);
    _requireAdminAt(branch.businessId);
    return _once(idempotencyKey, () {
      _requireText(name);
      if (serviceIds.isEmpty || serviceIds.any((sid) => serviceRows[sid]?.branchId != branchId)) {
        throw const AppFailure(AppErrorCode.invalidInput);
      }
      final existing = id == null ? null : counterRows[id];
      if (id != null && existing?.branchId != branchId) {
        throw const AppFailure(AppErrorCode.notFound, 'Counter not found');
      }
      final counter = Counter(
        id: id ?? 'ctr-${_uuid.v4()}',
        businessId: branch.businessId,
        branchId: branchId,
        name: name.trim(),
        kind: kind,
        serviceIds: Set.unmodifiable(serviceIds),
        status: existing?.status ?? CounterStatus.closed,
        currentStaffId: existing?.currentStaffId,
      );
      counterRows[counter.id] = counter;
      _emitQueueUpdated(branchId, serviceIds.first);
      return counter;
    });
  }

  @override
  Future<BranchSchedule> scheduleOf(String branchId) async {
    _requireStaffAt(_branch(branchId).businessId, branchId: branchId);
    return _scheduleOf(branchId);
  }

  @override
  Future<BranchSchedule> saveSchedule(String branchId, BranchSchedule schedule,
      {required String idempotencyKey}) async {
    _requireAdminAt(_branch(branchId).businessId);
    return _once(idempotencyKey, () {
      if (schedule.validate().isNotEmpty) throw const AppFailure(AppErrorCode.invalidInput);
      return _schedules[branchId] = schedule;
    });
  }

  @override
  Future<Branch> saveBranchSettings(
    String branchId, {
    required bool requireCheckIn,
    required int noShowMinutes,
    bool? customerChoosesStaff,
    AssignmentMode? assignmentMode,
    NotifyChannel? notifyChannel,
    int? nearTurnAt,
    required String idempotencyKey,
  }) async {
    final branch = _branch(branchId);
    _requireAdminAt(branch.businessId);
    return _once(idempotencyKey, () {
      if (noShowMinutes < 1 || noShowMinutes > 120) throw const AppFailure(AppErrorCode.invalidInput);
      if (nearTurnAt != null && !nearTurnOptions.contains(nearTurnAt)) {
        throw const AppFailure(AppErrorCode.invalidInput);
      }
      final updated = branch.copyWith(
        requireCheckIn: requireCheckIn,
        noShowMinutes: noShowMinutes,
        customerChoosesStaff: customerChoosesStaff,
        assignmentMode: assignmentMode,
        notifyChannel: notifyChannel,
        nearTurnAt: nearTurnAt,
      );
      branches[branchId] = updated;
      _emitQueueUpdated(branchId, '');
      return updated;
    });
  }

  @override
  Future<List<OutboundMessage>> messageLog(String branchId, {required DateTime from, required DateTime to}) async {
    final branch = _branch(branchId);
    _requireAdminAt(branch.businessId);
    return outbox
        .where((m) => m.branchId == branchId && !m.createdAt.isBefore(from) && m.createdAt.isBefore(to))
        .toList()
        .reversed
        .toList();
  }

  @override
  Future<Business> savePublicProfile(
    String businessId, {
    required String slug,
    required bool listedInDiscovery,
    required String idempotencyKey,
  }) async {
    _requireAdminAt(businessId);
    return _once(idempotencyKey, () {
      final clean = slug.trim().toLowerCase();
      if (!isValidSlug(clean)) throw const AppFailure(AppErrorCode.invalidInput);
      if (businessRows.values.any((b) => b.id != businessId && b.slug == clean)) {
        throw const AppFailure(AppErrorCode.slugTaken);
      }
      return businessRows[businessId] =
          businessRows[businessId]!.copyWith(slug: clean, listedInDiscovery: listedInDiscovery);
    });
  }

  @override
  Future<String> displayToken(String branchId) async {
    _requireAdminAt(_branch(branchId).businessId);
    return _displayTokens.putIfAbsent(branchId, () => _randomCode(24));
  }

  @override
  Future<String> rotateDisplayToken(String branchId, {required String idempotencyKey}) async {
    _requireAdminAt(_branch(branchId).businessId);
    return _once(idempotencyKey, () => _displayTokens[branchId] = _randomCode(24));
  }

  @override
  Future<List<StaffMemberView>> staffOf(String businessId) async {
    _requireAdminAt(businessId);
    return [
      for (final r in _staffRows)
        if (r.businessId == businessId)
          StaffMemberView(
            phone: r.phone,
            name: _users[r.phone]?.name,
            role: r.role,
            branchId: r.branchId,
            isPending: !_users.containsKey(r.phone),
            canManageBeds: r.canManageBeds,
          ),
    ];
  }

  @override
  Future<void> inviteStaff({
    required String businessId,
    required String phone,
    required StaffRole role,
    String? branchId,
    bool canManageBeds = false,
    required String idempotencyKey,
  }) async {
    _requireAdminAt(businessId);
    _once(idempotencyKey, () {
      final normalized = phone.replaceAll(RegExp(r'[\s-]'), '');
      if (!RegExp(r'^\+?\d{10,13}$').hasMatch(normalized)) {
        throw const AppFailure(AppErrorCode.invalidInput);
      }
      if (branchId != null && branches[branchId]?.businessId != businessId) {
        throw const AppFailure(AppErrorCode.notFound, 'Branch not found');
      }
      if (role == StaffRole.businessAdmin && branchId != null) throw const AppFailure(AppErrorCode.invalidInput);
      // Re-inviting replaces the role; never demote the only admin.
      if (role != StaffRole.businessAdmin) _requireAnotherAdmin(businessId, normalized);
      _staffRows.removeWhere((r) => r.phone == normalized && r.businessId == businessId);
      _staffRows.add(_StaffRow(normalized, businessId, branchId, role, canManageBeds: canManageBeds));
      return true;
    });
  }

  @override
  Future<void> removeStaff({
    required String businessId,
    required String phone,
    required String idempotencyKey,
  }) async {
    _requireAdminAt(businessId);
    _once(idempotencyKey, () {
      final normalized = phone.replaceAll(RegExp(r'[\s-]'), '');
      _requireAnotherAdmin(businessId, normalized);
      _staffRows.removeWhere((r) => r.phone == normalized && r.businessId == businessId);
      return true;
    });
  }

  void _requireAnotherAdmin(String businessId, String phone) {
    final admins = _staffRows.where((r) => r.businessId == businessId && r.role == StaffRole.businessAdmin).toList();
    if (admins.length == 1 && admins.single.phone == phone) throw const AppFailure(AppErrorCode.lastAdmin);
  }

  // --------------------------------------------------------- platform admin

  @override
  Future<List<BusinessListing>> businesses({BusinessStatus? status}) async {
    _requirePlatformAdmin();
    final list = [
      for (final b in businessRows.values)
        if (status == null || b.status == status)
          () {
            final branch = branches.values.where((br) => br.businessId == b.id).firstOrNull;
            return BusinessListing(
              business: b,
              ownerPhone: _ownerPhone[b.id] ?? '',
              branchName: branch?.name,
              address: branch?.address,
            );
          }(),
    ];
    // Pending first, then by name.
    list.sort((a, b) {
      final byStatus = a.business.status.index.compareTo(b.business.status.index);
      return byStatus != 0 ? byStatus : a.business.name.compareTo(b.business.name);
    });
    return list;
  }

  @override
  Future<PlatformOverview> overview() async {
    _requirePlatformAdmin();
    sweepNoShows();
    final today = _today();
    final approved = businessRows.values.where((b) => b.status == BusinessStatus.approved).toList();
    final byType = <BusinessType, int>{};
    for (final b in approved) {
      byType[b.type] = (byType[b.type] ?? 0) + 1;
    }
    final venues = <VenueLive>[];
    var waitingNow = 0, served = 0;
    for (final b in approved) {
      for (final br in branches.values.where((x) => x.businessId == b.id)) {
        final todays = _todayAt(br.id).toList();
        final waiting = todays.where((t) => t.status == TicketStatus.waiting).length;
        final waits = [
          for (final t in todays)
            if (t.calledAt != null && t.queueEnteredAt != null) t.calledAt!.difference(t.queueEnteredAt!).inMinutes,
        ];
        final counters = counterRows.values.where((c) => c.branchId == br.id).toList();
        waitingNow += waiting;
        served += todays.where((t) => t.status == TicketStatus.completed).length;
        venues.add(VenueLive(
          business: b,
          branch: br,
          openCounters: counters.where((c) => c.status == CounterStatus.open).length,
          totalCounters: counters.length,
          waiting: waiting,
          isOpenNow: _scheduleOf(br.id).isOpenAt(_now()),
          avgWaitMinutesToday: waits.isEmpty ? null : (waits.reduce((a, c) => a + c) / waits.length).round(),
        ));
      }
    }
    venues.sort((a, b) => b.waiting.compareTo(a.waiting));
    final messages = <MessageChannel, int>{};
    for (final m in outbox) {
      if (dateOnly(m.createdAt) == today) messages[m.channel] = (messages[m.channel] ?? 0) + 1;
    }
    return PlatformOverview(
      approvedBusinesses: approved.length,
      pendingApprovals: businessRows.values.where((b) => b.status == BusinessStatus.pending).length,
      waitingNow: waitingNow,
      servedToday: served,
      messagesToday: messages,
      businessesByType: byType,
      venues: venues,
    );
  }

  @override
  Future<Business> setBusinessStatus(String businessId, BusinessStatus status,
      {required String idempotencyKey}) async {
    _requirePlatformAdmin();
    return _once(idempotencyKey, () {
      final b = businessRows[businessId] ??
          (throw const AppFailure(AppErrorCode.notFound, 'Business not found'));
      if (!canChangeBusinessStatus(b.status, status)) throw const AppFailure(AppErrorCode.invalidTransition);
      final updated = businessRows[businessId] = b.copyWith(status: status);
      // ADR-049: suspended → waiting and booked customers are cancelled.
      if (status == BusinessStatus.suspended) {
        for (final t in tickets.values.toList()) {
          if (t.businessId == businessId && (t.status == TicketStatus.waiting || t.status == TicketStatus.booked)) {
            _transition(t, TicketAction.cancel);
          }
        }
      }
      for (final br in branches.values.where((br) => br.businessId == businessId)) {
        _emitQueueUpdated(br.id, '');
      }
      return updated;
    });
  }

  @override
  Future<Ticket> pushBack(String ticketId, {required String idempotencyKey}) async {
    final s = _requireSession();
    final t = _ticket(ticketId);
    if (t.customerId != s.userId) throw const AppFailure(AppErrorCode.forbidden);
    return _once(idempotencyKey, () => _pushBack(t.id));
  }

  @override
  Future<Ticket> guestPushBack(String ticketId, String accessToken, {required String idempotencyKey}) async {
    final t = _guestTicket(ticketId, accessToken);
    return _once(idempotencyKey, () => _pushBack(t.id));
  }

  /// Ticket ids whose hold ran out and were re-announced to the branch.
  final _releasedHolds = <String>{};

  Ticket _pushBack(String ticketId) {
    final t = tickets[ticketId]!;
    if (!canPushBack(t)) throw const AppFailure(AppErrorCode.invalidTransition);
    final updated = t.copyWith(heldUntil: () => _now().add(pushbackDuration));
    tickets[t.id] = updated;
    _emitQueueUpdated(t.branchId, t.serviceId);
    return updated;
  }

  @override
  Future<Ticket> flagUrgent(String ticketId, {required String idempotencyKey}) async {
    final s = _requireSession();
    final t = _ticket(ticketId);
    if (t.customerId != s.userId) throw const AppFailure(AppErrorCode.forbidden);
    if (!businessRows[t.businessId]!.has(BusinessModule.triage)) {
      throw const AppFailure(AppErrorCode.forbidden, 'Triage module is off');
    }
    return _once(idempotencyKey, () {
      if (!t.status.isActive) throw const AppFailure(AppErrorCode.invalidTransition);
      final updated = t.copyWith(urgentFlag: true);
      tickets[t.id] = updated;
      _emitQueueUpdated(t.branchId, t.serviceId);
      return updated;
    });
  }

  // --------------------------------------------------------- issue reports

  /// FR-36 reports, oldest first.
  final issueReports = <IssueReport>[];

  @override
  Future<void> reportIssue(String ticketId, IssueKind kind, {String? note, required String idempotencyKey}) async {
    final s = _requireSession();
    final t = _ticket(ticketId);
    if (t.customerId != s.userId) throw const AppFailure(AppErrorCode.forbidden);
    _once<bool>(idempotencyKey, () => _fileIssue(t, kind, note));
  }

  @override
  Future<void> guestReportIssue(String ticketId, String accessToken, IssueKind kind,
      {String? note, required String idempotencyKey}) async {
    final t = _guestTicket(ticketId, accessToken);
    _once<bool>(idempotencyKey, () => _fileIssue(tickets[t.id]!, kind, note));
  }

  bool _fileIssue(Ticket t, IssueKind kind, String? note) {
    if (!isValidIssueNote(note)) throw const AppFailure(AppErrorCode.invalidInput);
    final at = t.queueEnteredAt ?? t.slotTime ?? t.serviceDate;
    if (_now().difference(at) > issueReportWindow) throw const AppFailure(AppErrorCode.invalidInput);
    if (issueReports.any((r) => r.ticketId == t.id)) throw const AppFailure(AppErrorCode.alreadyReported);
    issueReports.add(IssueReport(
      id: 'issue-${issueReports.length + 1}',
      businessId: t.businessId,
      branchId: t.branchId,
      ticketId: t.id,
      tokenLabel: t.tokenLabel,
      kind: kind,
      createdAt: _now(),
      serviceName: serviceRows[t.serviceId]?.name,
      note: cleanIssueNote(note),
    ));
    return true;
  }

  @override
  Future<List<IssueReport>> customerReports(String branchId, {required DateTime from, required DateTime to}) async {
    final branch = _branch(branchId);
    _requireAdminAt(branch.businessId);
    final start = dateOnly(from);
    final end = dateOnly(to);
    if (end.isBefore(start) || end.difference(start).inDays + 1 > maxReportDays) {
      throw const AppFailure(AppErrorCode.invalidInput);
    }
    return [
      for (final r in issueReports.reversed)
        if (r.branchId == branchId && !dateOnly(r.createdAt).isBefore(start) && !dateOnly(r.createdAt).isAfter(end)) r,
    ];
  }

  // ------------------------------------------------------------------- beds

  void _requireBedsModule(String businessId) {
    if (!businessRows[businessId]!.has(BusinessModule.beds)) {
      throw const AppFailure(AppErrorCode.forbidden, 'Beds module is off');
    }
  }

  void _requireBedManagerAt(String businessId) {
    _requireBedsModule(businessId);
    final m = _requireSession().membershipFor(businessId);
    if (m == null || !(m.role == StaffRole.businessAdmin || m.canManageBeds)) {
      throw const AppFailure(AppErrorCode.forbidden);
    }
  }

  Bed _bed(String id) => beds[id] ?? (throw const AppFailure(AppErrorCode.notFound, 'Bed not found'));

  String _branchOfBed(Bed b) => wards[b.wardId]!.branchId;

  BedAllocation? _openAllocationOfBed(String bedId) =>
      allocations.values.where((a) => a.bedId == bedId && a.isOpen).firstOrNull;

  BedAllocation? _openAllocationOfTicket(String ticketId) =>
      allocations.values.where((a) => a.ticketId == ticketId && a.isOpen).firstOrNull;

  Bed _setBedStatus(Bed b, BedAction action) {
    final to = nextBedStatus(b.status, action) ??
        (throw AppFailure(AppErrorCode.invalidTransition, '${b.status.wire} -/-> ${action.name}'));
    final updated = beds[b.id] = b.copyWith(status: to);
    final branchId = _branchOfBed(b);
    final v = _branchVersion[branchId] = (_branchVersion[branchId] ?? 0) + 1;
    _emit(BedUpdated(branchId, v, bedId: b.id));
    return updated;
  }

  @override
  Future<List<WardView>> bedBoard(String branchId) async {
    final branch = _branch(branchId);
    _requireStaffAt(branch.businessId, branchId: branchId);
    _requireBedsModule(branch.businessId);
    sweepNoShows();
    _cleanWaitlist();
    final list = [
      for (final w in wards.values)
        if (w.branchId == branchId)
          WardView(
            ward: w,
            beds: [
              for (final b in beds.values.where((b) => b.wardId == w.id).toList()
                ..sort((a, b) => _naturalCompare(a.label, b.label)))
                () {
                  final a = _openAllocationOfBed(b.id);
                  final t = a == null ? null : tickets[a.ticketId];
                  final heldFor = tickets[_reservedFor[b.id]];
                  return BedView(
                    bed: b,
                    ticketId: a?.ticketId,
                    patientName: t == null ? null : _displayName(t),
                    since: a?.startedAt,
                    triage: t?.priority,
                    reservedForTicketId: heldFor?.id,
                    reservedForName: heldFor == null ? null : _displayName(heldFor),
                  );
                }(),
            ],
            waitlist: [
              for (final e in _waitlistOf(w.id))
                WaitlistView(
                  entryId: e.id,
                  ticketId: e.ticketId,
                  name: _displayName(tickets[e.ticketId]!),
                  priority: tickets[e.ticketId]!.priority,
                  addedAt: e.addedAt,
                  offeredBedLabel: e.offeredBedId == null ? null : beds[e.offeredBedId]?.label,
                ),
            ],
          ),
    ]..sort((a, b) => a.ward.name.compareTo(b.ward.name));
    return list;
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

  @override
  Future<List<AdmissionCandidate>> admissionCandidates(String branchId) async {
    final branch = _branch(branchId);
    _requireBedManagerAt(branch.businessId);
    final list = _todayAt(branchId)
        .where((t) =>
            (t.status.isActive || t.status == TicketStatus.completed) && _openAllocationOfTicket(t.id) == null)
        .toList()
      ..sort((a, b) {
        final byPriority = a.priority.compareTo(b.priority);
        return byPriority != 0 ? byPriority : a.tokenNo.compareTo(b.tokenNo);
      });
    return [
      for (final t in list)
        AdmissionCandidate(
          ticketId: t.id,
          name: _displayName(t),
          tokenLabel: t.tokenLabel,
          priority: t.priority,
          serviceName: serviceRows[t.serviceId]?.name ?? '',
        ),
    ];
  }

  @override
  Future<Ward> saveWard({
    String? id,
    required String branchId,
    required String name,
    required WardType type,
    required String idempotencyKey,
  }) async {
    final branch = _branch(branchId);
    _requireAdminAt(branch.businessId);
    _requireBedsModule(branch.businessId);
    return _once(idempotencyKey, () {
      _requireText(name);
      if (id != null && wards[id]?.branchId != branchId) throw const AppFailure(AppErrorCode.notFound);
      final w = Ward(id: id ?? 'ward-${_uuid.v4()}', businessId: branch.businessId, branchId: branchId,
          name: name.trim(), type: type);
      wards[w.id] = w;
      _emitQueueUpdated(branchId, '');
      return w;
    });
  }

  @override
  Future<Bed> addBed({required String wardId, required String label, required String idempotencyKey}) async {
    final w = wards[wardId] ?? (throw const AppFailure(AppErrorCode.notFound, 'Ward not found'));
    _requireAdminAt(w.businessId);
    return _once(idempotencyKey, () {
      _requireText(label);
      final clash = beds.values.any((b) =>
          wards[b.wardId]?.branchId == w.branchId && b.label.toLowerCase() == label.trim().toLowerCase());
      if (clash) throw const AppFailure(AppErrorCode.invalidInput, 'Bed label already used');
      final b = Bed(id: 'bed-${_uuid.v4()}', businessId: w.businessId, wardId: wardId, label: label.trim(),
          status: BedStatus.available);
      beds[b.id] = b;
      _emitQueueUpdated(w.branchId, '');
      return b;
    });
  }

  @override
  Future<Bed> assignBed(String bedId, String ticketId, {required String idempotencyKey}) async {
    final b = _bed(bedId);
    _requireBedManagerAt(b.businessId);
    return _once(idempotencyKey, () {
      final t = _ticket(ticketId);
      final current = beds[bedId]!;
      if (t.branchId != _branchOfBed(current)) throw const AppFailure(AppErrorCode.forbidden);
      if (!(t.status.isActive || t.status == TicketStatus.completed)) {
        throw const AppFailure(AppErrorCode.invalidTransition);
      }
      if (_openAllocationOfTicket(ticketId) != null) {
        throw const AppFailure(AppErrorCode.invalidInput, 'Patient already has a bed');
      }
      // Conditional update: only from AVAILABLE/RESERVED (FLOW §5.3).
      _requireAssignableTo(current, ticketId);
      final updated = _setBedStatus(current, BedAction.assign);
      final a = BedAllocation(id: 'alloc-${_uuid.v4()}', bedId: bedId, ticketId: ticketId,
          startedAt: _now(), assignedBy: _session!.userId);
      allocations[a.id] = a;
      _onAdmitted(bedId, ticketId);
      return updated;
    });
  }

  @override
  Future<Bed> releaseBed(String bedId, {required String idempotencyKey}) async {
    final b = _bed(bedId);
    _requireBedManagerAt(b.businessId);
    return _once(idempotencyKey, () {
      final current = beds[bedId]!;
      final a = _openAllocationOfBed(bedId);
      if (a == null || current.status != BedStatus.occupied) throw const AppFailure(AppErrorCode.invalidTransition);
      allocations[a.id] = a.end(_now());
      return _setBedStatus(current, BedAction.release);
    });
  }

  @override
  Future<Bed> transferBed(String fromBedId, String toBedId, {required String idempotencyKey}) async {
    final from = _bed(fromBedId);
    final to = _bed(toBedId);
    _requireBedManagerAt(from.businessId);
    if (to.businessId != from.businessId || _branchOfBed(to) != _branchOfBed(from)) {
      throw const AppFailure(AppErrorCode.forbidden);
    }
    return _once(idempotencyKey, () {
      final a = _openAllocationOfBed(fromBedId);
      if (a == null) throw const AppFailure(AppErrorCode.invalidTransition);
      final target = beds[toBedId]!;
      _requireAssignableTo(target, a.ticketId);
      final now = _now();
      allocations[a.id] = a.end(now);
      _setBedStatus(beds[fromBedId]!, BedAction.release);
      final updated = _setBedStatus(target, BedAction.assign);
      final next = BedAllocation(id: 'alloc-${_uuid.v4()}', bedId: toBedId, ticketId: a.ticketId,
          startedAt: now, assignedBy: _session!.userId);
      allocations[next.id] = next;
      _onAdmitted(toBedId, a.ticketId);
      return updated;
    });
  }

  @override
  Future<Bed> markBedCleaned(String bedId, {required String idempotencyKey}) async {
    final b = _bed(bedId);
    _requireBedManagerAt(b.businessId);
    return _once(idempotencyKey, () {
      final updated = _setBedStatus(beds[bedId]!, BedAction.markCleaned);
      _offerFreeBeds(b.wardId);
      return beds[bedId] ?? updated;
    });
  }

  @override
  Future<Bed> setBedMaintenance(String bedId, bool inMaintenance, {required String idempotencyKey}) async {
    final b = _bed(bedId);
    _requireBedManagerAt(b.businessId);
    return _once(idempotencyKey, () {
      final updated = _setBedStatus(
          beds[bedId]!, inMaintenance ? BedAction.startMaintenance : BedAction.endMaintenance);
      if (!inMaintenance) _offerFreeBeds(b.wardId);
      return beds[bedId] ?? updated;
    });
  }

  // ------------------------------------------------------- FR-21 waitlist

  /// RESERVED beds only go to the patient they are held for (ADR-030).
  void _requireAssignableTo(Bed bed, String ticketId) {
    if (!bed.status.canBeAssigned) throw const AppFailure(AppErrorCode.bedTaken);
    if (bed.status == BedStatus.reserved && _reservedFor[bed.id] != ticketId) {
      throw const AppFailure(AppErrorCode.bedTaken, 'Bed is held for another patient');
    }
  }

  /// After a patient gets a bed: clear the hold, finish their waitlist entry,
  /// and release any other bed that was held for them.
  void _onAdmitted(String bedId, String ticketId) {
    _reservedFor.remove(bedId);
    for (final e in waitlist.values.where((e) => e.ticketId == ticketId && e.isActive).toList()) {
      waitlist[e.id] = e.copyWith(status: WaitlistStatus.done, offeredBedId: () => null);
    }
    for (final held in _reservedFor.entries.where((x) => x.value == ticketId).toList()) {
      _reservedFor.remove(held.key);
      _setBedStatus(beds[held.key]!, BedAction.cancelReservation);
      _offerFreeBeds(beds[held.key]!.wardId);
    }
  }

  List<BedWaitlistEntry> _waitlistOf(String wardId, {WaitlistStatus? only}) => waitlist.values
      .where((e) => e.wardId == wardId && e.isActive && (only == null || e.status == only))
      .toList()
    ..sort((a, b) => compareWaitlist(a, b, priorityOf: (id) => tickets[id]?.priority ?? defaultPriority));

  /// Gives each AVAILABLE bed in the ward to the next WAITING patient.
  void _offerFreeBeds(String wardId) {
    _cleanWaitlist();
    while (true) {
      final free = beds.values.where((b) => b.wardId == wardId && b.status == BedStatus.available).toList()
        ..sort((a, b) => _naturalCompare(a.label, b.label));
      final next = _waitlistOf(wardId, only: WaitlistStatus.waiting);
      if (free.isEmpty || next.isEmpty) return;
      final bed = free.first, entry = next.first;
      _setBedStatus(bed, BedAction.reserve);
      _reservedFor[bed.id] = entry.ticketId;
      waitlist[entry.id] = entry.copyWith(status: WaitlistStatus.offered, offeredBedId: () => bed.id);
    }
  }

  /// Patients whose ticket was cancelled or marked no-show leave the list;
  /// a bed held for them goes to the next patient.
  void _cleanWaitlist() {
    final freedWards = <String>{};
    for (final e in waitlist.values.where((e) => e.isActive).toList()) {
      final st = tickets[e.ticketId]?.status;
      if (st == TicketStatus.cancelled || st == TicketStatus.noShow) {
        final ward = _dropEntry(e);
        if (ward != null) freedWards.add(ward);
      }
    }
    freedWards.forEach(_offerFreeBeds);
  }

  /// Cancels an entry; frees the bed held for it (without re-offering).
  String? _dropEntry(BedWaitlistEntry e) {
    waitlist[e.id] = e.copyWith(status: WaitlistStatus.cancelled, offeredBedId: () => null);
    final bedId = e.offeredBedId;
    if (bedId != null && _reservedFor[bedId] == e.ticketId) {
      _reservedFor.remove(bedId);
      _setBedStatus(beds[bedId]!, BedAction.cancelReservation);
      return beds[bedId]!.wardId;
    }
    return null;
  }

  void _requireAdmissible(Ticket t, String branchId) {
    if (t.branchId != branchId) throw const AppFailure(AppErrorCode.forbidden);
    if (!(t.status.isActive || t.status == TicketStatus.completed)) {
      throw const AppFailure(AppErrorCode.invalidTransition);
    }
    if (_openAllocationOfTicket(t.id) != null) {
      throw const AppFailure(AppErrorCode.invalidInput, 'Patient already has a bed');
    }
  }

  @override
  Future<void> addToWaitlist(String wardId, String ticketId, {required String idempotencyKey}) async {
    final w = wards[wardId] ?? (throw const AppFailure(AppErrorCode.notFound, 'Ward not found'));
    _requireBedManagerAt(w.businessId);
    _once(idempotencyKey, () {
      _cleanWaitlist();
      _requireAdmissible(_ticket(ticketId), w.branchId);
      if (waitlist.values.any((e) => e.ticketId == ticketId && e.isActive) ||
          _reservedFor.containsValue(ticketId)) {
        throw const AppFailure(AppErrorCode.invalidInput, 'Already waiting or holding a bed');
      }
      final e = BedWaitlistEntry(id: 'wl-${_uuid.v4()}', wardId: wardId, ticketId: ticketId, addedAt: _now());
      waitlist[e.id] = e;
      _offerFreeBeds(wardId);
      final v = _branchVersion[w.branchId] = (_branchVersion[w.branchId] ?? 0) + 1;
      _emit(BedUpdated(w.branchId, v, bedId: ''));
      return true;
    });
  }

  @override
  Future<void> removeFromWaitlist(String entryId, {required String idempotencyKey}) async {
    final e = waitlist[entryId] ?? (throw const AppFailure(AppErrorCode.notFound));
    final w = wards[e.wardId]!;
    _requireBedManagerAt(w.businessId);
    _once(idempotencyKey, () {
      final current = waitlist[entryId]!;
      if (!current.isActive) return true;
      final freedWard = _dropEntry(current);
      if (freedWard != null) _offerFreeBeds(freedWard);
      final v = _branchVersion[w.branchId] = (_branchVersion[w.branchId] ?? 0) + 1;
      _emit(BedUpdated(w.branchId, v, bedId: ''));
      return true;
    });
  }

  @override
  Future<Bed> reserveBed(String bedId, String ticketId, {required String idempotencyKey}) async {
    final b = _bed(bedId);
    _requireBedManagerAt(b.businessId);
    return _once(idempotencyKey, () {
      final current = beds[bedId]!;
      _requireAdmissible(_ticket(ticketId), _branchOfBed(current));
      if (current.status != BedStatus.available) throw const AppFailure(AppErrorCode.bedTaken);
      if (_reservedFor.containsValue(ticketId)) {
        throw const AppFailure(AppErrorCode.invalidInput, 'Patient already holds a bed');
      }
      final updated = _setBedStatus(current, BedAction.reserve);
      _reservedFor[bedId] = ticketId;
      return updated;
    });
  }

  @override
  Future<Bed> cancelReservation(String bedId, {required String idempotencyKey}) async {
    final b = _bed(bedId);
    _requireBedManagerAt(b.businessId);
    return _once(idempotencyKey, () {
      final current = beds[bedId]!;
      if (current.status != BedStatus.reserved) throw const AppFailure(AppErrorCode.invalidTransition);
      final ticketId = _reservedFor.remove(bedId);
      for (final e in waitlist.values.where((e) => e.ticketId == ticketId && e.isActive).toList()) {
        waitlist[e.id] = e.copyWith(status: WaitlistStatus.cancelled, offeredBedId: () => null);
      }
      final updated = _setBedStatus(current, BedAction.cancelReservation);
      _offerFreeBeds(current.wardId);
      return beds[bedId] ?? updated;
    });
  }

  // ---------------------------------------------------------------- display

  @override
  Future<DisplayBoard> displayBoard(String branchId, String displayToken) async {
    sweepNoShows();
    final branch = _branch(branchId);
    final token = _displayTokens[branchId];
    if (token == null || token != displayToken) throw const AppFailure(AppErrorCode.forbidden);
    final business = businessRows[branch.businessId]!;
    final today = _todayAt(branchId).toList();
    final serving = today
        .where((t) => t.status == TicketStatus.called || t.status == TicketStatus.inService)
        .toList()
      ..sort((a, b) => (b.calledAt ?? b.serviceDate).compareTo(a.calledAt ?? a.serviceDate));
    final waiting = sortForCall(today.where((t) => t.status == TicketStatus.waiting), _now());
    return DisplayBoard(
      businessName: business.name,
      branchName: branch.name,
      nowServing: [
        for (final t in serving)
          ServingSlot(
            tokenLabel: t.tokenLabel,
            counterName: counterRows[t.counterId]?.name ?? '',
            isCalled: t.status == TicketStatus.called,
          ),
      ],
      upNext: [for (final t in waiting.take(6)) t.tokenLabel],
      waitingCount: waiting.length,
      isOpen: _scheduleOf(branchId).isOpenAt(_now()),
      checkInPayload:
          branch.requireCheckIn ? CheckInPayload(branchId, checkInCodeFor(branchId)).encode() : null,
    );
  }


  // ---------------------------------------------------------------- reports

  @override
  Future<BranchReport> branchReport(String branchId, {required DateTime from, required DateTime to}) async {
    final branch = _branch(branchId);
    _requireAdminAt(branch.businessId);
    final start = dateOnly(from);
    final end = dateOnly(to);
    if (end.isBefore(start) || end.difference(start).inDays + 1 > maxReportDays) {
      throw const AppFailure(AppErrorCode.invalidInput);
    }
    sweepNoShows();
    final report = buildReport(
      tickets.values.where((t) => t.branchId == branchId),
      from: start,
      to: end,
      serviceNames: {for (final s in serviceRows.values) if (s.branchId == branchId) s.id: s.name},
      servicePrices: {
        for (final s in serviceRows.values)
          if (s.branchId == branchId && s.price != null) s.id: s.price!,
      },
      serviceMinutes: {for (final s in serviceRows.values) if (s.branchId == branchId) s.id: s.avgMinutes},
      counterNames: {for (final c in counterRows.values) if (c.branchId == branchId) c.id: c.name},
    );
    if (!businessRows[branch.businessId]!.has(BusinessModule.beds)) return report;
    final branchBeds = {for (final b in beds.values) if (wards[b.wardId]?.branchId == branchId) b.id};
    return report.withBeds(computeBedOccupancy(
      [
        for (final a in allocations.values)
          if (branchBeds.contains(a.bedId)) (start: a.startedAt, end: a.endedAt),
      ],
      bedCount: branchBeds.length,
      from: start,
      to: end,
      now: _now(),
    ));
  }

  // --------------------------------------------------------------- realtime

  @override
  Stream<BranchEvent> watchBranch(String branchId) =>
      _events.stream.where((e) => e.branchId == branchId);

  Future<void> dispose() {
    _sweepTimer?.cancel();
    return _events.close();
  }
}

class _StaffRow {
  const _StaffRow(this.phone, this.businessId, this.branchId, this.role, {this.canManageBeds = false});

  final String phone;
  final String businessId;
  final String? branchId;
  final StaffRole role;
  final bool canManageBeds;
}
