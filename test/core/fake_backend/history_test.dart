import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/ticket_status.dart';
import 'package:queue/core/fake_backend/fake_backend.dart';

void main() {
  var n = 0;
  String key() => 'k${n++}';

  test('myHistory: only my finished tickets, newest first', () async {
    var now = DateTime(2026, 11, 25, 12);
    final backend = FakeBackend(clock: () => now);
    addTearDown(backend.dispose);

    await backend.verifyOtp('03001111111', fakeOtpCode);
    final first = await backend.joinQueue(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-beard', idempotencyKey: key());
    await backend.cancel(first.id, idempotencyKey: key());
    now = now.add(const Duration(minutes: 10));
    final second = await backend.joinQueue(
        branchId: FakeBackend.demoBranchId, serviceId: 'svc-beard', idempotencyKey: key());
    expect((await backend.myHistory()).map((v) => v.ticket.id), [first.id], reason: 'active tickets are not history');

    await backend.actAs('03002222222', () async {
      final other = await backend.joinQueue(
          branchId: FakeBackend.clinicBranchId, serviceId: 'svc-opd', idempotencyKey: key());
      await backend.cancel(other.id, idempotencyKey: key());
    });
    await backend.cancel(second.id, idempotencyKey: key());

    final mine = await backend.myHistory();
    expect(mine.map((v) => v.ticket.id), [second.id, first.id]);
    expect(mine.first.businessName, 'Fade Barbers');
    expect(mine.first.branchName, 'Gulberg');
    expect(mine.first.ticket.status, TicketStatus.cancelled);
  });

  test('demo customer has past visits when history is seeded', () async {
    final backend = FakeBackend(clock: () => DateTime(2026, 11, 25, 12), seedHistory: true);
    addTearDown(backend.dispose);
    await backend.verifyOtp(fakeCustomerPhone, fakeOtpCode);
    final mine = await backend.myHistory();
    expect(mine.length, greaterThan(3));
    expect(mine.any((v) => v.ticket.status == TicketStatus.completed), isTrue);
  });
}
