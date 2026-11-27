import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/entities.dart';
import '../../../core/realtime/realtime_client.dart';
import '../../../core/realtime/realtime_providers.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/booking_providers.dart';
import '../domain/ticket_repository.dart';

/// The signed-in customer's active tickets, kept live: refetched on any
/// event from the branches those tickets belong to. Also invalidate after
/// join / book / cancel (a brand-new branch isn't being watched yet).
final myActiveTicketsProvider = StreamProvider.autoDispose<List<Ticket>>((ref) async* {
  ref.watch(sessionControllerProvider);
  final repo = ref.watch(ticketRepositoryProvider);
  final realtime = ref.watch(realtimeClientProvider);
  final subs = <StreamSubscription<BranchEvent>>[];
  void cancelAll() {
    for (final s in subs) {
      s.cancel();
    }
    subs.clear();
  }

  ref.onDispose(cancelAll);

  var tickets = await repo.myActiveTickets();
  yield tickets;
  while (tickets.isNotEmpty) {
    final changed = Completer<void>();
    for (final branchId in {for (final t in tickets) t.branchId}) {
      subs.add(realtime.watchBranch(branchId).listen((_) {
        if (!changed.isCompleted) changed.complete();
      }));
    }
    await changed.future;
    cancelAll();
    try {
      tickets = await repo.myActiveTickets();
      yield tickets;
    } catch (_) {
      // Keep last value (NFR-7); try again on the next event.
    }
  }
});

/// Live position of one ticket (FR-9). Refetches on every branch event and
/// keeps the last known value when a refetch fails (NFR-7).
final ticketPositionProvider =
    StreamProvider.autoDispose.family<TicketPosition, String>((ref, ticketId) async* {
  final repo = ref.watch(ticketRepositoryProvider);
  final first = await repo.position(ticketId);
  yield first;
  await for (final _ in ref.watch(realtimeClientProvider).watchBranch(first.ticket.branchId)) {
    try {
      yield await repo.position(ticketId);
    } catch (_) {
      // Keep last value; the screen shows how old it is.
    }
  }
});
