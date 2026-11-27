import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/queue_rules.dart';
import 'package:queue/core/domain/ticket_status.dart';

Ticket _t({TicketStatus status = TicketStatus.called, DateTime? calledAt, String customer = 'c', String biz = 'b'}) =>
    Ticket(
      id: 'x${calledAt?.millisecondsSinceEpoch}',
      businessId: biz,
      branchId: 'br',
      serviceId: 's',
      kind: TicketKind.queue,
      serviceDate: DateTime(2026, 11, 27),
      tokenNo: 1,
      status: status,
      customerId: customer,
      calledAt: calledAt,
    );

void main() {
  group('CheckInPayload (FR-15)', () {
    test('round trip', () {
      const p = CheckInPayload('br-1', 'AB12CD');
      final parsed = CheckInPayload.parse(p.encode())!;
      expect(parsed.branchId, 'br-1');
      expect(parsed.code, 'AB12CD');
    });

    test('typed code uses the fallback branch and is upper-cased', () {
      final p = CheckInPayload.parse(' ab12cd ', fallbackBranchId: 'br-9')!;
      expect((p.branchId, p.code), ('br-9', 'AB12CD'));
    });

    test('garbage is rejected', () {
      expect(CheckInPayload.parse('hello world', fallbackBranchId: 'b'), isNull);
      expect(CheckInPayload.parse('queue:checkin:br-1:'), isNull);
      expect(CheckInPayload.parse('AB12CD'), isNull, reason: 'no branch to fall back to');
    });
  });

  group('no-show (FR-16)', () {
    final called = DateTime(2026, 11, 27, 10);

    test('deadline only for CALLED tickets', () {
      expect(noShowDeadline(_t(calledAt: called), 10), DateTime(2026, 11, 27, 10, 10));
      expect(noShowDeadline(_t(status: TicketStatus.inService, calledAt: called), 10), isNull);
    });

    test('overdue at the deadline, not before', () {
      expect(isOverdueNoShow(_t(calledAt: called), 10, DateTime(2026, 11, 27, 10, 9, 59)), isFalse);
      expect(isOverdueNoShow(_t(calledAt: called), 10, DateTime(2026, 11, 27, 10, 10)), isTrue);
    });

    test('recent no-shows count per customer, per business, within 30 days', () {
      final now = DateTime(2026, 11, 27);
      final tickets = [
        _t(status: TicketStatus.noShow, calledAt: DateTime(2026, 11, 20)),
        _t(status: TicketStatus.noShow, calledAt: DateTime(2026, 11, 1)),
        _t(status: TicketStatus.noShow, calledAt: DateTime(2026, 10, 1)), // too old
        _t(status: TicketStatus.noShow, calledAt: DateTime(2026, 11, 20), biz: 'other'),
        _t(status: TicketStatus.noShow, calledAt: DateTime(2026, 11, 20), customer: 'someone'),
        _t(status: TicketStatus.completed, calledAt: DateTime(2026, 11, 20)),
      ];
      expect(recentNoShows(tickets, 'c', 'b', now), 2);
    });
  });
}
