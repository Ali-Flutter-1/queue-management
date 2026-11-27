import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/bed_status.dart';
import 'package:queue/core/domain/ticket_status.dart';

void main() {
  group('ticket state machine (FLOW.md §2)', () {
    test('happy path', () {
      expect(nextStatus(TicketStatus.waiting, TicketAction.call), TicketStatus.called);
      expect(nextStatus(TicketStatus.called, TicketAction.start), TicketStatus.inService);
      expect(nextStatus(TicketStatus.inService, TicketAction.complete), TicketStatus.completed);
    });

    test('skip returns to waiting, no-show is terminal', () {
      expect(nextStatus(TicketStatus.called, TicketAction.skip), TicketStatus.waiting);
      expect(nextStatus(TicketStatus.called, TicketAction.noShow), TicketStatus.noShow);
      expect(TicketStatus.noShow.isTerminal, isTrue);
    });

    test('appointment check-in moves booked to waiting', () {
      expect(nextStatus(TicketStatus.booked, TicketAction.checkIn), TicketStatus.waiting);
    });

    test('invalid transitions are rejected', () {
      expect(nextStatus(TicketStatus.waiting, TicketAction.complete), isNull);
      expect(nextStatus(TicketStatus.inService, TicketAction.cancel), isNull);
      for (final terminal in [TicketStatus.completed, TicketStatus.cancelled, TicketStatus.noShow]) {
        expect(allowedActions(terminal), isEmpty, reason: '$terminal');
      }
    });

    test('active set matches the one-active-ticket rule', () {
      expect(
        TicketStatus.values.where((s) => s.isActive),
        [TicketStatus.booked, TicketStatus.waiting, TicketStatus.called, TicketStatus.inService],
      );
    });

    test('wire round-trip', () {
      for (final s in TicketStatus.values) {
        expect(TicketStatus.fromWire(s.wire), s);
      }
      expect(() => TicketStatus.fromWire('SKIPPED'), throwsArgumentError);
    });
  });

  group('bed state machine (FLOW.md §6)', () {
    test('assign only from available or reserved', () {
      expect(nextBedStatus(BedStatus.available, BedAction.assign), BedStatus.occupied);
      expect(nextBedStatus(BedStatus.reserved, BedAction.assign), BedStatus.occupied);
      expect(nextBedStatus(BedStatus.occupied, BedAction.assign), isNull);
      expect(nextBedStatus(BedStatus.cleaning, BedAction.assign), isNull);
    });

    test('discharge goes through cleaning', () {
      expect(nextBedStatus(BedStatus.occupied, BedAction.release), BedStatus.cleaning);
      expect(nextBedStatus(BedStatus.cleaning, BedAction.markCleaned), BedStatus.available);
    });
  });
}
