import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/notifications.dart';
import 'package:queue/core/domain/queue_rules.dart';
import 'package:queue/core/domain/ticket_status.dart';

void main() {
  const c = MessageType.confirmed, near = MessageType.nearTurn, turn = MessageType.yourTurn;

  Set<MessageType> due(TicketStatus s, int ahead, Set<MessageType> sent, {int? atConfirm, int n = 3}) =>
      messagesDue(status: s, peopleAhead: ahead, nearTurnAt: n, alreadySent: sent, aheadWhenConfirmed: atConfirm);

  group('messagesDue (FR-27)', () {
    test('joining or booking sends "confirmed" once', () {
      expect(due(TicketStatus.waiting, 8, {}), {c});
      expect(due(TicketStatus.booked, 0, {}), {c});
      expect(due(TicketStatus.waiting, 8, {c}, atConfirm: 8), isEmpty);
    });

    test('"N ahead" when the line shrinks to N, only once', () {
      expect(due(TicketStatus.waiting, 4, {c}, atConfirm: 8), isEmpty);
      expect(due(TicketStatus.waiting, 3, {c}, atConfirm: 8), {near});
      expect(due(TicketStatus.waiting, 1, {c, near}, atConfirm: 8), isEmpty);
    });

    test('never "confirmed" and "N ahead" together, nor "N ahead" after joining a short line', () {
      expect(due(TicketStatus.waiting, 1, {}), {c});
      expect(due(TicketStatus.waiting, 0, {c}, atConfirm: 2), isEmpty);
    });

    test('a booking that arrives (no ahead-at-confirm) can still get "N ahead"', () {
      expect(due(TicketStatus.waiting, 2, {c}), {near});
    });

    test('"your turn" once when called, even if recalled', () {
      expect(due(TicketStatus.called, 0, {c}), {turn});
      expect(due(TicketStatus.called, 0, {c, turn}), isEmpty);
      // Called straight away: no stale "N ahead".
      expect(due(TicketStatus.called, 0, {c}, atConfirm: 9), {turn});
    });

    test('nothing for finished tickets', () {
      for (final s in [TicketStatus.inService, TicketStatus.completed, TicketStatus.cancelled, TicketStatus.noShow]) {
        expect(due(s, 0, {}), isEmpty, reason: s.name);
      }
    });
  });

  group('delayed', () {
    final joined = DateTime(2026, 12, 3, 12);

    test('isDelayed compares clock times, with a 15 min margin', () {
      // Promised: called by 12:30. Now 12:20 and still 20–30 min to go: 12:40 is within 12:45.
      expect(isDelayed(joinedAt: joined, promisedMaxMinutes: 30, now: joined.add(const Duration(minutes: 20)),
          current: const WaitEstimate(20, 30)), isFalse);
      // Now 12:30 and still 20 min at least: 12:50 is past 12:45.
      expect(isDelayed(joinedAt: joined, promisedMaxMinutes: 30, now: joined.add(const Duration(minutes: 30)),
          current: const WaitEstimate(20, 30)), isTrue);
      // A long wait that is on time is not a delay.
      expect(isDelayed(joinedAt: joined, promisedMaxMinutes: 120, now: joined.add(const Duration(minutes: 60)),
          current: const WaitEstimate(50, 60)), isFalse);
    });

    test('"delayed" once, only after "confirmed" and never after "N ahead"', () {
      Set<MessageType> d(Set<MessageType> sent, {int ahead = 6}) => messagesDue(
          status: TicketStatus.waiting, peopleAhead: ahead, nearTurnAt: 3, alreadySent: sent,
          aheadWhenConfirmed: 8, delayed: true);
      expect(d({c}), {MessageType.delayed});
      expect(d({c, MessageType.delayed}), isEmpty);
      expect(d({c, near}), isEmpty);
      expect(d({c}, ahead: 2), {near}, reason: 'N ahead wins in the same pass');
      expect(messagesDue(status: TicketStatus.waiting, peopleAhead: 6, nearTurnAt: 3, alreadySent: {}, delayed: true),
          {c});
      expect(messagesDue(status: TicketStatus.called, peopleAhead: 0, nearTurnAt: 3, alreadySent: {c}, delayed: true),
          {turn});
    });
  });

  group('channelFor', () {
    test('app users get push; others need a phone and a channel', () {
      expect(channelFor(hasApp: true, phone: null, branchChannel: NotifyChannel.off), MessageChannel.push);
      expect(channelFor(hasApp: false, phone: '03001234567', branchChannel: NotifyChannel.whatsapp),
          MessageChannel.whatsapp);
      expect(channelFor(hasApp: false, phone: '03001234567', branchChannel: NotifyChannel.sms), MessageChannel.sms);
      expect(channelFor(hasApp: false, phone: '03001234567', branchChannel: NotifyChannel.off), isNull);
      expect(channelFor(hasApp: false, phone: null, branchChannel: NotifyChannel.whatsapp), isNull);
    });
  });

  test('maskPhone hides the middle', () {
    expect(maskPhone('03001234567'), '0300•••67');
    expect(maskPhone('123'), '•••');
  });
}
