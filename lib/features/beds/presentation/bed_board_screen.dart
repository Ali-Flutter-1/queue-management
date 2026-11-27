import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../core/domain/bed_status.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/realtime/live_query.dart';
import '../../../core/utils/run_action.dart';
import '../../staff_console/domain/staff_queue_repository.dart';
import '../../staff_console/presentation/staff_console_providers.dart';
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

/// FR-19 / FR-20: live bed board with admit, transfer, discharge, cleaning.
class BedBoardScreen extends ConsumerWidget {
  const BedBoardScreen({super.key, required this.businessId});

  final String businessId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final branches = ref.watch(myBranchesProvider);
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.staff)),
        title: Text(l10n.bedBoardTitle),
      ),
      body: branches.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
        data: (list) {
          final sb = list.where((b) => b.business.id == businessId).firstOrNull;
          if (sb == null) return Center(child: Text(l10n.errorForbidden));
          return _Board(staffBranch: sb);
        },
      ),
    );
  }
}

class _Board extends ConsumerWidget {
  const _Board({required this.staffBranch});

  final StaffBranch staffBranch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final branchId = staffBranch.branch.id;
    final board = ref.watch(bedBoardProvider(branchId));

    return board.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
      data: (wards) {
        final all = [for (final w in wards) ...w.beds];
        int count(BedStatus s) => all.where((b) => b.bed.status == s).length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(staffBranch.branch.name, style: Theme.of(context).textTheme.titleLarge),
            Text(
              l10n.bedsSummary(count(BedStatus.available), count(BedStatus.occupied), count(BedStatus.cleaning)),
              key: const Key('beds.summary'),
            ),
            if (!staffBranch.mayManageBeds) ...[
              const SizedBox(height: 8),
              Text(l10n.viewOnly, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ],
            for (final w in wards) ...[
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text('${w.ward.name} · ${l10n.wardType(w.ward.type)}',
                        style: Theme.of(context).textTheme.titleMedium),
                  ),
                  Text(l10n.wardOccupancy(
                      w.countWhere((b) => b.bed.status == BedStatus.occupied), w.beds.length)),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final b in w.beds)
                    _BedCard(
                      view: b,
                      onTap: staffBranch.mayManageBeds ? () => _actions(context, ref, b, wards) : null,
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref, BedView b, List<WardView> wards) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(bedRepositoryProvider);
    String key() => const Uuid().v4();

    final options = <(String, Key, Future<void> Function())>[
      if (b.bed.status.canBeAssigned)
        (l10n.assignPatient, const Key('bed.assign'), () => _assign(context, ref, b)),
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
              subtitle: Text([l10n.bedStatus(b.bed.status), ?b.patientName].join(' · ')),
            ),
            for (final (label, k, action) in options)
              ListTile(key: k, title: Text(label), onTap: () => Navigator.pop(context, action)),
          ],
        ),
      ),
    );
    if (chosen != null) await chosen();
  }

  Future<void> _assign(BuildContext context, WidgetRef ref, BedView b) async {
    final l10n = AppLocalizations.of(context);
    final repo = ref.read(bedRepositoryProvider);
    final candidates = await repo.admissionCandidates(staffBranch.branch.id);
    if (!context.mounted) return;
    final picked = await showDialog<AdmissionCandidate>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('${l10n.assignPatient} · ${b.bed.label}'),
        children: [
          if (candidates.isEmpty)
            Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noCandidates)),
          for (final c in candidates)
            SimpleDialogOption(
              key: Key('bed.candidate.${c.ticketId}'),
              onPressed: () => Navigator.pop(context, c),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(child: Text(c.tokenLabel, style: const TextStyle(fontSize: 11))),
                title: Text(c.name),
                subtitle: Text('${c.serviceName} · ${l10n.triage(c.priority)}'),
              ),
            ),
        ],
      ),
    );
    if (picked == null || !context.mounted) return;
    await _guarded(context, ref, () => repo.assignBed(b.bed.id, picked.ticketId, idempotencyKey: const Uuid().v4()));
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
    return SizedBox(
      width: 160,
      child: Material(
        color: style.color.withValues(alpha: 0.10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: style.color.withValues(alpha: 0.6)),
        ),
        child: InkWell(
          key: Key('bed.${view.bed.id}'),
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(style.icon, size: 18, color: style.color),
                    const SizedBox(width: 6),
                    Text(view.bed.label, style: theme.textTheme.titleSmall),
                  ],
                ),
                const SizedBox(height: 4),
                Text(l10n.bedStatus(view.bed.status), style: theme.textTheme.bodySmall),
                if (view.patientName != null) ...[
                  const SizedBox(height: 4),
                  Text(view.patientName!, style: theme.textTheme.bodyMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (view.since != null)
                    Text(l10n.sinceTime(l10n.timeOf(view.since!)),
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

