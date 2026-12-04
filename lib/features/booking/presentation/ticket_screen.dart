import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../discovery/presentation/discovery_screen.dart' show TicketSteps;
import '../../../core/domain/ticket_status.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/run_action.dart';
import '../data/booking_providers.dart';
import '../domain/ticket_repository.dart';
import 'booking_providers.dart';
import 'check_in_scanner.dart';
import 'push_back_card.dart';

/// Live ticket screen (FR-9, FR-11).
class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  String? _cancelKey;
  bool _cancelling = false;
  bool _checkingIn = false;
  String? _urgentKey;
  String? _pushBackKey;
  bool _pushingBack = false;

  Future<void> _pushBack() async {
    _pushBackKey ??= const Uuid().v4();
    setState(() => _pushingBack = true);
    await runAction(
      context,
      () => ref.read(ticketRepositoryProvider).pushBack(widget.ticketId, idempotencyKey: _pushBackKey!),
    );
    if (mounted) setState(() => _pushingBack = false);
  }

  /// FR-18: alerts staff only; never changes the order (ADR-010).
  Future<void> _flagUrgent() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.flagUrgentConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('ticket.urgent.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.alertStaff),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _urgentKey ??= const Uuid().v4();
    await runAction(
      context,
      () => ref
          .read(ticketRepositoryProvider)
          .flagUrgent(widget.ticketId, idempotencyKey: _urgentKey!),
      success: l10n.urgentFlagSent,
    );
  }

  /// FR-15: [raw] is a scanned QR payload or a typed code.
  Future<void> _checkIn(String raw) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _checkingIn = true);
    try {
      await ref
          .read(ticketRepositoryProvider)
          .checkIn(widget.ticketId, raw, idempotencyKey: const Uuid().v4());
      messenger.showSnackBar(SnackBar(content: Text(l10n.checkedIn)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    } finally {
      if (mounted) setState(() => _checkingIn = false);
    }
  }

  Future<void> _scan() async {
    final raw = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CheckInScannerPage()),
    );
    if (raw != null) await _checkIn(raw);
  }

  Future<void> _enterCode() async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const CheckInCodeDialog(),
    );
    if (code != null && code.trim().isNotEmpty) await _checkIn(code);
  }

  Future<void> _leave({required bool isAppointment}) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(
          isAppointment
              ? l10n.cancelAppointmentConfirm
              : l10n.leaveQueueConfirm,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(isAppointment ? l10n.keepAppointment : l10n.stay),
          ),
          FilledButton(
            key: const Key('ticket.leave.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(isAppointment ? l10n.cancelAppointment : l10n.leave),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    _cancelKey ??= const Uuid().v4();
    setState(() => _cancelling = true);
    try {
      await ref
          .read(ticketRepositoryProvider)
          .cancel(widget.ticketId, idempotencyKey: _cancelKey!);
      ref.invalidate(myActiveTicketsProvider);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final position = ref.watch(ticketPositionProvider(widget.ticketId));

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ticketTitle),
        leading: BackButton(onPressed: () => context.go(Routes.customer)),
      ),
      body: position.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
        data: (p) => TicketBody(
          position: p,
          cancelling: _cancelling,
          onLeave: _leave,
          checkingIn: _checkingIn,
          onScan: CheckInScannerPage.isSupported ? _scan : null,
          onEnterCode: _enterCode,
          onFlagUrgent: _flagUrgent,
          onPushBack: _pushBack,
          pushingBack: _pushingBack,
        ),
      ),
    );
  }
}

class TicketBody extends StatelessWidget {
  const TicketBody({
    super.key,
    required this.position,
    required this.cancelling,
    required this.onLeave,
    required this.checkingIn,
    required this.onEnterCode,
    this.onFlagUrgent,
    this.onPushBack,
    this.pushingBack = false,
    this.onScan,
    this.onDone,
    this.showDoneButton = true,
  });

  final TicketPosition position;
  final bool cancelling;
  final void Function({required bool isAppointment}) onLeave;
  final bool checkingIn;
  final VoidCallback? onScan;
  final VoidCallback onEnterCode;

  /// `null` hides the urgent button (e.g. guest tickets).
  final VoidCallback? onFlagUrgent;

  /// "Need 5 more minutes"; null hides it.
  final VoidCallback? onPushBack;
  final bool pushingBack;

  /// "Back" after a finished ticket; defaults to the customer home.
  final VoidCallback? onDone;

  /// Guests have no home screen, so the button is hidden for them.
  final bool showDoneButton;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = position.ticket;
    final called = t.status == TicketStatus.called;
    final canLeave =
        t.status == TicketStatus.waiting || t.status == TicketStatus.booked;

    final step = switch (t.status) {
      TicketStatus.booked => 1,
      TicketStatus.waiting => 2,
      TicketStatus.called => 3,
      _ => 4,
    };
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 5, color: called ? AppColors.amber : theme.colorScheme.primary),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
                  decoration: BoxDecoration(
                    color: called ? AppColors.amberSoft : AppColors.infoSoft.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(l10n.yourTokenNumber.toUpperCase(), style: theme.textTheme.labelMedium),
                      Text(t.tokenLabel,
                          key: const Key('ticket.token'),
                          style: theme.textTheme.displayLarge?.copyWith(color: AppColors.tealDark)),
                      const SizedBox(height: 6),
                      Pill(
                        key: const Key('ticket.status'),
                        dot: true,
                        label: l10n.ticketStatus(t.status),
                        background: called ? AppColors.amber : AppColors.amberSoft,
                        foreground: called ? Colors.black87 : AppColors.amberInk,
                      ),
                      if (called && position.counterName != null) ...[
                        const SizedBox(height: 10),
                        Text(l10n.goToCounter(position.counterName!), style: theme.textTheme.titleLarge),
                      ],
                      if (called && position.noShowDeadline != null) ...[
                        const SizedBox(height: 6),
                        _ArriveWithin(deadline: position.noShowDeadline!, now: position.fetchedAt),
                      ],
                    ],
                  ),
                ),
              ),
              if (t.status == TicketStatus.waiting)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _Tile(
                          icon: Icons.groups_outlined,
                          child: Text(l10n.peopleAhead(position.peopleAhead),
                              key: const Key('ticket.ahead'), style: theme.textTheme.titleSmall),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _Tile(
                          icon: Icons.schedule,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l10n.estimatedWait, style: theme.textTheme.bodySmall),
                              Text(l10n.estimate(position.estimate), style: theme.textTheme.titleMedium),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (t.status.isActive)
          Card(child: Padding(padding: const EdgeInsets.all(16), child: TicketSteps(current: step))),
        if (position.requiresCheckIn) ...[
          const SizedBox(height: 16),
          Card(
            key: const Key('ticket.checkInCard'),
            color: AppColors.amberSoft,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.checkInTitle, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(l10n.checkInHelp),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (onScan != null)
                        FilledButton.icon(
                          icon: const Icon(Icons.qr_code_scanner),
                          label: Text(l10n.scanQr),
                          onPressed: checkingIn ? null : onScan,
                        ),
                      OutlinedButton(
                        key: const Key('ticket.enterCode'),
                        onPressed: checkingIn ? null : onEnterCode,
                        child: Text(l10n.enterCode),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        if (t.status == TicketStatus.booked && t.slotTime != null) ...[
          const SizedBox(height: 16),
          ListTile(
            leading: const CircleAvatar(backgroundColor: AppColors.tealSoft, child: Icon(Icons.event_available_outlined)),
            title: Text(
              l10n.appointmentOn(
                l10n.dayLabel(t.slotTime!, position.fetchedAt),
                l10n.timeOf(t.slotTime!),
              ),
              key: const Key('ticket.appointment'),
            ),
            subtitle: Text(l10n.appointmentHelp),
          ),
          if (t.source == TicketSource.app)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('ticket.reschedule'),
                icon: const Icon(Icons.edit_calendar_outlined),
                label: Text(l10n.reschedule),
                onPressed: () => context.go(
                  Routes.reschedule(t.id, t.branchId, t.serviceId),
                ),
              ),
            ),
        ],
        if (position.preferredCounterName != null && t.status.isActive && t.status != TicketStatus.called)
          Card(
            child: ListTile(
              key: const Key('ticket.withStaff'),
              leading: const CircleAvatar(backgroundColor: AppColors.tealSoft, child: Icon(Icons.chair_alt_outlined)),
              title: Text(l10n.withStaff(position.preferredCounterName!)),
            ),
          ),
        if (position.triageEnabled &&
            t.status.isActive &&
            onFlagUrgent != null) ...[
          const SizedBox(height: 8),
          if (t.urgentFlag)
            ListTile(
              key: const Key('ticket.urgentSent'),
              leading: Icon(
                Icons.priority_high,
                color: theme.colorScheme.error,
              ),
              title: Text(l10n.urgentFlagSent),
              subtitle: Text(l10n.urgentFirstNotice),
            )
          else
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const Key('ticket.flagUrgent'),
                icon: const Icon(Icons.priority_high),
                label: Text(l10n.flagUrgent),
                onPressed: onFlagUrgent,
              ),
            ),
          Text(l10n.notEmergencyNotice, style: theme.textTheme.bodySmall),
        ],
        const SizedBox(height: 8),
        Center(child: _UpdatedAgo(fetchedAt: position.fetchedAt)),
        if (onPushBack != null && t.status == TicketStatus.waiting) ...[
          const SizedBox(height: 16),
          PushBackCard(ticket: t, onPushBack: onPushBack!, busy: pushingBack),
        ],
        const SizedBox(height: 24),
        if (canLeave)
          OutlinedButton(
            key: const Key('ticket.leave'),
            style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error, minimumSize: const Size.fromHeight(48)),
            onPressed: cancelling
                ? null
                : () => onLeave(isAppointment: t.status == TicketStatus.booked),
            child: Text(
              t.status == TicketStatus.booked
                  ? l10n.cancelAppointment
                  : l10n.leaveQueue,
            ),
          )
        else if (t.status.isTerminal && showDoneButton)
          FilledButton(
            onPressed: onDone ?? () => context.go(Routes.customer),
            child: Text(l10n.backToHome),
          ),
      ],
    );
  }
}

/// "Updated X min ago", refreshed every 30 s (NFR-7).
class _UpdatedAgo extends StatefulWidget {
  const _UpdatedAgo({required this.fetchedAt});

  final DateTime fetchedAt;

  @override
  State<_UpdatedAgo> createState() => _UpdatedAgoState();
}

class _UpdatedAgoState extends State<_UpdatedAgo> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text(
    AppLocalizations.of(context).updatedAgo(widget.fetchedAt, DateTime.now()),
    style: Theme.of(context).textTheme.bodySmall,
  );
}

/// "Please arrive within N minutes" (FR-16). Uses the server time of the last
/// fetch as "now" so device clock skew doesn't matter.
class _ArriveWithin extends StatelessWidget {
  const _ArriveWithin({required this.deadline, required this.now});

  final DateTime deadline;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final seconds = deadline.difference(now).inSeconds;
    final minutes = seconds <= 0 ? 0 : (seconds / 60).ceil();
    return Text(
      AppLocalizations.of(context).arriveWithin(minutes),
      key: const Key('ticket.arriveWithin'),
      style: Theme.of(context).textTheme.bodyLarge,
    );
  }
}

/// Owns its controller so it is disposed only after the dialog is gone.
class CheckInCodeDialog extends StatefulWidget {
  const CheckInCodeDialog({super.key});

  @override
  State<CheckInCodeDialog> createState() => CheckInCodeDialogState();
}

class CheckInCodeDialogState extends State<CheckInCodeDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.enterCode),
      content: TextField(
        key: const Key('checkIn.code'),
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(labelText: l10n.checkInCodeLabel),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('checkIn.submit'),
          onPressed: () => Navigator.pop(context, _controller.text),
          child: Text(l10n.actionCheckIn),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: child),
        ]),
      );
}

