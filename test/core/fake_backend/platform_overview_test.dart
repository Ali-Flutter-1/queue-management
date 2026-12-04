import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/notifications.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/errors/app_failure.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

void main() {
  late FakeBackend backend;
  var n = 0;
  String key() => 'k${n++}';
  setUp(() => backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12)));
  tearDown(() => backend.dispose());

  test('platform admins only', () async {
    await backend.verifyOtp(fakeStaffPhone, fakeOtpCode);
    expect(backend.overview(), throwsA(isA<AppFailure>().having((f) => f.code, 'code', AppErrorCode.forbidden)));
  });

  test('counts across tenants: venues, waiting, served, messages, types, pending', () async {
    final servedBefore = (await backend.actAs(fakeAdminPhone, () => backend.overview())).servedToday;
    await backend.joinAsGuest(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-haircut', name: 'A', phone: '03117777777', idempotencyKey: key());
    await backend.actAs(fakeStaffPhone, () async {
      final t = await backend.callNext('ctr-1', idempotencyKey: key());
      await backend.act(t.id, TicketAction.start, idempotencyKey: key());
      await backend.act(t.id, TicketAction.complete, idempotencyKey: key());
    });
    final pendingBefore = (await backend.actAs(fakeAdminPhone, () => backend.overview())).pendingApprovals;
    await backend.verifyOtp('03118888888', fakeOtpCode);
    await backend.registerBusiness(
        name: 'New', type: BusinessType.salon, branchName: 'X', address: 'Y', idempotencyKey: key());

    final o = await backend.actAs(fakeAdminPhone, () => backend.overview());
    expect(o.approvedBusinesses, 3);
    expect(o.pendingApprovals, pendingBefore + 1);
    expect(o.servedToday, servedBefore + 1);
    final fade = o.venues.singleWhere((v) => v.branch.id == FakeBackend.demoBranchId);
    expect(fade.waiting, 2, reason: '2 seeded + guest − 1 served');
    expect(fade.totalCounters, 2);
    expect(fade.avgWaitMinutesToday, isNotNull);
    expect(o.waitingNow, o.venues.fold(0, (a, v) => a + v.waiting));
    expect(o.venues.any((v) => v.business.status != BusinessStatus.approved), isFalse);
    expect(o.messagesToday[MessageChannel.whatsapp], 1, reason: 'the guest\'s "confirmed"; a seeded walk-in was called first');
    expect(o.businessesByType.values.fold(0, (a, b) => a + b), 3);
  });
}
