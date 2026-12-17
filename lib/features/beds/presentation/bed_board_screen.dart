import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/domain/bed_status.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/realtime/live_query.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/run_action.dart';
import '../../staff_console/domain/staff_queue_repository.dart';
import '../../staff_console/presentation/staff_console_providers.dart';
import '../../staff_console/data/staff_console_providers.dart';
import '../../staff_console/presentation/staff_console_screen.dart' show TriageChip, pickTriageLevel;
import '../../staff_console/presentation/staff_shell.dart';
import '../../../app/theme.dart';
import '../../../core/domain/ticket_status.dart';
import '../data/bed_providers.dart';
import '../domain/bed_repository.dart';

final bedBoardProvider = StreamProvider.autoDispose.family<List<WardView>, String>(
  (ref, branchId) => liveQuery(ref, branchId, () => ref.read(bedRepositoryProvider).bedBoard(branchId)),
);

/// Status look: always icon + label, colour is only a supporting cue.
({IconData icon, Color color}) bedStyle(BuildContext context, BedStatus s) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  return switch (s) {
    BedStatus.available => (icon: Icons.check_circle_outline, color: dark ? const Color(0xFF0AAC23) : const Color(0xFF008A17)),
    BedStatus.reserved => (icon: Icons.bookmark_outline, color: dark ? const Color(0xFF9887EF) : const Color(0xFF6A4CE2)),
    BedStatus.occupied => (icon: Icons.hotel, color: dark ? const Color(0xFF338CED) : const Color(0xFF257DE0)),
    BedStatus.cleaning => (icon: Icons.cleaning_services_outlined, color: dark ? const Color(0xFFD28E05) : const Color(0xFFB07800)),
    BedStatus.maintenance => (icon: Icons.build_outlined, color: Theme.of(context).colorScheme.outline),
  };
}

/// FR-18–21: live bed board with triage queue (Stitch "Hospital Triage & Bed
/// Management"). No diagnoses or vitals are ever shown or stored (AGENTS.md).
class BedBoardScreen extends ConsumerWidget {
  const BedBoardScreen({super.key, required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return StaffShell(
      tab: StaffSection.beds,
      businessId: businessId,
      builder: (context, sb) => _Board(staffBranch: sb),
    );
  }
}

class _Board extends ConsumerStatefulWidget {
  const _Board({required this.staffBranch});

  final StaffBranch staffBranch;

  @override
  ConsumerState<_Board> createState() => _BoardState();
}

class _BoardState extends ConsumerState<_Board> {
  String? _selectedTicketId;

  StaffBranch get staffBranch => widget.staffBranch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final branchId = staffBranch.branch.id;
    final board = ref.watch(bedBoardProvider(branchId));
    final queue = ref.watch(staffBoardProvider(branchId)).value ?? const <BoardEntry>[];

    return board.when(
      loading: () => const LoadingSkeleton(),
      error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(bedBoardProvider(branchId))),
      data: (wards) {
        final all = [for (final w in wards) ...w.beds];
        int count(BedStatus s) => all.where((b) => b.bed.status == s).length;
        final tiles = [
          ('available', l10n.bedsReady, count(BedStatus.available), Icons.check_circle_outline, BedStatus.available),
          ('occupied', l10n.bedsInUse, count(BedStatus.occupied), Icons.hotel, BedStatus.occupied),
          ('cleaning', l10n.bedsCleaningShort, count(BedStatus.cleaning), Icons.cleaning_services_outlined, BedStatus.cleaning),
          ('reserved', l10n.bedsHeld, count(BedStatus.reserved), Icons.bookmark_outline, BedStatus.reserved),
          ('maintenance', l10n.bedsOutOfService, count(BedStatus.maintenance), Icons.build_outlined, BedStatus.maintenance),
        ];

        final summary = Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (key, label, n, icon, status) in tiles)
              SizedBox(
                width: 170,
                child: Card(
                  key: Key('beds.tile.$key'),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(label, style: theme.textTheme.bodySmall),
                              Text('$n', style: theme.textTheme.headlineMedium),
                            ],
                          ),
                        ),
                        CircleAvatar(
                          backgroundColor: bedStyle(context, status).color.withValues(alpha: 0.14),
                          child: Icon(icon, color: bedStyle(context, status).color),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );

        final wardCards = [
          for (final w in wards)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Icon(Icons.circle, size: 10, color: theme.colorScheme.primary),
                        Text('${w.ward.name} · ${l10n.wardType(w.ward.type)}', style: theme.textTheme.titleMedium),
                        Pill(label: l10n.wardOccupancy(w.countWhere((b) => b.bed.status == BedStatus.occupied), w.beds.length)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final b in w.beds)
                          _BedCard(
                            view: b,
                            onTap: staffBranch.mayManageBeds ? () => _actions(context, ref, b, wards) : null,
                          ),
                      ],
                    ),
                    _Waitlist(
                      ward: w,
                      canManage: staffBranch.mayManageBeds,
                      onAdd: () => _addToWaitlist(context, ref, w),
                      onRemove: (entryId) => runAction(context,
                          () => ref.read(bedRepositoryProvider).removeFromWaitlist(entryId, idempotencyKey: const Uuid().v4())),
                    ),
                  ],
                ),
              ),
            ),
        ];

        final triage = _TriagePanel(
          entries: queue.where((e) => e.ticket.status.isActive).toList(),
          wards: wards,
          selectedTicketId: _selectedTicketId,
          canManage: staffBranch.mayManageBeds,
          onSelect: (id) => setState(() => _selectedTicketId = id),
          onAssign: (e) => _assignFor(context, e, wards),
          onRetriage: (e) async {
            final level = await pickTriageLevel(context, e.displayName, e.ticket.priority);
            if (level == null || !context.mounted) return;
            await runAction(context,
                () => ref.read(staffQueueRepositoryProvider).setPriority(e.ticket.id, level, idempotencyKey: const Uuid().v4()));
          },
        );

        return LayoutBuilder(
          builder: (context, c) {
            final header = [
              Text('${staffBranch.business.name} · ${staffBranch.branch.name}', style: theme.textTheme.titleLarge),
              if (!staffBranch.mayManageBeds)
                Text(l10n.viewOnly, style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: 12),
              summary,
              const SizedBox(height: 12),
            ];
            if (c.maxWidth >= 1000) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ...header,
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: Column(children: wardCards)),
                        const SizedBox(width: 16),
                        Expanded(flex: 2, child: triage),
                      ],
                    ),
                  ],
                ),
              );
            }
            return ListView(padding: const EdgeInsets.all(16), children: [...header, ...wardCards, triage]);
          },
        );
      },
    );
  }

  /// Assign a bed to the selected patient: free beds and beds held for them.
  Future<void> _assignFor(BuildContext context, BoardEntry e, List<WardView> wards) async {
    final l10n = AppLocalizations.of(context);
    final options = [
      for (final w in wards)
        for (final b in w.beds)
          if (b.bed.status == BedStatus.available ||
              (b.bed.status == BedStatus.reserved && b.reservedForTicketId == e.ticket.id))
            (w, b),
    ];
    final picked = await showDialog<BedView>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${l10n.assignBed} · ${e.displayName}'),
        children: [
          if (options.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noFreeBeds)),
          for (final (w, b) in options)
            SimpleDialogOption(
              key: Key('assign.target.${b.bed.id}'),
              onPressed: () => Navigator.pop(context, b),
              child: Text('${b.bed.label} · ${w.ward.name}'),
            ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    await _guarded(context, ref,
        () => ref.read(bedRepositoryProvider).assignBed(picked.bed.id, e.ticket.id, idempotencyKey: const Uuid().v4()));
  }

  Future<void> _actions(BuildContext context, WidgetRef ref, BedView b, List<WardView> wards) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(bedRepositoryProvider);
    String key() => const Uuid().v4();

    final options = <(String, Key, Future<void> Function())>[
      if (b.bed.status == BedStatus.reserved && b.reservedForTicketId != null) ...[
        (l10n.admitPatient(b.reservedForName ?? ''), const Key('bed.admitReserved'),
            () => _guarded(context, ref,
                () => repo.assignBed(b.bed.id, b.reservedForTicketId!, idempotencyKey: key()))),
        (l10n.cancelReservation, const Key('bed.cancelReservation'), () => _cancelReservation(context, ref, b)),
      ],
      if (b.bed.status == BedStatus.available) ...[
        (l10n.assignPatient, const Key('bed.assign'), () => _assign(context, ref, b)),
        (l10n.reserveForPatient, const Key('bed.reserve'), () => _assign(context, ref, b, reserve: true)),
      ],
      if (b.bed.status == BedStatus.occupied) ...[
        (l10n.transferPatient, const Key('bed.transfer'), () => _transfer(context, ref, b, wards)),
        (l10n.discharge, const Key('bed.discharge'), () => _discharge(context, ref, b)),
      ],
      if (b.bed.status == BedStatus.cleaning)
        (l10n.markCleaned, const Key('bed.cleaned'),
            () => runAction(context, () => repo.markBedCleaned(b.bed.id, idempotencyKey: key()))),
      if (b.bed.status == BedStatus.available)
        (l10n.startMaintenance, const Key('bed.maintenance'),
            () => runAction(context, () => repo.setBedMaintenance(b.bed.id, true, idempotencyKey: key()))),
      if (b.bed.status == BedStatus.maintenance)
        (l10n.endMaintenance, const Key('bed.backInService'),
            () => runAction(context, () => repo.setBedMaintenance(b.bed.id, false, idempotencyKey: key()))),
    ];
    final chosen = await showModalBottomSheet<Future<void> Function()>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(b.bed.label, style: Theme.of(context).textTheme.titleMedium),
              subtitle: Text([
                l10n.bedStatus(b.bed.status),
                ?b.patientName,
                if (b.reservedForName != null) l10n.reservedFor(b.reservedForName!),
              ].join(' · ')),
            ),
            for (final (label, k, action) in options)
              ListTile(key: k, title: Text(label), onTap: () => Navigator.pop(context, action)),
          ],
        ),
      ),
    );
    if (chosen != null) await chosen();
  }

  /// Picks one of today's patients without a bed.
  Future<AdmissionCandidate?> _pickPatient(BuildContext context, WidgetRef ref, String title) async {
    final l10n = AppLocalizations.of(context);
    final candidates = await ref.read(bedRepositoryProvider).admissionCandidates(staffBranch.branch.id);
    if (!context.mounted) return null;
    return showDialog<AdmissionCandidate>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(title),
        children: [
          if (candidates.isEmpty)
            Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noCandidates)),
          for (final c in candidates)
            SimpleDialogOption(
              key: Key('bed.candidate.${c.ticketId}'),
              onPressed: () => Navigator.pop(context, c),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(child: Text(c.tokenLabel, style: const TextStyle(fontSize: 12))),
                title: Text(c.name),
                subtitle: Text('${c.serviceName} · ${l10n.triage(c.priority)}'),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _assign(BuildContext context, WidgetRef ref, BedView b, {bool reserve = false}) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(bedRepositoryProvider);
    final picked = await _pickPatient(
        context, ref, '${reserve ? l10n.reserveForPatient : l10n.assignPatient} · ${b.bed.label}');
    if (picked == null || !context.mounted) return;
    await _guarded(
      context,
      ref,
      () => reserve
          ? repo.reserveBed(b.bed.id, picked.ticketId, idempotencyKey: const Uuid().v4())
          : repo.assignBed(b.bed.id, picked.ticketId, idempotencyKey: const Uuid().v4()),
    );
  }

  Future<void> _addToWaitlist(BuildContext context, WidgetRef ref, WardView w) async {
    final l10n = AppLocalizations.of(context);
    final picked = await _pickPatient(context, ref, '${l10n.addToWaitlist} · ${w.ward.name}');
    if (picked == null || !context.mounted) return;
    await runAction(context,
        () => ref.read(bedRepositoryProvider).addToWaitlist(w.ward.id, picked.ticketId, idempotencyKey: const Uuid().v4()));
  }

  Future<void> _cancelReservation(BuildContext context, WidgetRef ref, BedView b) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.cancelReservationConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            key: const Key('bed.cancelReservation.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.cancelReservation),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await runAction(context,
        () => ref.read(bedRepositoryProvider).cancelReservation(b.bed.id, idempotencyKey: const Uuid().v4()));
  }

  Future<void> _transfer(BuildContext context, WidgetRef ref, BedView b, List<WardView> wards) async {
    final l10n = AppLocalizations.of(context);
    final free = [
      for (final w in wards)
        for (final x in w.beds)
          if (x.bed.status.canBeAssigned) (w, x),
    ];
    final picked = await showDialog<BedView>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${l10n.chooseBed} · ${b.patientName ?? ''}'),
        children: [
          if (free.isEmpty) Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noFreeBeds)),
          for (final (w, x) in free)
            SimpleDialogOption(
              key: Key('bed.target.${x.bed.id}'),
              onPressed: () => Navigator.pop(context, x),
              child: Text('${x.bed.label} · ${w.ward.name}'),
            ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    await _guarded(context, ref,
        () => ref.read(bedRepositoryProvider).transferBed(b.bed.id, picked.bed.id, idempotencyKey: const Uuid().v4()));
  }

  Future<void> _discharge(BuildContext context, WidgetRef ref, BedView b) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l10n.dischargeConfirm(b.patientName ?? '', b.bed.label)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            key: const Key('bed.discharge.confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.discharge),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await runAction(context,
        () => ref.read(bedRepositoryProvider).releaseBed(b.bed.id, idempotencyKey: const Uuid().v4()));
  }

  /// Runs a bed change; on BED_TAKEN the board is refetched (FLOW §5.3).
  Future<void> _guarded(BuildContext context, WidgetRef ref, Future<void> Function() action) async {
    final ok = await runAction(context, action);
    if (!ok) ref.invalidate(bedBoardProvider(staffBranch.branch.id));
  }
}

class _BedCard extends StatelessWidget {
  const _BedCard({required this.view, this.onTap});

  final BedView view;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final style = bedStyle(context, view.bed.status);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final body = switch (view.bed.status) {
      BedStatus.available => Row(children: [
          Icon(Icons.touch_app_outlined, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 4),
          Flexible(child: Text(l10n.tapToAssign, style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w600))),
        ]),
      BedStatus.occupied => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(view.patientName ?? '', style: theme.textTheme.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          if (view.since != null) Text(l10n.sinceTime(l10n.timeOf(view.since!)), style: muted),
          if (view.triage != null) Padding(padding: const EdgeInsets.only(top: 4), child: TriageChip(level: view.triage!)),
        ]),
      BedStatus.reserved => Text(
          view.reservedForName == null ? l10n.bedReserved : l10n.reservedFor(view.reservedForName!),
          style: theme.textTheme.titleSmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      BedStatus.cleaning => Text(l10n.bedCleaning, style: muted),
      BedStatus.maintenance => Text(l10n.bedMaintenance, style: muted),
    };
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 176, maxWidth: 176, minHeight: 120),
      child: Material(
        color: style.color.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: style.color.withValues(alpha: 0.45)),
        ),
        child: InkWell(
          key: Key('bed.${view.bed.id}'),
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    Text(view.bed.label, style: theme.textTheme.titleMedium),
                    Pill(
                      icon: style.icon,
                      label: l10n.bedStatus(view.bed.status),
                      background: style.color.withValues(alpha: 0.16),
                      foreground: style.color,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                body,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// FR-21: a ward's bed waitlist, most urgent first.
class _Waitlist extends StatelessWidget {
  const _Waitlist({required this.ward, required this.canManage, required this.onAdd, required this.onRemove});

  final WardView ward;
  final bool canManage;
  final VoidCallback onAdd;
  final void Function(String entryId) onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(l10n.waitlistTitle(ward.waitlist.length), style: theme.textTheme.titleSmall)),
              if (canManage)
                TextButton.icon(
                  key: Key('ward.addWaitlist.${ward.ward.id}'),
                  icon: const Icon(Icons.playlist_add),
                  label: Text(l10n.addToWaitlist),
                  onPressed: onAdd,
                ),
            ],
          ),
          if (ward.waitlist.isEmpty)
            Text(l10n.waitlistEmpty, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          for (final (i, e) in ward.waitlist.indexed)
            ListTile(
              key: Key('waitlist.${e.ticketId}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 14, child: Text('${i + 1}', style: theme.textTheme.labelSmall)),
              title: Row(
                children: [
                  Flexible(child: Text(e.name, overflow: TextOverflow.ellipsis)),
                  const SizedBox(width: 8),
                  TriageChip(level: e.priority),
                ],
              ),
              subtitle: Text(e.offeredBedLabel != null
                  ? l10n.offeredBed(e.offeredBedLabel!)
                  : l10n.addedAtTime(l10n.timeOf(e.addedAt))),
              trailing: canManage
                  ? IconButton(
                      key: Key('waitlist.remove.${e.ticketId}'),
                      tooltip: l10n.remove,
                      icon: const Icon(Icons.close),
                      onPressed: () => onRemove(e.entryId),
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}

/// Patients in the line, most urgent first, with a selected-patient action bar.
/// Shows only token, name, triage, wait and bed — never medical details.
class _TriagePanel extends ConsumerWidget {
  const _TriagePanel({
    required this.entries,
    required this.wards,
    required this.selectedTicketId,
    required this.canManage,
    required this.onSelect,
    required this.onAssign,
    required this.onRetriage,
  });

  final List<BoardEntry> entries;
  final List<WardView> wards;
  final String? selectedTicketId;
  final bool canManage;
  final ValueChanged<String> onSelect;
  final ValueChanged<BoardEntry> onAssign;
  final ValueChanged<BoardEntry> onRetriage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.read(clockProvider)();
    final selected = entries.where((e) => e.ticket.id == selectedTicketId).firstOrNull;

    String? bedNote(BoardEntry e) {
      for (final w in wards) {
        for (final b in w.beds) {
          if (b.reservedForTicketId == e.ticket.id) return l10n.offeredBed(b.bed.label);
          if (b.ticketId == e.ticket.id) return b.bed.label;
        }
      }
      return null;
    }

    Color tint(int level) => switch (level) {
          1 => theme.colorScheme.errorContainer.withValues(alpha: 0.55),
          2 => context.tones.amberSoft,
          _ => context.tones.infoSoft.withValues(alpha: 0.6),
        };

    return Card(
      key: const Key('beds.triagePanel'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.circle, size: 10, color: theme.colorScheme.error),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.triageQueueTitle, style: theme.textTheme.titleMedium)),
                Pill(
                  label: l10n.waitingCount(entries.where((e) => e.ticket.status == TicketStatus.waiting).length),
                  background: theme.colorScheme.errorContainer,
                  foreground: theme.colorScheme.onErrorContainer,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (entries.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(l10n.noPatientsWaiting)),
            for (final (i, e) in entries.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Material(
                  color: tint(e.ticket.priority),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: e.ticket.id == selectedTicketId ? theme.colorScheme.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: InkWell(
                    key: Key('triage.patient.${e.ticket.id}'),
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelect(e.ticket.id),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              TriageChip(level: e.ticket.priority, urgentFlag: e.ticket.urgentFlag),
                              Text(e.displayName, style: theme.textTheme.titleMedium),
                              Text(e.ticket.tokenLabel, style: theme.textTheme.bodySmall),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [
                              l10n.position(i + 1),
                              e.serviceName,
                              if (e.counterName != null)
                                l10n.atCounter(e.counterName!)
                              else if (e.ticket.queueEnteredAt != null)
                                l10n.waitedMinutes(now.difference(e.ticket.queueEnteredAt!).inMinutes),
                              ?bedNote(e),
                            ].join(' · '),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const Divider(height: 20),
            if (selected == null)
              Text(l10n.selectPatientHint, style: theme.textTheme.bodySmall)
            else ...[
              Text(l10n.selectedPatient.toUpperCase(), style: theme.textTheme.labelSmall),
              Text('${selected.displayName} (${l10n.triageChip(selected.ticket.priority)})',
                  style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (canManage)
                    FilledButton.icon(
                      key: const Key('triage.assignBed'),
                      icon: const Icon(Icons.bed_outlined, size: 18),
                      label: Text(l10n.assignBed),
                      onPressed: () => onAssign(selected),
                    ),
                  OutlinedButton.icon(
                    key: const Key('triage.retriage'),
                    icon: const Icon(Icons.monitor_heart_outlined, size: 18),
                    label: Text(l10n.reTriage),
                    onPressed: () => onRetriage(selected),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

