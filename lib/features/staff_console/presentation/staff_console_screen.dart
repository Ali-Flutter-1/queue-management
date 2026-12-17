import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/queue_rules.dart' show isHeld;
import '../../../core/domain/ticket_status.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/realtime/live_query.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/run_action.dart';
import '../../auth/presentation/session_controller.dart';
import '../data/staff_console_providers.dart';
import '../domain/staff_queue_repository.dart';
import 'staff_console_providers.dart';
import 'staff_shell.dart';
import 'walk_in_dialog.dart';

/// Today's numbers for one counter, live.
final counterTodayProvider = StreamProvider.autoDispose.family<CounterDaySummary, ({String branchId, String counterId})>(
  (ref, a) => liveQuery(ref, a.branchId, () => ref.read(staffQueueRepositoryProvider).counterToday(a.counterId)),
);

/// The counter this staff member works at: chosen, else first open, else first.
Counter? resolveCounter(List<Counter> counters, String? selectedId) {
  if (counters.isEmpty) return null;
  return counters.firstWhere(
    (c) => c.id == selectedId,
    orElse: () => counters.firstWhere((c) => c.status == CounterStatus.open, orElse: () => counters.first),
  );
}

/// Staff console (FR-8, FR-10, FR-29), Stitch design: now-serving card with
/// timer, one big next action, waiting list with one-tap call, quick walk-in.
class StaffConsoleScreen extends ConsumerWidget {
  const StaffConsoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StaffShell(
      tab: StaffSection.console,
      headerExtras: (sb) => [_CounterPicker(branchId: sb.branch.id), _CounterStatusControl(branchId: sb.branch.id)],
      builder: (context, sb) => _Console(
        staffBranch: sb,
        triageEnabled: sb.business.has(BusinessModule.triage),
      ),
    );
  }
}

class _CounterPicker extends ConsumerWidget {
  const _CounterPicker({required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final counters = ref.watch(staffCountersProvider(branchId)).value ?? const <Counter>[];
    final counter = resolveCounter(counters, ref.watch(staffSelectionProvider).counterId);
    if (counter == null) return const SizedBox.shrink();
    return HeaderBox(
      label: l10n.counterLabel,
      child: DropdownButton<String>(
        key: const Key('staff.counter'),
        value: counter.id,
        isDense: true,
        // Large text stacks the header (bounded width): let long counter
        // names shorten with an ellipsis instead of overflowing.
        isExpanded: MediaQuery.textScalerOf(context).scale(10) > 14,
        underline: const SizedBox(),
        items: [
          for (final c in counters)
            DropdownMenuItem(
              value: c.id,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 9, color: c.status == CounterStatus.open ? context.tones.success : Theme.of(context).colorScheme.outline),
                  const SizedBox(width: 6),
                  Flexible(child: Text(c.name, overflow: TextOverflow.ellipsis)),
                ],
              ),
            ),
        ],
        onChanged: (id) {
          ref.read(staffSelectionProvider.notifier)
            ..selectBranch(branchId)
            ..selectCounter(id!);
        },
      ),
    );
  }
}

class _CounterStatusControl extends ConsumerWidget {
  const _CounterStatusControl({required this.branchId});

  final String branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final counters = ref.watch(staffCountersProvider(branchId)).value ?? const <Counter>[];
    final counter = resolveCounter(counters, ref.watch(staffSelectionProvider).counterId);
    if (counter == null) return const SizedBox.shrink();
    Color dot(CounterStatus s) => switch (s) {
          CounterStatus.open => context.tones.success,
          CounterStatus.paused => context.tones.amber,
          CounterStatus.closed => Theme.of(context).colorScheme.outline,
        };
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 14;
    return SegmentedButton<CounterStatus>(
      key: const Key('staff.counterStatus'),
      showSelectedIcon: false,
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: Theme.of(context).colorScheme.primary,
        selectedForegroundColor: Theme.of(context).colorScheme.onPrimary,
        visualDensity: VisualDensity.compact,
        // Tight padding so all three labels fit on a phone header line.
        padding: const EdgeInsets.symmetric(horizontal: 6),
      ),
      segments: [
        for (final s in CounterStatus.values)
          ButtonSegment(
            value: s,
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The dot repeats the label's meaning; drop it when large
                // system text needs the room.
                if (!largeText) ...[
                  Icon(Icons.circle, size: 8, color: counter.status == s ? Theme.of(context).colorScheme.onPrimary : dot(s)),
                  const SizedBox(width: 4),
                ],
                Flexible(child: Text(l10n.counterStatus(s), maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
      ],
      selected: {counter.status},
      onSelectionChanged: (s) {
        ref.read(staffSelectionProvider.notifier)
          ..selectBranch(branchId)
          ..selectCounter(counter.id);
        runAction(
          context,
          () => ref
              .read(staffQueueRepositoryProvider)
              .setCounterStatus(counter.id, s.single, idempotencyKey: const Uuid().v4()),
        );
      },
    );
  }
}

class _Console extends ConsumerStatefulWidget {
  const _Console({required this.staffBranch, this.triageEnabled = false});

  final StaffBranch staffBranch;
  final bool triageEnabled;

  @override
  ConsumerState<_Console> createState() => _ConsoleState();
}

class _ConsoleState extends ConsumerState<_Console> {
  bool _busy = false;

  Branch get branch => widget.staffBranch.branch;

  /// Runs one staff action with a fresh idempotency key per tap (ADR-009).
  /// Buttons are disabled while it runs, so a double tap cannot fire twice.
  Future<void> _run(Future<void> Function(String key) action) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action(const Uuid().v4());
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(staffQueueRepositoryProvider);
    final counters = ref.watch(staffCountersProvider(branch.id));
    final board = ref.watch(staffBoardProvider(branch.id));

    if (counters.isLoading && !counters.hasValue || board.isLoading && !board.hasValue) {
      return const LoadingSkeleton();
    }
    final error = counters.error ?? board.error;
    if (error != null && (!counters.hasValue || !board.hasValue)) {
      return ErrorRetryView(
        error: error,
        onRetry: () => ref
          ..invalidate(staffCountersProvider(branch.id))
          ..invalidate(staffBoardProvider(branch.id)),
      );
    }
    final counter = resolveCounter(counters.value!, ref.watch(staffSelectionProvider).counterId);
    if (counter == null) return Center(child: Text(l10n.noCountersYet));
    final entries = board.value!;

    final current = entries
        .where((e) =>
            e.ticket.counterId == counter.id &&
            (e.ticket.status == TicketStatus.called || e.ticket.status == TicketStatus.inService))
        .firstOrNull;
    final others = entries.where((e) => e != current).toList();
    final waitingCount = entries.where((e) => e.ticket.status == TicketStatus.waiting).length;
    final auto = branch.assignmentMode == AssignmentMode.auto;

    bool needsCheckIn(BoardEntry e) =>
        branch.requireCheckIn && e.ticket.status == TicketStatus.waiting && e.ticket.checkedInAt == null;
    // FR-29 manual assignment: staff may pick a specific customer.
    bool canCallHere(BoardEntry e) =>
        current == null &&
        counter.status == CounterStatus.open &&
        e.ticket.status == TicketStatus.waiting &&
        counter.serviceIds.contains(e.ticket.serviceId) &&
        (e.ticket.preferredCounterId == null || e.ticket.preferredCounterId == counter.id);

    final left = <Widget>[
      _WorkstationCard(staffBranch: widget.staffBranch, counter: counter),
      const SizedBox(height: 12),
      if (current != null)
        _ServingCard(
          entry: current,
          counter: counter,
          noShowMinutes: branch.noShowMinutes,
          triageEnabled: widget.triageEnabled,
          busy: _busy,
          offerCompleteAndNext: !auto && counter.status == CounterStatus.open,
          onAction: (a) => _run((key) => repo.act(current.ticket.id, a, idempotencyKey: key)),
          onCompleteAndNext: () => _run((key) async {
            await repo.act(current.ticket.id, TicketAction.complete, idempotencyKey: key);
            try {
              await repo.callNext(counter.id, idempotencyKey: '$key-next');
            } on AppFailure catch (e) {
              if (e.code != AppErrorCode.queueEmpty) rethrow;
            }
          }),
          onTransfer: () => _transfer(current),
        )
      else
        _CallNextCard(
          counter: counter,
          busy: _busy,
          auto: auto,
          onCallNext: () => _run((key) => repo.callNext(counter.id, idempotencyKey: key)),
        ),
      const SizedBox(height: 12),
      _TodayTiles(branchId: branch.id, counterId: counter.id),
    ];

    final right = <Widget>[
      _WaitingList(
        entries: others,
        waitingCount: waitingCount,
        triageEnabled: widget.triageEnabled,
        busy: _busy,
        needsCheckIn: needsCheckIn,
        canCallHere: canCallHere,
        onAdd: () => showWalkInDialog(context, ref, branch.id),
        onCallHere: (e) => _run((key) => repo.callTicket(counter.id, e.ticket.id, idempotencyKey: key)),
        onMenu: (e, v) => switch (v) {
          'triage' => _setTriage(e),
          'call' => _run((key) => repo.callTicket(counter.id, e.ticket.id, idempotencyKey: key)),
          'checkIn' => _run((key) => repo.act(e.ticket.id, TicketAction.checkIn, idempotencyKey: key)),
          _ => _run((key) => repo.act(e.ticket.id, TicketAction.cancel, idempotencyKey: key)),
        },
      ),
      const SizedBox(height: 12),
      _QuickWalkIn(branchId: branch.id),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 1000) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: left)),
                const SizedBox(width: 20),
                Expanded(flex: 5, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: right)),
              ],
            ),
          );
        }
        return ListView(padding: const EdgeInsets.all(16), children: [...left, const SizedBox(height: 12), ...right]);
      },
    );
  }

  /// FR-18: staff pick a level 1–5; the line re-sorts for everyone.
  Future<void> _setTriage(BoardEntry entry) async {
    final level = await pickTriageLevel(context, entry.displayName, entry.ticket.priority);
    if (level == null || level == entry.ticket.priority) return;
    await _run((key) => ref.read(staffQueueRepositoryProvider).setPriority(entry.ticket.id, level, idempotencyKey: key));
  }

  Future<void> _transfer(BoardEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final services = await ref.read(staffServicesProvider(branch.id).future);
    if (!mounted) return;
    final target = await showDialog<Service>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(l10n.transferTo),
        children: [
          for (final s in services)
            if (s.id != entry.ticket.serviceId)
              SimpleDialogOption(onPressed: () => Navigator.pop(context, s), child: Text(s.name)),
        ],
      ),
    );
    if (target == null) return;
    await _run((key) => ref
        .read(staffQueueRepositoryProvider)
        .transfer(entry.ticket.id, toServiceId: target.id, idempotencyKey: key));
  }
}

/// Shared triage picker (console and bed board).
Future<int?> pickTriageLevel(BuildContext context, String name, int current) {
  final l10n = AppLocalizations.of(context);
  return showDialog<int>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text('${l10n.setTriage} · $name'),
      children: [
        for (var l = 1; l <= 5; l++)
          SimpleDialogOption(
            key: Key('triage.$l'),
            onPressed: () => Navigator.pop(context, l),
            child: Row(
              children: [
                Icon(l == current ? Icons.radio_button_checked : Icons.radio_button_unchecked, size: 18),
                const SizedBox(width: 8),
                Text(l10n.triage(l)),
              ],
            ),
          ),
      ],
    ),
  );
}

class _WorkstationCard extends ConsumerWidget {
  const _WorkstationCard({required this.staffBranch, required this.counter});

  final StaffBranch staffBranch;
  final Counter counter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final name = ref.watch(sessionControllerProvider).value?.name;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(Icons.circle,
                size: 12, color: counter.status == CounterStatus.open ? context.tones.success : theme.colorScheme.outline),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.activeWorkstation.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1, color: theme.colorScheme.onSurfaceVariant)),
                  Text('${staffBranch.business.name} · ${counter.name} (${staffBranch.branch.name})',
                      style: theme.textTheme.titleMedium),
                  if (name != null) ...[
                    const SizedBox(height: 6),
                    Pill(icon: Icons.badge_outlined, label: l10n.staffName(name)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServingCard extends StatelessWidget {
  const _ServingCard({
    required this.entry,
    required this.counter,
    required this.noShowMinutes,
    required this.triageEnabled,
    required this.busy,
    required this.offerCompleteAndNext,
    required this.onAction,
    required this.onCompleteAndNext,
    required this.onTransfer,
  });

  final BoardEntry entry;
  final Counter counter;
  final int noShowMinutes;
  final bool triageEnabled;
  final bool busy;
  final bool offerCompleteAndNext;
  final void Function(TicketAction) onAction;
  final VoidCallback onCompleteAndNext;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = entry.ticket;
    final inService = t.status == TicketStatus.inService;

    Widget secondary(TicketAction a, IconData icon, {bool danger = false}) => OutlinedButton.icon(
          key: Key('staff.action.${a.wire}'),
          style: OutlinedButton.styleFrom(
            foregroundColor: danger ? theme.colorScheme.error : theme.colorScheme.primary,
            backgroundColor: danger ? theme.colorScheme.errorContainer.withValues(alpha: 0.35) : context.tones.infoSoft,
            side: BorderSide.none,
          ),
          icon: Icon(icon, size: 18),
          label: Text(l10n.ticketAction(a)),
          onPressed: busy ? null : (a == TicketAction.transfer ? onTransfer : () => onAction(a)),
        );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 6, color: theme.colorScheme.primary),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.content_cut, size: 16, color: theme.colorScheme.primary),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(l10n.nowServingAt(counter.name).toUpperCase(),
                                    style: theme.textTheme.labelMedium?.copyWith(
                                        color: theme.colorScheme.primary, fontWeight: FontWeight.w700, letterSpacing: 1)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(entry.displayName, style: theme.textTheme.headlineMedium),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(entry.serviceName, style: theme.textTheme.titleSmall),
                              if (triageEnabled) TriageChip(level: t.priority, urgentFlag: t.urgentFlag),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Pill(
                          dot: true,
                          label: l10n.ticketStatus(t.status),
                          background: inService ? context.tones.successSoft : context.tones.amberSoft,
                          foreground: inService ? context.tones.success : context.tones.amberInk,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
                          decoration: BoxDecoration(
                            color: context.tones.infoSoft.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(l10n.tokenLabel.toUpperCase(), style: theme.textTheme.labelSmall),
                              const SizedBox(width: 8),
                              Text(t.tokenLabel,
                                  key: const Key('staff.current.token'),
                                  style: theme.textTheme.displayMedium?.copyWith(color: context.tones.tealDark)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _TimerPanel(ticket: t, noShowMinutes: noShowMinutes),
                const SizedBox(height: 14),
                if (inService)
                  FilledButton(
                    key: Key(offerCompleteAndNext ? 'staff.action.completeNext' : 'staff.action.complete'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    onPressed: busy ? null : (offerCompleteAndNext ? onCompleteAndNext : () => onAction(TicketAction.complete)),
                    child: ButtonLabel(
                      icon: const Icon(Icons.check_circle_outline),
                      label: offerCompleteAndNext ? l10n.completeAndNext : l10n.ticketAction(TicketAction.complete),
                    ),
                  )
                else
                  FilledButton(
                    key: const Key('staff.action.start'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    onPressed: busy ? null : () => onAction(TicketAction.start),
                    child: ButtonLabel(icon: const Icon(Icons.play_arrow_rounded), label: l10n.startService),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (inService && offerCompleteAndNext) secondary(TicketAction.complete, Icons.check),
                    if (inService) secondary(TicketAction.transfer, Icons.swap_horiz),
                    if (!inService) ...[
                      secondary(TicketAction.recall, Icons.campaign_outlined),
                      secondary(TicketAction.skip, Icons.redo),
                      secondary(TicketAction.noShow, Icons.person_off_outlined, danger: true),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Elapsed time in service (or since called), with expected duration.
class _TimerPanel extends ConsumerStatefulWidget {
  const _TimerPanel({required this.ticket, required this.noShowMinutes});

  final Ticket ticket;
  final int noShowMinutes;

  @override
  ConsumerState<_TimerPanel> createState() => _TimerPanelState();
}

class _TimerPanelState extends ConsumerState<_TimerPanel> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = widget.ticket;
    final now = ref.read(clockProvider)();
    final from = t.startedAt ?? t.calledAt;
    final elapsed = from == null || now.isBefore(from) ? Duration.zero : now.difference(from);
    final mmss =
        '${elapsed.inMinutes.toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
    final services = ref.watch(staffServicesProvider(t.branchId)).value ?? const <Service>[];
    final avg = services.where((s) => s.id == t.serviceId).firstOrNull?.avgMinutes;
    final inService = t.status == TicketStatus.inService;
    final pct = avg == null || avg == 0 ? 0 : (elapsed.inSeconds / (avg * 60) * 100).clamp(0, 999).round();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: context.tones.infoSoft.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: theme.colorScheme.primary, borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.timer_outlined, color: Theme.of(context).colorScheme.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(mmss, key: const Key('staff.timer'), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                    const SizedBox(width: 8),
                    Text((inService ? l10n.elapsedLabel : l10n.ticketStatus(t.status)).toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary)),
                  ],
                ),
                Text(
                  inService && avg != null
                      ? l10n.estDurationProgress(avg, pct)
                      : l10n.arriveWithin((widget.noShowMinutes - elapsed.inMinutes).clamp(0, 999)),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (inService && avg != null)
            SizedBox(
              width: 120,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (pct / 100).clamp(0, 1).toDouble(),
                  minHeight: 8,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: pct > 100 ? context.tones.amber : theme.colorScheme.primary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CallNextCard extends StatelessWidget {
  const _CallNextCard({required this.counter, required this.busy, required this.auto, required this.onCallNext});

  final Counter counter;
  final bool busy;
  final bool auto;
  final VoidCallback onCallNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final open = counter.status == CounterStatus.open;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: context.tones.tealSoft,
                  child: Icon(Icons.campaign_outlined, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.readyForNext, style: theme.textTheme.titleMedium)),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton(
              key: const Key('staff.callNext'),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64), textStyle: theme.textTheme.titleMedium),
              onPressed: busy || !open ? null : onCallNext,
              child: ButtonLabel(icon: const Icon(Icons.campaign_outlined), label: l10n.callNext),
            ),
            if (auto && open) ...[
              const SizedBox(height: 8),
              Text(l10n.autoAssignOn, key: const Key('staff.autoHint'), textAlign: TextAlign.center),
            ],
            if (!open) ...[
              const SizedBox(height: 8),
              Text(l10n.openCounterToCall, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

class _TodayTiles extends ConsumerWidget {
  const _TodayTiles({required this.branchId, required this.counterId});

  final String branchId;
  final String counterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(counterTodayProvider((branchId: branchId, counterId: counterId))).value;
    final money = NumberFormat.compact(locale: l10n.localeName);
    Widget tile(String label, String value) => Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
        );
    return Row(
      children: [
        tile(l10n.servedToday, '${s?.served ?? 0}'),
        const SizedBox(width: 8),
        tile(l10n.kpiAvgService, s?.avgService == null ? l10n.noValue : l10n.minutesValue(s!.avgService!.inMinutes)),
        const SizedBox(width: 8),
        tile(l10n.revenueToday, l10n.priceLabel(money.format(s?.revenue ?? 0))),
      ],
    );
  }
}

class _WaitingList extends ConsumerWidget {
  const _WaitingList({
    required this.entries,
    required this.waitingCount,
    required this.triageEnabled,
    required this.busy,
    required this.needsCheckIn,
    required this.canCallHere,
    required this.onAdd,
    required this.onCallHere,
    required this.onMenu,
  });

  final List<BoardEntry> entries;
  final int waitingCount;
  final bool triageEnabled;
  final bool busy;
  final bool Function(BoardEntry) needsCheckIn;
  final bool Function(BoardEntry) canCallHere;
  final VoidCallback onAdd;
  final void Function(BoardEntry) onCallHere;
  final void Function(BoardEntry, String) onMenu;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.read(clockProvider)();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(l10n.waitingListHeader, style: theme.textTheme.titleLarge),
                      Pill(
                        key: const Key('staff.waitingCount'),
                        label: l10n.waitingCount(waitingCount),
                        background: theme.colorScheme.primary,
                        foreground: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ],
                  ),
                ),
                FilledButton.tonalIcon(
                  key: const Key('staff.addWalkIn'),
                  icon: const Icon(Icons.person_add_alt),
                  label: Text(l10n.addShort),
                  onPressed: onAdd,
                ),
              ],
            ),
          ),
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(l10n.queueEmptyMessage)),
          ),
        for (final e in entries) _row(context, e, now),
      ],
    );
  }

  Widget _row(BuildContext context, BoardEntry e, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = e.ticket;
    final waited = t.queueEnteredAt == null ? null : now.difference(t.queueEnteredAt!).inMinutes;
    final menuable = t.status == TicketStatus.waiting || t.status == TicketStatus.booked;

    return Card(
      key: Key('staff.entry.${t.id}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(color: context.tones.infoSoft, borderRadius: BorderRadius.circular(10)),
              child: Column(
                children: [
                  Text('NO.', style: theme.textTheme.labelSmall),
                  Text(t.tokenLabel, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(e.displayName, style: theme.textTheme.titleSmall),
                      if (t.source == TicketSource.web)
                        Tooltip(
                          message: l10n.webBadge,
                          child: Pill(
                            key: Key('webBadge.${t.id}'),
                            icon: Icons.public,
                            label: l10n.webBadge,
                            background: context.tones.infoSoft,
                            foreground: context.tones.info,
                          ),
                        )
                      else if (t.source == TicketSource.app)
                        Pill(label: l10n.onlineJoin, background: context.tones.infoSoft, foreground: context.tones.info),
                      if (t.slotTime != null) Pill(label: l10n.bookedAt(l10n.timeOf(t.slotTime!))),
                      if (needsCheckIn(e))
                        Pill(label: l10n.notCheckedIn, background: context.tones.amberSoft, foreground: context.tones.amberInk),
                      if (e.preferredCounterName != null && e.counterName == null)
                        Pill(label: l10n.forStaff(e.preferredCounterName!)),
                      if (isHeld(t, now))
                        Pill(
                          key: Key('board.held.${t.id}'),
                          icon: Icons.more_time,
                          label: l10n.heldUntilPill(l10n.timeOf(t.heldUntil!)),
                          background: context.tones.infoSoft,
                          foreground: context.tones.info,
                        ),
                      if (triageEnabled) TriageChip(level: t.priority, urgentFlag: t.urgentFlag),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      e.serviceName,
                      if (e.counterName != null)
                        l10n.atCounter(e.counterName!)
                      else if (t.status == TicketStatus.waiting && waited != null)
                        l10n.waitedMinutes(waited)
                      else
                        l10n.ticketStatus(t.status),
                    ].join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            if (canCallHere(e))
              IconButton.filledTonal(
                key: Key('staff.callThis.${t.id}'),
                tooltip: l10n.callTokenToMyCounter(t.tokenLabel),
                icon: const Icon(Icons.play_arrow_rounded),
                onPressed: busy ? null : () => onCallHere(e),
              ),
            if (menuable)
              PopupMenuButton<String>(
                key: Key('staff.entryMenu.${t.id}'),
                tooltip: l10n.moreActionsForToken(t.tokenLabel),
                enabled: !busy,
                itemBuilder: (_) => [
                  if (canCallHere(e)) PopupMenuItem(value: 'call', child: Text(l10n.callToMyCounter)),
                  if (triageEnabled) PopupMenuItem(value: 'triage', child: Text(l10n.setTriage)),
                  if (needsCheckIn(e) || t.status == TicketStatus.booked)
                    PopupMenuItem(value: 'checkIn', child: Text(l10n.actionCheckIn)),
                  PopupMenuItem(value: 'cancel', child: Text(l10n.actionCancel)),
                ],
                onSelected: (v) => onMenu(e, v),
              ),
          ],
        ),
      ),
    );
  }
}

/// Inline walk-in form (FR-8); the "+ Add" dialog has phone and staff choice.
class _QuickWalkIn extends ConsumerStatefulWidget {
  const _QuickWalkIn({required this.branchId});

  final String branchId;

  @override
  ConsumerState<_QuickWalkIn> createState() => _QuickWalkInState();
}

class _QuickWalkInState extends ConsumerState<_QuickWalkIn> {
  final _name = TextEditingController();
  String? _serviceId;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _add(List<Service> services) async {
    final l10n = AppLocalizations.of(context);
    if (_name.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final serviceId = _serviceId ?? services.first.id;
    Ticket? created;
    final ok = await runAction(context, () async {
      created = await ref.read(staffQueueRepositoryProvider).addWalkIn(
            branchId: widget.branchId,
            serviceId: serviceId,
            name: _name.text.trim(),
            idempotencyKey: const Uuid().v4(),
          );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok && created != null) {
      _name.clear();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.walkInAdded(created!.tokenLabel))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final services =
        (ref.watch(staffServicesProvider(widget.branchId)).value ?? const <Service>[]).where((s) => s.isActive).toList();
    if (services.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.add_circle_outline, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(l10n.quickWalkIn.toUpperCase(),
                    style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: 1)),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 200,
                  child: TextField(
                    key: const Key('quickWalkIn.name'),
                    controller: _name,
                    decoration: InputDecoration(hintText: l10n.customerNameHint, isDense: true),
                    onSubmitted: (_) => _add(services),
                  ),
                ),
                // Fixed width: long "name (Rs price)" labels shorten instead of
                // overflowing on phones.
                SizedBox(
                  width: 260,
                  child: DropdownButton<String>(
                    value: _serviceId ?? services.first.id,
                    isExpanded: true,
                    underline: const SizedBox(),
                  items: [
                    for (final s in services)
                      DropdownMenuItem(
                        value: s.id,
                        child: Text(s.price == null ? s.name : '${s.name} (${l10n.priceLabel(s.price.toString())})', overflow: TextOverflow.ellipsis),
                      ),
                  ],
                    onChanged: (v) => setState(() => _serviceId = v),
                  ),
                ),
                FilledButton.icon(
                  key: const Key('quickWalkIn.submit'),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.add),
                  onPressed: _busy ? null : () => _add(services),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Triage level as a "T2"-style chip, plus a ❗ when the patient flagged
/// "urgent". Icon + text, colour only supports (ADR-010).
class TriageChip extends StatelessWidget {
  const TriageChip({super.key, required this.level, this.urgentFlag = false});

  final int level;
  final bool urgentFlag;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final high = level <= 2;
    return Wrap(
      spacing: 4,
      children: [
        Tooltip(
          message: l10n.triage(level),
          child: Container(
            key: Key('triageChip.$level'),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: high ? scheme.errorContainer : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              l10n.triageChip(level),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: high ? scheme.onErrorContainer : scheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ),
        if (urgentFlag)
          Tooltip(
            message: l10n.urgentFlagged,
            child: Icon(Icons.priority_high, key: const Key('urgentFlag'), size: 16, color: scheme.error),
          ),
      ],
    );
  }
}
