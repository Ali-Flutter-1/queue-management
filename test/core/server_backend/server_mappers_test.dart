import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/roles.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/server_backend/server_mappers.dart';
import 'package:queue_client/queue_client.dart' as api;

void main() {
  final now = DateTime.utc(2026, 12, 11, 9);
  final ticket = api.Ticket(
    id: 7,
    businessId: 1,
    branchId: 2,
    serviceId: 3,
    customerId: 40,
    counterId: 5,
    source: 'app',
    kind: 'queue',
    serviceDate: DateTime.utc(2026, 12, 11),
    tokenNo: 12,
    status: 'CALLED',
    queueEnteredAt: now,
    calledAt: now,
    etaMinAtJoin: 10,
    etaMaxAtJoin: 20,
    createdAt: now,
  );

  test('tickets keep every field, with string ids and enums', () {
    final t = ticketOf(ticket);
    expect(t.id, '7');
    expect(t.branchId, '2');
    expect(t.counterId, '5');
    expect(t.customerId, '40');
    expect(t.status, TicketStatus.called);
    expect(t.source, TicketSource.app);
    expect(t.kind, TicketKind.queue);
    expect(t.tokenLabel, '012');
    expect(t.etaMaxAtJoin, 20);
  });

  test('session carries roles; business gets default modules for its type', () {
    final s = sessionOf(api.MeInfo(
      userId: 40,
      phone: '03000000001',
      isPlatformAdmin: false,
      memberships: [api.StaffAt(businessId: 1, role: 'business_admin', canManageBeds: false)],
    ));
    expect(s.userId, '40');
    expect(s.membershipFor('1')!.role, StaffRole.businessAdmin);

    final b = businessOf(api.Business(
        id: 1, name: 'H', slug: 'h', type: 'hospital', status: 'approved', createdAt: now));
    expect(b.status, BusinessStatus.approved);
    expect(b.has(BusinessModule.beds), isTrue);
    expect(businessOf(b2(now)).type, BusinessType.other, reason: 'unknown type falls back');
  });

  test('search cards get a distance when the device location is known', () {
    final card = api.BranchCard(
      business: b2(now),
      branch: api.Branch(businessId: 1, name: 'G', address: 'A', lat: 31.52, lng: 74.35),
      waitingCount: 2,
      estimateMinMinutes: 5,
      estimateMaxMinutes: 15,
      openStatus: 'open',
      openBreakNext: false,
    );
    expect(summaryOf(card).distanceKm, isNull);
    expect(summaryOf(card, lat: 31.52, lng: 74.35).distanceKm, closeTo(0, 0.001));
    expect(summaryOf(card).shortestWait!.maxMinutes, 15);
  });

  test('times become local; serviceDate keeps its calendar day', () {
    final t = ticketOf(ticket.copyWith(serviceDate: DateTime.utc(2026, 12, 11)));
    expect(t.serviceDate, DateTime(2026, 12, 11));
    expect(t.calledAt!.isUtc, isFalse);
    expect(t.calledAt, now.toLocal());
  });

  test('reports are built locally from server rows, with bed occupancy', () {
    final svc = api.Service(id: 3, businessId: 1, branchId: 2, name: 'Haircut', avgMinutes: 20, price: 800);
    final done = ticket.copyWith(status: 'COMPLETED', startedAt: now, completedAt: now.add(const Duration(minutes: 20)));
    final r = reportOf(
      api.ReportData(
        tickets: [done],
        services: [svc],
        counters: [],
        hasBeds: true,
        bedCount: 2,
        stays: [api.StaySpan(startedAt: now.subtract(const Duration(hours: 1)))],
      ),
      from: DateTime(2026, 12, 11),
      to: DateTime(2026, 12, 11),
      now: now.toLocal(),
    );
    expect(r.served, 1);
    expect(r.beds, isNotNull);
  });

  test('server errors become AppFailures', () {
    expect(failureOf(api.AppException(code: 'QUEUE_EMPTY')).code, AppErrorCode.queueEmpty);
    expect(failureOf(api.AppException(code: 'SOMETHING_NEW')).code, AppErrorCode.unknown);
    expect(failureOf(const api.ServerpodClientException('x', 401)).code, AppErrorCode.forbidden);
    expect(failureOf(const api.ServerpodClientException('x', -1)).code, AppErrorCode.network);
    expect(() => serverId('fake-id'), throwsA(isA<AppFailure>()));
    expect(serverId('42'), 42);
  });
}

api.Business b2(DateTime now) =>
    api.Business(id: 1, name: 'X', slug: 'x', type: 'spaceship', status: 'approved', createdAt: now);
