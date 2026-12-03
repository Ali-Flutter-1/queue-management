/// FR-27: which messages a customer gets, and on which channel (ADR-037).
///
/// The server decides and sends; the app only shows settings and a log. This
/// Dart version keeps the fake backend honest and is the spec (with its tests)
/// that any server implementation must match.
library;

import 'queue_rules.dart' show WaitEstimate;
import 'ticket_status.dart';

/// What a branch uses for customers who don't have the app.
enum NotifyChannel { off, whatsapp, sms }

/// How one message actually goes out.
enum MessageChannel {
  push('PUSH'),
  whatsapp('WHATSAPP'),
  sms('SMS');

  const MessageChannel(this.wire);
  final String wire;
}

enum MessageType {
  /// Joined the line or booked.
  confirmed('CONFIRMED'),

  /// Only N people are ahead now: start walking back.
  nearTurn('NEAR_TURN'),

  /// Called to a counter.
  yourTurn('YOUR_TURN'),

  /// The line is running well behind what we promised at join.
  delayed('DELAYED');

  const MessageType(this.wire);
  final String wire;
}

enum MessageStatus { queued, sent, failed }

/// Allowed values for "Message when this many are ahead".
const nearTurnOptions = [1, 2, 3, 5];
const defaultNearTurnAt = 3;

/// How far past the promise counts as "noticeably" late.
const delayThreshold = Duration(minutes: 15);

/// True when even the earliest call time we now expect is more than
/// [delayThreshold] after the latest one promised at join. Compares clock
/// times, not minutes left, because time passes while people wait.
/// [joinedAt] + [promisedMaxMinutes] is what the confirmation said.
bool isDelayed({
  required DateTime joinedAt,
  required int promisedMaxMinutes,
  required DateTime now,
  required WaitEstimate current,
}) =>
    now
        .add(Duration(minutes: current.minMinutes))
        .isAfter(joinedAt.add(Duration(minutes: promisedMaxMinutes)).add(delayThreshold));

/// Messages [ticket] should get now that it has not had yet. Each type goes
/// at most once per ticket (the server keeps a unique (ticket, type) key), so
/// a recall or a re-sort never sends a second "your turn" or "N ahead".
///
/// "N ahead" is only sent after "confirmed" went out, and only if the line was
/// longer than [nearTurnAt] then ([aheadWhenConfirmed]; null for a booking
/// confirmed before it entered the line). Someone who joins a short line
/// already read "2 ahead" in the confirmation and gets nothing more until
/// "your turn".
///
/// "Delayed" ([delayed], from [isDelayed]) goes at most once, and not after
/// "N ahead": by then the customer is already on their way back.
Set<MessageType> messagesDue({
  required TicketStatus status,
  required int peopleAhead,
  required int nearTurnAt,
  required Set<MessageType> alreadySent,
  int? aheadWhenConfirmed,
  bool delayed = false,
}) {
  final due = <MessageType>{};
  if ((status == TicketStatus.waiting || status == TicketStatus.booked) &&
      !alreadySent.contains(MessageType.confirmed)) {
    due.add(MessageType.confirmed);
  }
  if (status == TicketStatus.waiting &&
      alreadySent.contains(MessageType.confirmed) &&
      !alreadySent.contains(MessageType.nearTurn) &&
      peopleAhead <= nearTurnAt &&
      (aheadWhenConfirmed == null || aheadWhenConfirmed > nearTurnAt)) {
    due.add(MessageType.nearTurn);
  }
  if (status == TicketStatus.waiting &&
      delayed &&
      alreadySent.contains(MessageType.confirmed) &&
      !alreadySent.contains(MessageType.delayed) &&
      !alreadySent.contains(MessageType.nearTurn) &&
      !due.contains(MessageType.nearTurn)) {
    due.add(MessageType.delayed);
  }
  if (status == TicketStatus.called && !alreadySent.contains(MessageType.yourTurn)) {
    due.add(MessageType.yourTurn);
  }
  return due;
}

/// App users get free push. Everyone else (walk-ins, web guests) needs a
/// phone and a branch that turned WhatsApp or SMS on. Null: don't send.
MessageChannel? channelFor({required bool hasApp, required String? phone, required NotifyChannel branchChannel}) {
  if (hasApp) return MessageChannel.push;
  if (phone == null || phone.isEmpty) return null;
  return switch (branchChannel) {
    NotifyChannel.off => null,
    NotifyChannel.whatsapp => MessageChannel.whatsapp,
    NotifyChannel.sms => MessageChannel.sms,
  };
}

/// One row of the `notifications` outbox. Holds the template type and its
/// values, never free text: WhatsApp needs pre-approved templates, and the
/// sender renders them in the customer's language.
class OutboundMessage {
  const OutboundMessage({
    required this.id,
    required this.businessId,
    required this.branchId,
    required this.ticketId,
    required this.tokenLabel,
    required this.channel,
    required this.type,
    required this.createdAt,
    this.to,
    this.peopleAhead,
    this.counterName,
    this.estimate,
    this.status = MessageStatus.queued,
  });

  final String id;
  final String businessId;
  final String branchId;
  final String ticketId;
  final String tokenLabel;
  final MessageChannel channel;
  final MessageType type;
  final DateTime createdAt;

  /// Phone for WhatsApp/SMS; null for push (sent to the user's devices).
  final String? to;
  final int? peopleAhead;
  final String? counterName;

  /// New wait estimate, for "delayed".
  final WaitEstimate? estimate;
  final MessageStatus status;
}

/// Staff view of the log: phone masked, no names (only the token).
String maskPhone(String phone) =>
    phone.length <= 6 ? '•••' : '${phone.substring(0, 4)}•••${phone.substring(phone.length - 2)}';
