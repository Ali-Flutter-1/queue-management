import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/schedule.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/clock.dart';
import '../domain/discovery_repository.dart';
import 'discovery_providers.dart';
import 'discovery_screen.dart' show businessIcon, formatKm;
import 'save_button.dart';

/// FR-33: saved places (Stitch "Customer · Saved Places"): live wait, open
/// status, one tap to the branch.
class SavedPlacesScreen extends ConsumerStatefulWidget {
  const SavedPlacesScreen({super.key});

  @override
  ConsumerState<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends ConsumerState<SavedPlacesScreen> {
  String _query = '';
  BusinessType? _type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final places = ref.watch(savedPlacesProvider);
    final all = places.value ?? const <BranchSummary>[];
    final counts = <BusinessType, int>{};
    for (final p in all) {
      counts[p.business.type] = (counts[p.business.type] ?? 0) + 1;
    }
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final p in all)
        if ((_type == null || p.business.type == _type) &&
            (q.isEmpty || p.business.name.toLowerCase().contains(q) || p.branch.name.toLowerCase().contains(q)))
          p,
    ];

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.profile)),
        title: Text(l10n.savedPlacesTitle),
        actions: const [LanguageToggle(), SizedBox(width: 12)],
      ),
      body: ReadableWidth(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(savedPlacesProvider.future),
          child: ListView(
            key: const Key('saved.list'),
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                key: const Key('saved.search'),
                decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: l10n.searchSavedHint),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    key: const Key('saved.filter.all'),
                    label: Text('${l10n.filterAll} (${all.length})'),
                    selected: _type == null,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: _type == null ? Theme.of(context).colorScheme.onPrimary : theme.colorScheme.onSurface,
                    ),
                    onSelected: (_) => setState(() => _type = null),
                  ),
                  for (final e in counts.entries)
                    ChoiceChip(
                      key: Key('saved.filter.${e.key.name}'),
                      avatar: Icon(
                        businessIcon(e.key),
                        size: 16,
                        color: _type == e.key ? Theme.of(context).colorScheme.onPrimary : theme.colorScheme.primary,
                      ),
                      label: Text('${l10n.businessType(e.key)} (${e.value})'),
                      selected: _type == e.key,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: _type == e.key ? Theme.of(context).colorScheme.onPrimary : theme.colorScheme.onSurface,
                      ),
                      onSelected: (_) => setState(() => _type = e.key),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (places.isLoading && all.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: LoadingSkeleton(),
                )
              else if (places.hasError)
                Text(failureMessage(l10n, places.error!))
              else if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text(l10n.noSavedPlaces, key: const Key('saved.empty'))),
                )
              else
                for (final p in shown) _SavedCard(place: p),
              const SizedBox(height: 16),
              Text(l10n.savedPlacesHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedCard extends ConsumerWidget {
  const _SavedCard({required this.place});

  final BranchSummary place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = ref.watch(clockProvider)();
    final p = place;
    final state = p.openState;
    final open = state?.status == OpenStatus.open;
    final wait = p.shortestWait;
    final busy = wait != null && wait.maxMinutes >= 30;

    String statusLine() {
      final at = state?.changesAt;
      return switch (state?.status) {
        OpenStatus.open =>
          at == null
              ? l10n.openAllDay
              : state!.breakNext
              ? l10n.openBreakAt(l10n.timeOf(at))
              : l10n.openClosesAt(l10n.timeOf(at)),
        OpenStatus.onBreak => at == null ? l10n.onBreak : l10n.onBreakBackAt(l10n.timeOf(at)),
        _ => at == null ? l10n.closedShort : l10n.closedOpensAt('${l10n.dayLabel(at, now)} ${l10n.timeOf(at)}'),
      };
    }

    return Card(
      key: Key('saved.place.${p.branch.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${p.business.name} · ${p.branch.name}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                ),
                SaveButton(branchId: p.branch.id, placeName: p.business.name),
              ],
            ),
            Row(
              children: [
                Icon(businessIcon(p.business.type), size: 16, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    [
                      l10n.businessType(p.business.type),
                      if (p.distanceKm != null) l10n.distanceKm(formatKm(p.distanceKm!)),
                    ].join(' · '),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: state?.status == OpenStatus.onBreak
                  ? Pill(
                      icon: Icons.pause_circle_outline,
                      label: l10n.onBreak,
                      background: context.tones.infoSoft,
                      foreground: context.tones.tealDark,
                    )
                  : Pill(
                      dot: true,
                      label: [
                        l10n.waitingCount(p.waitingCount),
                        if (open && wait != null) l10n.estimate(wait),
                      ].join(' · '),
                      background: busy ? context.tones.amberSoft : context.tones.tealSoft,
                      foreground: busy ? context.tones.amberInk : context.tones.tealDark,
                    ),
            ),
            const Divider(height: 20),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              // Wrap: on narrow phones the button drops under the status.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Text(statusLine(), key: Key('saved.status.${p.branch.id}'), style: theme.textTheme.bodyMedium),
                  open
                      ? FilledButton.icon(
                          key: Key('saved.go.${p.branch.id}'),
                          icon: const Icon(Icons.arrow_forward, size: 18),
                          label: Text(l10n.joinQueue, semanticsLabel: l10n.joinQueueAt(p.business.name)),
                          onPressed: () => context.go(Routes.branch(p.branch.id)),
                        )
                      : OutlinedButton.icon(
                          key: Key('saved.go.${p.branch.id}'),
                          icon: const Icon(Icons.arrow_forward, size: 18),
                          label: Text(l10n.viewDetails),
                          onPressed: () => context.go(Routes.branch(p.branch.id)),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
