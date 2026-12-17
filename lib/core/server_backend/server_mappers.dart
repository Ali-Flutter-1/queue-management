import 'package:queue_client/queue_client.dart' as api;

import '../../features/beds/domain/bed_repository.dart';
import '../../features/booking/domain/ticket_repository.dart';
import '../../features/business_setup/domain/business_setup_repository.dart';
import '../../features/discovery/domain/discovery_repository.dart';
import '../../features/display/domain/display_repository.dart';
import '../../features/platform_admin/domain/platform_admin_repository.dart';
import '../../features/staff_console/domain/staff_queue_repository.dart';
import '../auth/session.dart';
import '../domain/appointments.dart';
import '../domain/bed_status.dart';
import '../domain/entities.dart';
import '../domain/geo.dart';
import '../domain/hospital.dart';
import '../errors/network_error.dart';
import '../domain/issue_report.dart';
import '../domain/notifications.dart';
import '../domain/queue_rules.dart';
import '../domain/reports.dart';
import '../domain/roles.dart';
import '../domain/schedule.dart';
import '../domain/ticket_status.dart';
import '../errors/app_failure.dart';

/// Server wire types (int ids, string enums, UTC times) → the app's domain
/// entities (String ids, enums, local times). Pure functions, unit-tested.
///
/// Times: the server sends UTC instants; the app shows device-local time
/// (the device is assumed to be in the branch's time zone, ADR-012).
/// `serviceDate` is a branch-local date sent as UTC midnight, so it maps to
/// a local midnight with the same year/month/day.

/// App ids are strings; the server's are ints. A non-numeric id can't exist
/// on the server, so it is NOT_FOUND.
int serverId(String id) => int.tryParse(id) ?? (throw const AppFailure(AppErrorCode.notFound));

int? serverIdOrNull(String? id) => id == null ? null : serverId(id);

T _byName<T extends Enum>(List<T> values, String name, T fallback) =>
    values.where((v) => v.name == name).firstOrNull ?? fallback;

DateTime? _local(DateTime? t) => t?.toLocal();

DateTime _date(DateTime utcMidnight) => DateTime(utcMidnight.year, utcMidnight.month, utcMidnight.day);

Session sessionOf(api.MeInfo me) => Session(
      userId: '${me.userId}',
      phone: me.phone,
      name: me.name,
      isPlatformAdmin: me.isPlatformAdmin,
      memberships: [
        for (final m in me.memberships)
          Membership(
            businessId: '${m.businessId}',
            branchId: m.branchId?.toString(),
            role: StaffRole.fromWire(m.role),
            canManageBeds: m.canManageBeds,
          ),
      ],
    );

Business businessOf(api.Business b) {
  final type = _byName(BusinessType.values, b.type, BusinessType.other);
  final stored = b.modules;
  return Business(
    id: '${b.id}',
    name: b.name,
    type: type,
    status: _byName(BusinessStatus.values, b.status, BusinessStatus.pending),
    modules: stored == null
        ? defaultModulesFor(type)
        : {for (final m in stored) ?BusinessModule.values.where((x) => x.name == m).firstOrNull},
    slug: b.slug,
    listedInDiscovery: b.listedInDiscovery,
  );
}

Branch branchOf(api.Branch b) => Branch(
      id: '${b.id}',
      businessId: '${b.businessId}',
      name: b.name,
      address: b.address,
      lat: b.lat,
      lng: b.lng,
      requireCheckIn: b.requireCheckIn,
      noShowMinutes: b.noShowMinutes,
      customerChoosesStaff: b.customerChoosesStaff,
      assignmentMode: _byName(AssignmentMode.values, b.assignmentMode, AssignmentMode.manual),
      notifyChannel: _byName(NotifyChannel.values, b.notifyChannel, NotifyChannel.off),
      nearTurnAt: b.nearTurnAt,
    );

Service serviceOf(api.Service s) => Service(
      id: '${s.id}',
      businessId: '${s.businessId}',
      branchId: '${s.branchId}',
      name: s.name,
      avgMinutes: s.avgMinutes,
      price: s.price == null ? null : (s.price! == s.price!.roundToDouble() ? s.price!.round() : s.price),
      maxQueue: s.maxQueue,
      isActive: s.isActive,
      allowsAppointments: s.allowsAppointments,
      slotMinutes: s.slotMinutes,
      slotCapacity: s.slotCapacity,
    );

Counter counterOf(api.Counter c) => Counter(
      id: '${c.id}',
      businessId: '${c.businessId}',
      branchId: '${c.branchId}',
      name: c.name,
      serviceIds: {for (final id in c.serviceIds) '$id'},
      kind: _byName(CounterKind.values, c.kind, CounterKind.desk),
      status: _byName(CounterStatus.values, c.status, CounterStatus.closed),
      currentStaffId: c.currentStaffId?.toString(),
    );

Ticket ticketOf(api.Ticket t) => Ticket(
      id: '${t.id}',
      businessId: '${t.businessId}',
      branchId: '${t.branchId}',
      serviceId: '${t.serviceId}',
      kind: t.kind == 'appointment' ? TicketKind.appointment : TicketKind.queue,
      serviceDate: _date(t.serviceDate),
      tokenNo: t.tokenNo,
      status: TicketStatus.fromWire(t.status),
      counterId: t.counterId?.toString(),
      customerId: t.customerId?.toString(),
      // Report rows have neither: keep the domain invariant.
      walkInName: t.walkInName ?? (t.customerId == null ? '-' : null),
      walkInPhone: t.walkInPhone,
      preferredCounterId: t.preferredCounterId?.toString(),
      etaMinAtJoin: t.etaMinAtJoin,
      etaMaxAtJoin: t.etaMaxAtJoin,
      source: _byName(TicketSource.values, t.source, TicketSource.app),
      slotTime: _local(t.slotTime),
      priority: t.priority,
      urgentFlag: t.urgentFlag,
      queueEnteredAt: _local(t.queueEnteredAt),
      checkedInAt: _local(t.checkedInAt),
      calledAt: _local(t.calledAt),
      startedAt: _local(t.startedAt),
      completedAt: _local(t.completedAt),
      cancelledAt: _local(t.cancelledAt),
      heldUntil: _local(t.heldUntil),
    );

TicketPosition positionOf(api.TicketPosition p, DateTime fetchedAt) => TicketPosition(
      ticket: ticketOf(p.ticket),
      peopleAhead: p.peopleAhead,
      estimate: WaitEstimate(p.estimateMinMinutes, p.estimateMaxMinutes),
      fetchedAt: fetchedAt,
      serviceName: p.serviceName,
      counterName: p.counterName,
      requiresCheckIn: p.requiresCheckIn,
      noShowDeadline: _local(p.noShowDeadline),
      triageEnabled: p.triageEnabled,
      preferredCounterName: p.preferredCounterName,
    );

VisitRecord visitOf(api.VisitInfo v) => VisitRecord(
      ticket: ticketOf(v.ticket),
      businessName: v.businessName,
      branchName: v.branchName,
      serviceName: v.serviceName,
    );

BranchSummary summaryOf(api.BranchCard c, {double? lat, double? lng}) {
  final branch = branchOf(c.branch);
  final min = c.estimateMinMinutes, max = c.estimateMaxMinutes;
  return BranchSummary(
    business: businessOf(c.business),
    branch: branch,
    waitingCount: c.waitingCount,
    shortestWait: min == null || max == null ? null : WaitEstimate(min, max),
    // FR-28: computed here from the device location; never sent.
    distanceKm: lat == null || lng == null || branch.lat == null || branch.lng == null
        ? null
        : distanceKm(GeoPoint(lat, lng), GeoPoint(branch.lat!, branch.lng!)),
    openState: OpenState(
      _byName(OpenStatus.values, c.openStatus, OpenStatus.closed),
      _local(c.openChangesAt),
      breakNext: c.openBreakNext,
    ),
  );
}

BranchDetails detailsOf(api.BranchInfo i) {
  final schedule = decodeSchedule(i.scheduleJson);
  return BranchDetails(
    business: businessOf(i.business),
    branch: branchOf(i.branch),
    isOpenNow: i.isOpenNow,
    today: schedule.day(i.localWeekday),
    isHolidayToday: i.isHolidayToday,
    services: [
      for (final s in i.services)
        ServiceQueueInfo(
          service: serviceOf(s.service),
          waitingCount: s.waitingCount,
          openCounters: s.openCounters,
          estimate: WaitEstimate(s.estimateMinMinutes, s.estimateMaxMinutes),
          providers: [
            for (final p in s.providers)
              ProviderOption(
                counterId: '${p.counterId}',
                name: p.name,
                isOpen: p.isOpen,
                peopleAhead: p.peopleAhead,
                estimate: WaitEstimate(p.estimateMinMinutes, p.estimateMaxMinutes),
              ),
          ],
        ),
    ],
  );
}

SlotAvailability slotOf(api.SlotInfo s) => SlotAvailability(start: s.start.toLocal(), remaining: s.remaining);

StaffBranch staffBranchOf(api.StaffBranchInfo i) => StaffBranch(
      branch: branchOf(i.branch),
      business: businessOf(i.business),
      role: StaffRole.fromWire(i.role),
      canManageBeds: i.canManageBeds,
    );

BoardEntry boardEntryOf(api.BoardRow r) => BoardEntry(
      ticket: ticketOf(r.ticket),
      displayName: r.displayName,
      serviceName: r.serviceName,
      counterName: r.counterName,
      preferredCounterName: r.preferredCounterName,
    );

CounterDaySummary counterDayOf(api.CounterDay d) => CounterDaySummary(
      served: d.served,
      revenue: d.revenue == d.revenue.roundToDouble() ? d.revenue.round() : d.revenue,
      avgService: d.avgServiceSeconds == null ? null : Duration(seconds: d.avgServiceSeconds!),
    );

StaffMemberView staffMemberOf(api.StaffMember m) => StaffMemberView(
      phone: m.phone,
      name: m.name,
      role: StaffRole.fromWire(m.role),
      branchId: m.branchId?.toString(),
      isPending: m.isPending,
      canManageBeds: m.canManageBeds,
    );

String _token(int n) => n.toString().padLeft(3, '0');

OutboundMessage messageOf(api.OutboundMessage m) => OutboundMessage(
      id: '${m.id}',
      businessId: '${m.businessId}',
      branchId: '${m.branchId}',
      ticketId: '${m.ticketId}',
      tokenLabel: _token(m.tokenNo),
      channel: MessageChannel.values.firstWhere((c) => c.wire == m.channel, orElse: () => MessageChannel.push),
      type: MessageType.values.firstWhere((t) => t.wire == m.type, orElse: () => MessageType.confirmed),
      createdAt: m.createdAt.toLocal(),
      to: m.to,
      peopleAhead: m.peopleAhead,
      counterName: m.counterName,
      estimate: m.estimateMinMinutes == null || m.estimateMaxMinutes == null
          ? null
          : WaitEstimate(m.estimateMinMinutes!, m.estimateMaxMinutes!),
      status: _byName(MessageStatus.values, m.status, MessageStatus.sent),
    );

IssueReport issueOf(api.IssueReport r) => IssueReport(
      id: '${r.id}',
      businessId: '${r.businessId}',
      branchId: '${r.branchId}',
      ticketId: '${r.ticketId}',
      tokenLabel: _token(r.tokenNo),
      kind: IssueKind.values.firstWhere((k) => k.wire == r.kind, orElse: () => IssueKind.other),
      createdAt: r.createdAt.toLocal(),
      serviceName: r.serviceName,
      note: r.note,
    );

BusinessListing listingOf(api.BusinessListingInfo l) => BusinessListing(
      business: businessOf(l.business),
      ownerPhone: l.ownerPhone,
      branchName: l.branchName,
      address: l.address,
    );

PlatformOverview overviewOf(api.OverviewInfo o) => PlatformOverview(
      approvedBusinesses: o.approvedBusinesses,
      pendingApprovals: o.pendingApprovals,
      waitingNow: o.waitingNow,
      servedToday: o.servedToday,
      messagesToday: {
        for (final c in MessageChannel.values) c: ?o.messagesToday[c.wire],
      },
      businessesByType: {
        for (final t in BusinessType.values) t: ?o.businessesByType[t.name],
      },
      venues: [
        for (final v in o.venues)
          VenueLive(
            business: businessOf(v.business),
            branch: branchOf(v.branch),
            openCounters: v.openCounters,
            totalCounters: v.totalCounters,
            waiting: v.waiting,
            isOpenNow: v.isOpenNow,
            avgWaitMinutesToday: v.avgWaitMinutesToday,
          ),
      ],
    );

DisplayBoard displayOf(api.DisplayInfo d) => DisplayBoard(
      businessName: d.businessName,
      branchName: d.branchName,
      nowServing: [
        for (final s in d.nowServing)
          ServingSlot(tokenLabel: _token(s.tokenNo), counterName: s.counterName, isCalled: s.isCalled),
      ],
      upNext: [for (final n in d.upNext) _token(n)],
      waitingCount: d.waitingCount,
      isOpen: d.isOpen,
      checkInPayload: d.checkInPayload,
    );

Ward wardOf(api.Ward w) => Ward(
      id: '${w.id}',
      businessId: '${w.businessId}',
      branchId: '${w.branchId}',
      name: w.name,
      type: _byName(WardType.values, w.type, WardType.other),
    );

Bed bedOf(api.Bed b) => Bed(
      id: '${b.id}',
      businessId: '${b.businessId}',
      wardId: '${b.wardId}',
      label: b.label,
      status: BedStatus.fromWire(b.status),
    );

WardView wardViewOf(api.WardInfo w) => WardView(
      ward: wardOf(w.ward),
      beds: [
        for (final b in w.beds)
          BedView(
            bed: bedOf(b.bed),
            ticketId: b.ticketId?.toString(),
            patientName: b.patientName,
            since: _local(b.since),
            triage: b.triage,
            reservedForTicketId: b.reservedForTicketId?.toString(),
            reservedForName: b.reservedForName,
          ),
      ],
      waitlist: [
        for (final e in w.waitlist)
          WaitlistView(
            entryId: '${e.entryId}',
            ticketId: '${e.ticketId}',
            name: e.name,
            priority: e.priority,
            addedAt: e.addedAt.toLocal(),
            offeredBedLabel: e.offeredBedLabel,
          ),
      ],
    );

AdmissionCandidate candidateOf(api.CandidateInfo c) => AdmissionCandidate(
      ticketId: '${c.ticketId}',
      name: c.name,
      tokenLabel: _token(c.tokenNo),
      priority: c.priority,
      serviceName: c.serviceName,
    );

/// Reports are built here with queue_domain's buildReport (the same
/// function the demo backend runs) from the server's rows (ADR-043).
BranchReport reportOf(api.ReportData r, {required DateTime from, required DateTime to, required DateTime now}) {
  final services = r.services.map(serviceOf).toList();
  final report = buildReport(
    r.tickets.map(ticketOf),
    from: from,
    to: to,
    serviceNames: {for (final s in services) s.id: s.name},
    servicePrices: {for (final s in services) if (s.price != null) s.id: s.price!},
    serviceMinutes: {for (final s in services) s.id: s.avgMinutes},
    counterNames: {for (final c in r.counters) '${c.id}': c.name},
  );
  if (!r.hasBeds) return report;
  return report.withBeds(computeBedOccupancy(
    [for (final s in r.stays) (start: s.startedAt.toLocal(), end: _local(s.endedAt))],
    bedCount: r.bedCount,
    from: from,
    to: to,
    now: now,
  ));
}

/// Server errors → AppFailure (ARCHITECTURE.md §3).
AppFailure failureOf(Object e) => switch (e) {
      AppFailure() => e,
      api.AppException(:final code, :final message) => AppFailure(AppErrorCode.fromWire(code), message),
      api.ServerpodClientException(:final statusCode) when statusCode == 401 || statusCode == 403 =>
        const AppFailure(AppErrorCode.forbidden),
      api.ServerpodClientException() => const AppFailure(AppErrorCode.network),
      api.MethodStreamException() => const AppFailure(AppErrorCode.network),
      _ when isNetworkError(e) => const AppFailure(AppErrorCode.network),
      _ => AppFailure(AppErrorCode.unknown, '$e'),
    };
