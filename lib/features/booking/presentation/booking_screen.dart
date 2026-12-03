import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../core/domain/appointments.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/clock.dart';
import '../data/booking_providers.dart';
import 'booking_providers.dart';

typedef _SlotQuery = ({String branchId, String serviceId, DateTime date});

final _slotsProvider = FutureProvider.autoDispose.family<List<SlotAvailability>, _SlotQuery>(
  (ref, q) => ref
      .watch(ticketRepositoryProvider)
      .slots(branchId: q.branchId, serviceId: q.serviceId, date: q.date),
);

/// FR-14: pick a day and a time. With [rescheduleTicketId] it moves an
/// existing BOOKED appointment instead of creating one.
class BookingScreen extends ConsumerStatefulWidget {
  const BookingScreen({
    super.key,
    required this.branchId,
    required this.serviceId,
    this.rescheduleTicketId,
  });

  final String branchId;
  final String serviceId;
  final String? rescheduleTicketId;

  @override
  ConsumerState<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends ConsumerState<BookingScreen> {
  /// Only for labels and the day list; the server decides what is bookable.
  late final DateTime _now = ref.read(clockProvider)();
  late DateTime _day = dateOnly(_now);
  DateTime? _selected;
  String _key = const Uuid().v4();
  bool _busy = false;

  _SlotQuery get _query => (branchId: widget.branchId, serviceId: widget.serviceId, date: _day);

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final repo = ref.read(ticketRepositoryProvider);
    setState(() => _busy = true);
    try {
      final ticket = widget.rescheduleTicketId == null
          ? await repo.bookAppointment(
              branchId: widget.branchId,
              serviceId: widget.serviceId,
              slotStart: _selected!,
              idempotencyKey: _key,
            )
          : await repo.reschedule(widget.rescheduleTicketId!, _selected!, idempotencyKey: _key);
      ref.invalidate(myActiveTicketsProvider);
      if (widget.rescheduleTicketId != null) ref.invalidate(ticketPositionProvider(ticket.id));
      if (mounted) context.go(Routes.ticket(ticket.id));
    } on AppFailure catch (e) {
      // Someone took the slot: refresh times, new intent.
      _key = const Uuid().v4();
      if (e.code == AppErrorCode.slotUnavailable) {
        ref.invalidate(_slotsProvider(_query));
        setState(() => _selected = null);
      }
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final slots = ref.watch(_slotsProvider(_query));
    final days = bookingDays(_now);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.rescheduleTicketId == null ? l10n.bookTitle : l10n.rescheduleTitle),
      ),
      bottomNavigationBar: _selected == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  key: const Key('booking.confirm'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: _busy ? null : _confirm,
                  child: Text(widget.rescheduleTicketId == null
                      ? l10n.confirmBooking(l10n.dayLabel(_selected!, _now), l10n.timeOf(_selected!))
                      : l10n.confirmReschedule(l10n.dayLabel(_selected!, _now), l10n.timeOf(_selected!))),
                ),
              ),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                for (final d in days)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      key: Key('booking.day.${d.day}'),
                      label: Text(l10n.dayLabel(d, _now)),
                      selected: d == _day,
                      onSelected: (_) => setState(() {
                        _day = d;
                        _selected = null;
                      }),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              Icon(Icons.schedule, size: 18, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(child: Text(DateFormat.yMMMMEEEEd(l10n.localeName).format(_day), style: Theme.of(context).textTheme.titleMedium, overflow: TextOverflow.ellipsis)),
            ]),
          ),
          Expanded(
            child: slots.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
              data: (list) {
                final free = list.where((s) => s.isFree).toList();
                if (free.isEmpty) return Center(child: Text(l10n.noSlots));
                return GridView.extent(
                  maxCrossAxisExtent: 120,
                  childAspectRatio: 1.6,
                  padding: const EdgeInsets.all(16),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    for (final s in list)
                      ChoiceChip(
                        key: Key('booking.slot.${l10n.timeOf(s.start)}'),
                        label: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(l10n.timeOf(s.start)),
                            if (s.remaining > 1 || !s.isFree)
                              Text(l10n.slotsLeft(s.remaining), style: Theme.of(context).textTheme.labelSmall),
                          ],
                        ),
                        selected: _selected == s.start,
                        onSelected: s.isFree ? (_) => setState(() => _selected = s.start) : null,
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
