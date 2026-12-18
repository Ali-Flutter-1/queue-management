import 'dart:async';

import 'package:queue_client/queue_client.dart' as api;
import 'package:serverpod_auth_core_flutter/serverpod_auth_core_flutter.dart';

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
import '../domain/appointments.dart';
import '../domain/entities.dart';
import '../domain/hospital.dart';
import '../domain/issue_report.dart';
import '../domain/notifications.dart';
import '../domain/reports.dart';
import '../domain/roles.dart';
import '../domain/schedule.dart';
import '../domain/ticket_status.dart';
import '../errors/app_failure.dart';
import '../realtime/realtime_client.dart';
import 'server_mappers.dart';

/// Every repository, backed by the Serverpod server (ADR-042, ADR-043).
/// The server decides; this class only maps types and errors.
class ServerBackend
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
  /// [storage] keeps the sign-in; the default is the device's secure storage.
  /// Tests pass an in-memory one.
  ServerBackend(String serverUrl, {ClientAuthSuccessStorage? storage}) : client = api.Client(serverUrl) {
    client.authSessionManager = FlutterAuthSessionManager(storage: storage);
  }

  final api.Client client;
  var _version = 0;

  /// Runs a server call and maps its errors to AppFailure.
  Future<T> _call<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw failureOf(e);
    }
  }

  Future<Ticket> _t(Future<api.Ticket> Function() run) => _call(() async => ticketOf(await run()));

  Future<Bed> _b(Future<api.Bed> Function() run) => _call(() async => bedOf(await run()));

  // --------------------------------------------------------------- auth

  @override
  Future<void> requestOtp(String phone) => _call(() => client.phoneAuth.requestCode(phone));

  @override
  Future<Session> verifyOtp(String phone, String code) => _call(() async {
        final success = await client.phoneAuth.verifyCode(phone, code);
        await client.auth.updateSignedInUser(success);
        return sessionOf(await client.account.me());
      });

  @override
  Future<Session?> currentSession() async {
    await client.auth.initialize();
    if (!client.auth.isAuthenticated) return null;
    try {
      return sessionOf(await client.account.me());
    } catch (e) {
      final f = failureOf(e);
      if (f.code == AppErrorCode.network) throw f;
      await client.auth.updateSignedInUser(null);
      return null;
    }
  }

  /// Signing out always works on this device, even offline: if the server
  /// can't be told, the local session is still cleared.
  @override
  Future<void> signOut() async {
    try {
      await client.auth.signOutDevice();
    } catch (_) {
      await client.auth.updateSignedInUser(null);
    }
  }

  // ---------------------------------------------------------- discovery

  @override
  Future<List<BranchSummary>> search({String? query, BusinessType? category, double? lat, double? lng}) =>
      _call(() async {
        final out = [
          for (final c in await client.discovery.search(query, category?.name)) summaryOf(c, lat: lat, lng: lng),
        ];
        if (lat != null && lng != null) {
          out.sort((a, b) => (a.distanceKm ?? double.infinity).compareTo(b.distanceKm ?? double.infinity));
        }
        return out;
      });

  @override
  Future<BranchDetails> branchDetails(String branchId) =>
      _call(() async => detailsOf(await client.discovery.branchDetails(serverId(branchId))));

  /// Newest first, as the server sends them.
  @override
  Future<List<BranchSummary>> savedPlaces({double? lat, double? lng}) =>
      _call(() async => [for (final c in await client.queue.savedPlaces()) summaryOf(c, lat: lat, lng: lng)]);

  @override
  Future<void> setSaved(String branchId, bool saved, {required String idempotencyKey}) =>
      _call(() => client.queue.setSaved(serverId(branchId), saved));

  // ------------------------------------------------------------ tickets

  @override
  Future<Ticket> joinQueue({
    required String branchId,
    required String serviceId,
    String? preferredCounterId,
    required String idempotencyKey,
  }) =>
      _t(() => client.queue.joinQueue(
          serverId(branchId), serverId(serviceId), serverIdOrNull(preferredCounterId), idempotencyKey));

  @override
  Future<Ticket> cancel(String ticketId, {required String idempotencyKey}) =>
      _t(() => client.queue.cancel(serverId(ticketId), idempotencyKey));

  @override
  Future<List<SlotAvailability>> slots({required String branchId, required String serviceId, required DateTime date}) =>
      _call(() async =>
          [for (final s in await client.queue.slots(serverId(branchId), serverId(serviceId), date)) slotOf(s)]);

  @override
  Future<Ticket> bookAppointment({
    required String branchId,
    required String serviceId,
    required DateTime slotStart,
    required String idempotencyKey,
  }) =>
      _t(() => client.queue.bookAppointment(serverId(branchId), serverId(serviceId), slotStart, idempotencyKey));

  @override
  Future<Ticket> reschedule(String ticketId, DateTime slotStart, {required String idempotencyKey}) =>
      _t(() => client.queue.reschedule(serverId(ticketId), slotStart, idempotencyKey));

  @override
  Future<List<Ticket>> myActiveTickets() =>
      _call(() async => [for (final t in await client.queue.myActiveTickets()) ticketOf(t)]);

  @override
  Future<List<VisitRecord>> myHistory({int limit = 50}) =>
      _call(() async => [for (final v in await client.queue.myHistory(limit)) visitOf(v)]);

  @override
  Future<Ticket> checkIn(String ticketId, String code, {required String idempotencyKey}) =>
      _t(() => client.queue.checkIn(serverId(ticketId), code, idempotencyKey));

  @override
  Future<TicketPosition> position(String ticketId) =>
      _call(() async => positionOf(await client.queue.position(serverId(ticketId)), DateTime.now()));

  @override
  Future<Ticket> flagUrgent(String ticketId, {required String idempotencyKey}) =>
      _t(() => client.queue.flagUrgent(serverId(ticketId), idempotencyKey));

  @override
  Future<Ticket> pushBack(String ticketId, {required String idempotencyKey}) =>
      _t(() => client.queue.pushBack(serverId(ticketId), idempotencyKey));

  @override
  Future<void> reportIssue(String ticketId, IssueKind kind, {String? note, required String idempotencyKey}) =>
      _call(() => client.queue.reportIssue(serverId(ticketId), kind.wire, note, idempotencyKey));

  // ------------------------------------------------------- public / web

  @override
  Future<BranchDetails> businessPage(String slug) =>
      _call(() async => detailsOf(await client.discovery.businessPage(slug)));

  @override
  Future<GuestTicket> joinAsGuest({
    required String branchId,
    required String serviceId,
    required String name,
    String? phone,
    String? preferredCounterId,
    required String idempotencyKey,
  }) =>
      _call(() async {
        final g = await client.guest.join(serverId(branchId), serverId(serviceId), name, phone,
            serverIdOrNull(preferredCounterId), idempotencyKey);
        return GuestTicket(ticket: ticketOf(g.ticket), accessToken: g.accessToken);
      });

  @override
  Future<TicketPosition> guestPosition(String ticketId, String accessToken) =>
      _call(() async => positionOf(await client.guest.position(serverId(ticketId), accessToken), DateTime.now()));

  @override
  Future<Ticket> guestCancel(String ticketId, String accessToken, {required String idempotencyKey}) =>
      _t(() => client.guest.cancel(serverId(ticketId), accessToken, idempotencyKey));

  @override
  Future<void> guestReportIssue(String ticketId, String accessToken, IssueKind kind,
          {String? note, required String idempotencyKey}) =>
      _call(() => client.guest.reportIssue(serverId(ticketId), accessToken, kind.wire, note, idempotencyKey));

  @override
  Future<Ticket> guestCheckIn(String ticketId, String accessToken, String code, {required String idempotencyKey}) =>
      _t(() => client.guest.checkIn(serverId(ticketId), accessToken, code, idempotencyKey));

  @override
  Future<Ticket> guestPushBack(String ticketId, String accessToken, {required String idempotencyKey}) =>
      _t(() => client.guest.pushBack(serverId(ticketId), accessToken, idempotencyKey));

  @override
  Future<DisplayBoard> displayBoard(String branchId, String displayToken) =>
      _call(() async => displayOf(await client.guest.displayBoard(serverId(branchId), displayToken)));

  // -------------------------------------------------------------- staff

  @override
  Future<List<StaffBranch>> myBranches() =>
      _call(() async => [for (final b in await client.staffQueue.myBranches()) staffBranchOf(b)]);

  @override
  Future<List<Service>> services(String branchId) =>
      _call(() async => [for (final s in await client.staffQueue.services(serverId(branchId))) serviceOf(s)]);

  @override
  Future<List<Counter>> counters(String branchId) =>
      _call(() async => [for (final c in await client.staffQueue.counters(serverId(branchId))) counterOf(c)]);

  @override
  Future<CounterDaySummary> counterToday(String counterId) =>
      _call(() async => counterDayOf(await client.staffQueue.counterToday(serverId(counterId))));

  @override
  Future<List<BoardEntry>> board(String branchId) =>
      _call(() async => [for (final r in await client.staffQueue.board(serverId(branchId))) boardEntryOf(r)]);

  @override
  Future<Counter> setCounterStatus(String counterId, CounterStatus status, {required String idempotencyKey}) =>
      _call(() async => counterOf(await client.staffQueue.setCounterStatus(serverId(counterId), status.name, idempotencyKey)));

  @override
  Future<Ticket> callNext(String counterId, {required String idempotencyKey}) =>
      _t(() => client.staffQueue.callNext(serverId(counterId), idempotencyKey));

  @override
  Future<Ticket> callTicket(String counterId, String ticketId, {required String idempotencyKey}) =>
      _t(() => client.staffQueue.callTicket(serverId(counterId), serverId(ticketId), idempotencyKey));

  @override
  Future<Ticket> act(String ticketId, TicketAction action, {required String idempotencyKey}) =>
      _t(() => client.staffQueue.act(serverId(ticketId), action.wire, idempotencyKey));

  @override
  Future<Ticket> transfer(String ticketId, {required String toServiceId, required String idempotencyKey}) =>
      _t(() => client.staffQueue.transfer(serverId(ticketId), serverId(toServiceId), idempotencyKey));

  @override
  Future<Ticket> addWalkIn({
    required String branchId,
    required String serviceId,
    required String name,
    String? phone,
    String? preferredCounterId,
    required String idempotencyKey,
  }) =>
      _t(() => client.staffQueue.addWalkIn(
          serverId(branchId), serverId(serviceId), name, phone, serverIdOrNull(preferredCounterId), idempotencyKey));

  @override
  Future<Ticket> setPriority(String ticketId, int level, {required String idempotencyKey}) =>
      _t(() => client.staffQueue.setPriority(serverId(ticketId), level, idempotencyKey));

  // ------------------------------------------------------ business setup

  @override
  Future<Business> registerBusiness({
    required String name,
    required BusinessType type,
    required String branchName,
    required String address,
    double? lat,
    double? lng,
    required String idempotencyKey,
  }) =>
      _call(() async => businessOf(
          await client.setup.registerBusiness(name, type.name, branchName, address, lat, lng, idempotencyKey)));

  @override
  Future<Branch> saveBranchLocation(String branchId,
          {required String address, double? lat, double? lng, required String idempotencyKey}) =>
      _call(() async =>
          branchOf(await client.setup.saveBranchLocation(serverId(branchId), address, lat, lng, idempotencyKey)));

  @override
  Future<List<Business>> myAdminBusinesses() =>
      _call(() async => [for (final b in await client.setup.myAdminBusinesses()) businessOf(b)]);

  @override
  Future<List<Branch>> branchesOf(String businessId) =>
      _call(() async => [for (final b in await client.setup.branchesOf(serverId(businessId))) branchOf(b)]);

  @override
  Future<List<Service>> servicesOf(String branchId) =>
      _call(() async => [for (final s in await client.setup.servicesOf(serverId(branchId))) serviceOf(s)]);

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
  }) =>
      _call(() async => serviceOf(await client.setup.saveService(
            api.Service(
              id: serverIdOrNull(id),
              // The server sets the tenant from the branch.
              businessId: 0,
              branchId: serverId(branchId),
              name: name,
              avgMinutes: avgMinutes,
              price: price?.toDouble(),
              maxQueue: maxQueue,
              isActive: isActive,
              allowsAppointments: allowsAppointments,
              slotMinutes: slotMinutes,
              slotCapacity: slotCapacity,
            ),
            idempotencyKey,
          )));

  @override
  Future<List<Counter>> countersOf(String branchId) =>
      _call(() async => [for (final c in await client.setup.countersOf(serverId(branchId))) counterOf(c)]);

  @override
  Future<Counter> saveCounter({
    String? id,
    required String branchId,
    required String name,
    required CounterKind kind,
    required Set<String> serviceIds,
    required String idempotencyKey,
  }) =>
      _call(() async => counterOf(await client.setup.saveCounter(serverIdOrNull(id), serverId(branchId), name,
          kind.name, [for (final s in serviceIds) serverId(s)], idempotencyKey)));

  @override
  Future<BranchSchedule> scheduleOf(String branchId) =>
      _call(() async => decodeSchedule(await client.setup.scheduleOf(serverId(branchId))));

  @override
  Future<BranchSchedule> saveSchedule(String branchId, BranchSchedule schedule, {required String idempotencyKey}) =>
      _call(() async =>
          decodeSchedule(await client.setup.saveSchedule(serverId(branchId), encodeSchedule(schedule), idempotencyKey)));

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
  }) =>
      _call(() async => branchOf(await client.setup.saveBranchSettings(serverId(branchId), requireCheckIn,
          noShowMinutes, customerChoosesStaff, assignmentMode?.name, notifyChannel?.name, nearTurnAt, idempotencyKey)));

  @override
  Future<List<OutboundMessage>> messageLog(String branchId, {required DateTime from, required DateTime to}) =>
      _call(() async => [for (final m in await client.setup.messageLog(serverId(branchId), from, to)) messageOf(m)]);

  @override
  Future<Business> savePublicProfile(String businessId,
          {required String slug, required bool listedInDiscovery, required String idempotencyKey}) =>
      _call(() async => businessOf(
          await client.setup.savePublicProfile(serverId(businessId), slug, listedInDiscovery, idempotencyKey)));

  @override
  Future<String> displayToken(String branchId) => _call(() => client.setup.displayToken(serverId(branchId)));

  @override
  Future<String> rotateDisplayToken(String branchId, {required String idempotencyKey}) =>
      _call(() => client.setup.rotateDisplayToken(serverId(branchId), idempotencyKey));

  @override
  Future<List<StaffMemberView>> staffOf(String businessId) =>
      _call(() async => [for (final m in await client.setup.staffOf(serverId(businessId))) staffMemberOf(m)]);

  @override
  Future<void> inviteStaff({
    required String businessId,
    required String phone,
    required StaffRole role,
    String? branchId,
    bool canManageBeds = false,
    required String idempotencyKey,
  }) =>
      _call(() => client.setup.inviteStaff(
          serverId(businessId), phone, role.wire, serverIdOrNull(branchId), canManageBeds, idempotencyKey));

  @override
  Future<void> removeStaff({required String businessId, required String phone, required String idempotencyKey}) =>
      _call(() => client.setup.removeStaff(serverId(businessId), phone, idempotencyKey));

  // ------------------------------------------------------ platform admin

  @override
  Future<List<BusinessListing>> businesses({BusinessStatus? status}) =>
      _call(() async => [for (final b in await client.admin.businesses(status?.name)) listingOf(b)]);

  @override
  Future<PlatformOverview> overview() => _call(() async => overviewOf(await client.admin.overview()));

  @override
  Future<Business> setBusinessStatus(String businessId, BusinessStatus status, {required String idempotencyKey}) =>
      _call(() async =>
          businessOf(await client.admin.setBusinessStatus(serverId(businessId), status.name, idempotencyKey)));

  // ------------------------------------------------------------ reports

  @override
  Future<BranchReport> branchReport(String branchId, {required DateTime from, required DateTime to}) =>
      _call(() async => reportOf(await client.report.reportData(serverId(branchId), from, to),
          from: from, to: to, now: DateTime.now()));

  @override
  Future<List<IssueReport>> customerReports(String branchId, {required DateTime from, required DateTime to}) =>
      _call(() async =>
          [for (final r in await client.report.customerReports(serverId(branchId), from, to)) issueOf(r)]);

  // --------------------------------------------------------------- beds

  @override
  Future<List<WardView>> bedBoard(String branchId) =>
      _call(() async => [for (final w in await client.bed.bedBoard(serverId(branchId))) wardViewOf(w)]);

  @override
  Future<List<AdmissionCandidate>> admissionCandidates(String branchId) =>
      _call(() async => [for (final c in await client.bed.admissionCandidates(serverId(branchId))) candidateOf(c)]);

  @override
  Future<Ward> saveWard(
          {String? id,
          required String branchId,
          required String name,
          required WardType type,
          required String idempotencyKey}) =>
      _call(() async =>
          wardOf(await client.bed.saveWard(serverIdOrNull(id), serverId(branchId), name, type.name, idempotencyKey)));

  @override
  Future<Bed> addBed({required String wardId, required String label, required String idempotencyKey}) =>
      _b(() => client.bed.addBed(serverId(wardId), label, idempotencyKey));

  @override
  Future<Bed> assignBed(String bedId, String ticketId, {required String idempotencyKey}) =>
      _b(() => client.bed.assignBed(serverId(bedId), serverId(ticketId), idempotencyKey));

  @override
  Future<Bed> releaseBed(String bedId, {required String idempotencyKey}) =>
      _b(() => client.bed.releaseBed(serverId(bedId), idempotencyKey));

  @override
  Future<Bed> transferBed(String fromBedId, String toBedId, {required String idempotencyKey}) =>
      _b(() => client.bed.transferBed(serverId(fromBedId), serverId(toBedId), idempotencyKey));

  @override
  Future<Bed> markBedCleaned(String bedId, {required String idempotencyKey}) =>
      _b(() => client.bed.markBedCleaned(serverId(bedId), idempotencyKey));

  @override
  Future<Bed> setBedMaintenance(String bedId, bool inMaintenance, {required String idempotencyKey}) =>
      _b(() => client.bed.setBedMaintenance(serverId(bedId), inMaintenance, idempotencyKey));

  @override
  Future<void> addToWaitlist(String wardId, String ticketId, {required String idempotencyKey}) =>
      _call(() => client.bed.addToWaitlist(serverId(wardId), serverId(ticketId), idempotencyKey));

  @override
  Future<void> removeFromWaitlist(String entryId, {required String idempotencyKey}) =>
      _call(() => client.bed.removeFromWaitlist(serverId(entryId), idempotencyKey));

  @override
  Future<Bed> reserveBed(String bedId, String ticketId, {required String idempotencyKey}) =>
      _b(() => client.bed.reserveBed(serverId(bedId), serverId(ticketId), idempotencyKey));

  @override
  Future<Bed> cancelReservation(String bedId, {required String idempotencyKey}) =>
      _b(() => client.bed.cancelReservation(serverId(bedId), idempotencyKey));

  // ----------------------------------------------------------- realtime

  /// Server events mean "refetch" (ADR-007). Public, so signed-out pages
  /// (display, guest ticket) update live too. If the stream drops it just
  /// ends: screens keep their last data (NFR-7).
  @override
  Stream<BranchEvent> watchBranch(String branchId) {
    final id = int.tryParse(branchId);
    if (id == null) return const Stream.empty();
    return client.discovery
        .watchBranch(id)
        .map<BranchEvent>((_) => QueueUpdated(branchId, ++_version, serviceId: ''))
        .handleError((Object _) {});
  }
}
