import 'package:flutter_test/flutter_test.dart';
import 'package:queue/core/domain/notifications.dart';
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
