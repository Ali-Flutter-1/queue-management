import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/entities.dart';
import 'package:queue/core/domain/queue_rules.dart';
import 'package:queue/core/domain/ticket_status.dart';

final _day = DateTime(2026, 11, 27);
final _now = DateTime(2026, 11, 27, 12);

Ticket _t(
  int token, {
  int priority = defaultPriority,
  DateTime? entered,
  DateTime? slot,
  TicketStatus status = TicketStatus.waiting,
  String serviceId = 'svc',
  DateTime? checkedIn,
}) =>
    Ticket(
      id: 't$token',
      businessId: 'b',
      branchId: 'br',
      serviceId: serviceId,
      kind: slot == null ? TicketKind.queue : TicketKind.appointment,
      serviceDate: _day,
      tokenNo: token,
      status: status,
      walkInName: 'x',
      priority: priority,
      slotTime: slot,
      queueEnteredAt: entered ?? DateTime(2026, 11, 27, 9, token),
      checkedInAt: checkedIn,
    );

List<int> _order(List<Ticket> ts) => sortForCall(ts, _now).map((t) => t.tokenNo).toList();

void main() {
  group('call order (FLOW.md §3)', () {
    test('first come first served by default', () {
      expect(_order([_t(3), _t(1), _t(2)]), [1, 2, 3]);
    });

    test('more urgent triage level goes first', () {
      expect(_order([_t(1), _t(2, priority: 1), _t(3, priority: 2)]), [2, 3, 1]);
    });

    test('due appointment beats walk-in of same priority, future one does not', () {
      final due = _t(5, slot: DateTime(2026, 11, 27, 11, 30), entered: DateTime(2026, 11, 27, 11, 50));
      final future = _t(6, slot: DateTime(2026, 11, 27, 13), entered: DateTime(2026, 11, 27, 8));
      expect(_order([_t(1), due, future]), [5, 6, 1]);
    });

    test('triage still beats a due appointment', () {
      final due = _t(5, slot: DateTime(2026, 11, 27, 11));
      expect(_order([due, _t(9, priority: 1)]), [9, 5]);
    });

    test('token number breaks exact ties', () {
      final at = DateTime(2026, 11, 27, 10);
      expect(_order([_t(8, entered: at), _t(7, entered: at)]), [7, 8]);
    });

    test('candidates: waiting, matching service, checked in when required', () {
      final services = {'svc'};
      expect(isCallCandidate(_t(1), serviceIds: services, requireCheckIn: false), isTrue);
      expect(isCallCandidate(_t(1, status: TicketStatus.called), serviceIds: services, requireCheckIn: false), isFalse);
      expect(isCallCandidate(_t(1, serviceId: 'other'), serviceIds: services, requireCheckIn: false), isFalse);
      expect(isCallCandidate(_t(1), serviceIds: services, requireCheckIn: true), isFalse);
      expect(isCallCandidate(_t(1, checkedIn: _now), serviceIds: services, requireCheckIn: true), isTrue);
    });
  });

  group('wait estimate (FLOW.md §4)', () {
    test('nobody ahead means now', () {
      expect(estimateWait(peopleAhead: 0, avgMinutes: 20, openCounters: 1).isNow, isTrue);
    });

    test('people × avg ÷ counters, ±20%', () {
      // 4 × 15 ÷ 2 = 30 → 24–36
      expect(estimateWait(peopleAhead: 4, avgMinutes: 15, openCounters: 2), const WaitEstimate(24, 36));
    });

    test('zero open counters treated as one', () {
      expect(estimateWait(peopleAhead: 1, avgMinutes: 10, openCounters: 0), const WaitEstimate(8, 12));
    });

    test('rolling average needs enough samples and uses last 20', () {
      expect(averageServiceMinutes([30, 30], 20), 20);
      expect(averageServiceMinutes([10, 10, 10, 10, 10], 20), 10);
      final samples = [...List.filled(10, 100.0), ...List.filled(20, 5.0)];
      expect(averageServiceMinutes(samples, 20), 5);
    });
  });
}
