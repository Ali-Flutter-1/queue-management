import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/domain/appointments.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/clock.dart';
import '../../discovery/presentation/discovery_providers.dart';
import '../../discovery/presentation/discovery_screen.dart' show businessIcon;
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
    final theme = Theme.of(context);
    final slots = ref.watch(_slotsProvider(_query));
    final details = ref.watch(branchDetailsProvider(widget.branchId)).value;
    final service = details?.services.where((s) => s.service.id == widget.serviceId).firstOrNull?.service;
    final days = bookingDays(_now);
    final rescheduling = widget.rescheduleTicketId != null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(rescheduling ? l10n.rescheduleTitle : l10n.bookTitle),
            if (details != null)
              Text('${details.business.name} · ${details.branch.name}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ],
        ),
        actions: const [LanguageToggle(), SizedBox(width: 12)],
      ),
      bottomNavigationBar: _selected == null
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  border: Border(top: BorderSide(color: theme.colorScheme.outlineVariant)),
                ),
                child: FilledButton.icon(
                  key: const Key('booking.confirm'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  icon: const Icon(Icons.event_available),
                  onPressed: _busy ? null : _confirm,
                  label: Text(rescheduling
                      ? l10n.confirmReschedule(l10n.dayLabel(_selected!, _now), l10n.timeOf(_selected!))
                      : l10n.confirmBooking(l10n.dayLabel(_selected!, _now), l10n.timeOf(_selected!))),
                ),
              ),
            ),
      body: ListView(
        key: const Key('booking.list'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          if (service != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: context.tones.tealSoft, borderRadius: BorderRadius.circular(12)),
                      child: Icon(businessIcon(details!.business.type), color: theme.colorScheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(service.name, style: theme.textTheme.titleMedium),
                          Text(
                            [
                              if (service.price != null) l10n.priceLabel(service.price.toString()),
                              l10n.minutesValue(slotLengthOf(service)),
                            ].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    if (!rescheduling)
                      TextButton(
                        key: const Key('booking.changeService'),
                        onPressed: () => context.go(Routes.branch(widget.branchId)),
                        child: Text(l10n.changeLabel),
                      ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text(l10n.selectDate, style: theme.textTheme.titleSmall)),
              Text(DateFormat.yMMMM(l10n.localeName).format(_day),
                  style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => _DayCard(
                day: days[i],
                // Today / Tomorrow are clearer than weekday names.
                label: i < 2 ? l10n.dayLabel(days[i], _now) : DateFormat.E(l10n.localeName).format(days[i]),
                selected: days[i] == _day,
                onTap: () => setState(() {
                  _day = days[i];
                  _selected = null;
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Icon(Icons.schedule, size: 18, color: theme.colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(DateFormat.yMMMMEEEEd(l10n.localeName).format(_day),
                  style: theme.textTheme.titleSmall, overflow: TextOverflow.ellipsis),
            ),
          ]),
          const SizedBox(height: 8),
          ...slots.when(
            loading: () => [const Padding(padding: EdgeInsets.all(32), child: LoadingSkeleton())],
            error: (e, _) => [ErrorRetryView(error: e, onRetry: () => ref.invalidate(_slotsProvider(_query)))],
            data: (list) {
              if (!list.any((s) => s.isFree)) {
                return [Padding(padding: const EdgeInsets.symmetric(vertical: 32), child: Center(child: Text(l10n.noSlots)))];
              }
              final groups = <String, List<SlotAvailability>>{};
              for (final s in list) {
                final h = s.start.hour;
                final name = h < 12 ? l10n.morning : (h < 17 ? l10n.afternoon : l10n.evening);
                (groups[name] ??= []).add(s);
              }
              return [
                for (final g in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Text(g.key, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ),
                  LayoutBuilder(builder: (context, c) {
                    final w = (c.maxWidth - 16) / 3;
                    return Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final s in g.value)
                          SizedBox(
                            width: w,
                            child: _SlotTile(
                              key: Key('booking.slot.${l10n.timeOf(s.start)}'),
                              time: l10n.timeOf(s.start),
                              note: s.remaining > 1 || !s.isFree ? l10n.slotsLeft(s.remaining) : null,
                              free: s.isFree,
                              selected: _selected == s.start,
                              onTap: () => setState(() => _selected = s.start),
                            ),
                          ),
                      ],
                    );
                  }),
                ],
              ];
            },
          ),
          if (_selected != null && service != null) ...[
            const SizedBox(height: 20),
            Text(l10n.summaryTitle, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            Container(
              key: const Key('booking.summary'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: context.tones.infoSoft, borderRadius: BorderRadius.circular(14)),
              child: Column(
                children: [
                  _SummaryRow(l10n.dateAndTime, '${l10n.dayLabel(_selected!, _now)}, ${l10n.timeOf(_selected!)}'),
                  _SummaryRow(l10n.serviceLabel, service.name),
                  if (service.price != null) ...[
                    const Divider(height: 18),
                    _SummaryRow(l10n.totalLabel, l10n.payAtVenue(l10n.priceLabel(service.price.toString())),
                        valueColor: theme.colorScheme.primary),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Icon(Icons.notifications_active_outlined, size: 16, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Expanded(child: Text(l10n.bookingNotifyNote, style: theme.textTheme.bodySmall)),
            ]),
          ],
        ],
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day, required this.label, required this.selected, required this.onTap});

  final DateTime day;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final fg = selected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;
    return Material(
      color: selected ? theme.colorScheme.primary : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? theme.colorScheme.primary : context.tones.line),
      ),
      child: InkWell(
        key: Key('booking.day.${day.day}'),
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 72,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.labelSmall?.copyWith(color: fg)),
              Text('${day.day}', style: theme.textTheme.titleLarge?.copyWith(color: fg, fontWeight: FontWeight.w800)),
              Text(DateFormat.MMM(l10n.localeName).format(day), style: theme.textTheme.labelSmall?.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({
    super.key,
    required this.time,
    required this.free,
    required this.selected,
    required this.onTap,
    this.note,
  });

  final String time;
  final String? note;
  final bool free;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = selected
        ? theme.colorScheme.onPrimary
        : free
            ? theme.colorScheme.onSurface
            : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6);
    return Material(
      color: selected ? theme.colorScheme.primary : (free ? theme.colorScheme.surface : context.tones.infoSoft),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? theme.colorScheme.primary : context.tones.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: free ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text(
                time,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: fg,
                  // Full slots stay visible but crossed out.
                  decoration: free ? null : TextDecoration.lineThrough,
                ),
              ),
              if (note != null) Text(note!, style: theme.textTheme.labelSmall?.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value,
                textAlign: TextAlign.end,
                style: theme.textTheme.titleSmall?.copyWith(color: valueColor)),
          ),
        ],
      ),
    );
  }
}
