import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../app/language_button.dart';
import '../../../app/sign_out_button.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/ticket_status.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../data/staff_console_providers.dart';
import '../domain/staff_queue_repository.dart';
import 'staff_console_providers.dart';
import 'walk_in_dialog.dart';

/// Staff console (FR-8, FR-10): pick branch + counter, open it, call next,
/// act on the current ticket, see the waiting line, add walk-ins.
class StaffConsoleScreen extends ConsumerWidget {
  const StaffConsoleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final branches = ref.watch(myBranchesProvider);
    final selection = ref.watch(staffSelectionProvider);

    return branches.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text(failureMessage(l10n, e)))),
      data: (list) {
        if (list.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.staffConsoleTitle), actions: const [LanguageButton(), SignOutButton()]),
            body: Center(child: Text(l10n.noBranches)),
          );
        }
        final current =
            list.firstWhere((b) => b.branch.id == selection.branchId, orElse: () => list.first);
        final branch = current.branch;
        return Scaffold(
          appBar: AppBar(
            title: Text(l10n.staffConsoleTitle),
            actions: [
              if (list.length > 1)
                DropdownButton<String>(
                  value: branch.id,
                  underline: const SizedBox(),
                  items: [
                    for (final b in list)
                      DropdownMenuItem(
                        value: b.branch.id,
                        child: Text('${b.business.name} · ${b.branch.name}'),
                      ),
                  ],
                  onChanged: (id) => ref.read(staffSelectionProvider.notifier).selectBranch(id!),
                ),
              if (current.business.has(BusinessModule.beds))
                IconButton(
                  key: const Key('staff.beds'),
                  tooltip: l10n.bedBoardTitle,
                  icon: const Icon(Icons.bed_outlined),
                  onPressed: () => context.go(Routes.beds(current.business.id)),
                ),
              if (current.isAdmin)
                IconButton(
                  key: const Key('staff.reports'),
                  tooltip: l10n.reportsTitle,
                  icon: const Icon(Icons.insights_outlined),
                  onPressed: () => context.go(Routes.reports(current.business.id)),
                ),
              if (current.isAdmin)
                IconButton(
                  key: const Key('staff.setup'),
                  tooltip: l10n.businessSetupTitle,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.go(Routes.setup(current.business.id)),
                ),
              IconButton(
                tooltip: l10n.findPlaceTitle,
                icon: const Icon(Icons.storefront_outlined),
                onPressed: () => context.go(Routes.customer),
              ),
              const LanguageButton(),
          const SignOutButton(),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const Key('staff.addWalkIn'),
            icon: const Icon(Icons.person_add_alt),
            label: Text(l10n.addWalkIn),
            onPressed: () => showWalkInDialog(context, ref, branch.id),
          ),
          body: Column(
            children: [
              if (current.business.status != BusinessStatus.approved)
                MaterialBanner(
                  key: const Key('staff.pendingBanner'),
                  content: Text(current.business.status == BusinessStatus.pending
                      ? l10n.businessPendingNotice
                      : l10n.businessSuspendedNotice),
                  actions: const [SizedBox.shrink()],
                ),
              Expanded(
                child: _BranchConsole(
                  branch: branch,
                  selectedCounterId: selection.counterId,
                  triageEnabled: current.business.has(BusinessModule.triage),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BranchConsole extends ConsumerStatefulWidget {
  const _BranchConsole({
    required this.branch,
    required this.selectedCounterId,
    this.triageEnabled = false,
  });

  final Branch branch;
  final String? selectedCounterId;

  /// FR-18: show triage chips and "Set triage level".
  final bool triageEnabled;

  @override
  ConsumerState<_BranchConsole> createState() => _BranchConsoleState();
}

class _BranchConsoleState extends ConsumerState<_BranchConsole> {
  bool _busy = false;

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
    final counters = ref.watch(staffCountersProvider(widget.branch.id));
    final board = ref.watch(staffBoardProvider(widget.branch.id));

    if (counters.isLoading && !counters.hasValue || board.isLoading && !board.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = counters.error ?? board.error;
    if (error != null && (!counters.hasValue || !board.hasValue)) {
      return Center(child: Text(failureMessage(l10n, error)));
    }

    final counterList = counters.value!;
    final entries = board.value!;
    if (counterList.isEmpty) return Center(child: Text(l10n.noCountersYet));

    final counter = counterList.firstWhere(
      (c) => c.id == widget.selectedCounterId,
      orElse: () => counterList.firstWhere((c) => c.status == CounterStatus.open,
          orElse: () => counterList.first),
    );
    final current = entries
        .where((e) =>
            e.ticket.counterId == counter.id &&
            (e.ticket.status == TicketStatus.called || e.ticket.status == TicketStatus.inService))
        .firstOrNull;
    final others = entries.where((e) => e != current).toList();
    final waitingCount = entries.where((e) => e.ticket.status == TicketStatus.waiting).length;
    bool needsCheckIn(BoardEntry e) =>
        widget.branch.requireCheckIn &&
        e.ticket.status == TicketStatus.waiting &&
        e.ticket.checkedInAt == null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        // Counter picker + status
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            DropdownButton<String>(
              key: const Key('staff.counter'),
              value: counter.id,
              items: [
                for (final c in counterList)
                  DropdownMenuItem(value: c.id, child: Text('${c.name} · ${l10n.counterStatus(c.status)}')),
              ],
              onChanged: (id) {
                ref.read(staffSelectionProvider.notifier)
                  ..selectBranch(widget.branch.id)
                  ..selectCounter(id!);
              },
            ),
            SegmentedButton<CounterStatus>(
              key: const Key('staff.counterStatus'),
              segments: [
                for (final s in CounterStatus.values)
                  ButtonSegment(value: s, label: Text(l10n.counterStatus(s))),
              ],
              selected: {counter.status},
              onSelectionChanged: _busy
                  ? null
                  : (s) {
                      // Pin the selection so opening another counter doesn't switch views.
                      ref.read(staffSelectionProvider.notifier)
                        ..selectBranch(widget.branch.id)
                        ..selectCounter(counter.id);
                      _run((key) => repo.setCounterStatus(counter.id, s.single, idempotencyKey: key));
                    },
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Current ticket or "Call next"
        if (current != null)
          _CurrentTicketCard(
            entry: current,
            triageEnabled: widget.triageEnabled,
            busy: _busy,
            onAction: (action) => _run((key) => repo.act(current.ticket.id, action, idempotencyKey: key)),
            onTransfer: () => _transfer(current),
          )
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  FilledButton.icon(
                    key: const Key('staff.callNext'),
                    icon: const Icon(Icons.campaign_outlined),
                    label: Text(l10n.callNext),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
                    onPressed: _busy || counter.status != CounterStatus.open
                        ? null
                        : () => _run((key) => repo.callNext(counter.id, idempotencyKey: key)),
                  ),
                  if (counter.status != CounterStatus.open) ...[
                    const SizedBox(height: 8),
                    Text(l10n.openCounterToCall),
                  ],
                ],
              ),
            ),
          ),
        const SizedBox(height: 24),

        // The line
        Text(l10n.waitingListTitle(waitingCount), style: Theme.of(context).textTheme.titleMedium),
        if (others.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text(l10n.queueEmptyMessage)),
          ),
        for (final e in others)
          ListTile(
            key: Key('staff.entry.${e.ticket.id}'),
            leading: CircleAvatar(child: Text(e.ticket.tokenLabel, style: const TextStyle(fontSize: 12))),
            title: Row(
              children: [
                Flexible(child: Text(e.displayName, overflow: TextOverflow.ellipsis)),
                if (widget.triageEnabled) ...[
                  const SizedBox(width: 8),
                  TriageChip(level: e.ticket.priority, urgentFlag: e.ticket.urgentFlag),
                ],
              ],
            ),
            subtitle: Text([
              e.serviceName,
              if (e.counterName != null)
                l10n.atCounter(e.counterName!)
              else if (e.ticket.status == TicketStatus.booked && e.ticket.slotTime != null)
                l10n.bookedAt(l10n.timeOf(e.ticket.slotTime!))
              else
                l10n.ticketStatus(e.ticket.status),
              if (e.ticket.slotTime != null && e.ticket.status == TicketStatus.waiting)
                l10n.bookedAt(l10n.timeOf(e.ticket.slotTime!)),
              if (needsCheckIn(e)) l10n.notCheckedIn,
            ].join(' · ')),
            trailing: e.ticket.status == TicketStatus.waiting || e.ticket.status == TicketStatus.booked
                ? PopupMenuButton<String>(
                    key: Key('staff.entryMenu.${e.ticket.id}'),
                    enabled: !_busy,
                    itemBuilder: (_) => [
                      if (widget.triageEnabled)
                        PopupMenuItem(value: 'triage', child: Text(l10n.setTriage)),
                      if (needsCheckIn(e) || e.ticket.status == TicketStatus.booked)
                        PopupMenuItem(value: 'checkIn', child: Text(l10n.actionCheckIn)),
                      PopupMenuItem(value: 'cancel', child: Text(l10n.actionCancel)),
                    ],
                    onSelected: (v) => switch (v) {
                      'triage' => _setTriage(e),
                      'checkIn' => _run((key) => repo.act(e.ticket.id, TicketAction.checkIn, idempotencyKey: key)),
                      _ => _run((key) => repo.act(e.ticket.id, TicketAction.cancel, idempotencyKey: key)),
                    },
                  )
                : null,
          ),
      ],
    );
  }

  /// FR-18: staff pick a level 1–5; the line re-sorts for everyone.
  Future<void> _setTriage(BoardEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final level = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${l10n.setTriage} · ${entry.displayName}'),
        children: [
          for (var l = 1; l <= 5; l++)
            SimpleDialogOption(
              key: Key('triage.$l'),
              onPressed: () => Navigator.pop(context, l),
              child: Row(
                children: [
                  Icon(l == entry.ticket.priority ? Icons.radio_button_checked : Icons.radio_button_unchecked, size: 18),
                  const SizedBox(width: 8),
                  Text(l10n.triage(l)),
                ],
              ),
            ),
        ],
      ),
    );
    if (level == null || level == entry.ticket.priority) return;
    await _run((key) => ref.read(staffQueueRepositoryProvider).setPriority(entry.ticket.id, level, idempotencyKey: key));
  }

  Future<void> _transfer(BoardEntry entry) async {
    final l10n = AppLocalizations.of(context);
    final services = await ref.read(staffServicesProvider(widget.branch.id).future);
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

class _CurrentTicketCard extends StatelessWidget {
  const _CurrentTicketCard({
    this.triageEnabled = false,
    required this.entry,
    required this.busy,
    required this.onAction,
    required this.onTransfer,
  });

  final BoardEntry entry;
  final bool triageEnabled;
  final bool busy;
  final void Function(TicketAction) onAction;
  final VoidCallback onTransfer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = entry.ticket;
    final actions = allowedActions(t.status).where((a) => a != TicketAction.checkIn);

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.nowServing, style: theme.textTheme.labelLarge),
            Row(
              children: [
                Text(t.tokenLabel, key: const Key('staff.current.token'), style: theme.textTheme.displaySmall),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.displayName, style: theme.textTheme.titleMedium),
                      if (triageEnabled)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: TriageChip(level: entry.ticket.priority, urgentFlag: entry.ticket.urgentFlag),
                        ),
                      Text('${entry.serviceName} · ${l10n.ticketStatus(t.status)}'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in actions)
                  if (a == TicketAction.complete || a == TicketAction.start)
                    FilledButton(
                      key: Key('staff.action.${a.wire}'),
                      onPressed: busy ? null : () => onAction(a),
                      child: Text(l10n.ticketAction(a)),
                    )
                  else
                    OutlinedButton(
                      key: Key('staff.action.${a.wire}'),
                      onPressed: busy ? null : (a == TicketAction.transfer ? onTransfer : () => onAction(a)),
                      child: Text(l10n.ticketAction(a)),
                    ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Triage level as "T2 · Emergent"-style chip, plus an "urgent" marker when the
/// patient flagged it. Icon + text, colour only supports (ADR-010).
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

