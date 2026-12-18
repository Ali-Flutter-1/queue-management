import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/language_button.dart';
import '../../../app/sign_out_button.dart';
import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/notifications.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/run_action.dart';
import '../../auth/presentation/session_controller.dart';
import '../../discovery/presentation/discovery_screen.dart' show businessIcon;
import '../../reports/presentation/report_charts.dart' show ChartColors, StatTile;
import '../data/platform_admin_providers.dart';
import '../domain/platform_admin_repository.dart';

final _listingsProvider = FutureProvider.autoDispose<List<BusinessListing>>(
  (ref) => ref.watch(platformAdminRepositoryProvider).businesses(),
);

/// Platform-wide counts. Cross-tenant data has no branch event stream, so
/// this refreshes on demand (refresh button, approvals) instead of polling.
final _overviewProvider = FutureProvider.autoDispose<PlatformOverview>(
  (ref) => ref.watch(platformAdminRepositoryProvider).overview(),
);

enum _Section { overview, businesses }

/// FR-2: approve or suspend businesses, and see the platform at a glance
/// (Stitch "Platform Super Admin · Overview", ADR-036). Counts only: no
/// customer data crosses tenants here.
class PlatformAdminScreen extends ConsumerStatefulWidget {
  const PlatformAdminScreen({super.key});

  @override
  ConsumerState<PlatformAdminScreen> createState() => _PlatformAdminScreenState();
}

class _PlatformAdminScreenState extends ConsumerState<PlatformAdminScreen> {
  _Section _section = _Section.overview;

  Future<void> _setStatus(BusinessListing l, BusinessStatus status) async {
    if (status == BusinessStatus.suspended) {
      // ADR-049: suspending cancels waiting and booked customers, so confirm.
      final l10n = AppLocalizations.of(context);
      final pending = l.business.status == BusinessStatus.pending;
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(pending ? Icons.block : Icons.pause_circle_outline),
          title: Text(pending ? l10n.declineTitle(l.business.name) : l10n.suspendTitle(l.business.name)),
          content: Text(pending ? l10n.declineBody : l10n.suspendBody),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
            FilledButton(
              key: const Key('admin.confirmStatus'),
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(pending ? l10n.decline : l10n.suspend),
            ),
          ],
        ),
      );
      if (sure != true || !mounted) return;
    }
    final ok = await runAction(
      context,
      () => ref
          .read(platformAdminRepositoryProvider)
          .setBusinessStatus(l.business.id, status, idempotencyKey: const Uuid().v4()),
    );
    if (ok) {
      ref.invalidate(_listingsProvider);
      ref.invalidate(_overviewProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final pendingCount = ref.watch(_overviewProvider).value?.pendingApprovals ?? 0;
    final body = switch (_section) {
      _Section.overview => _OverviewView(onSetStatus: _setStatus),
      _Section.businesses => _BusinessesView(onSetStatus: _setStatus),
    };

    if (!wide) {
      return Scaffold(
        appBar: AppBar(
          title: Row(children: [
            const AppLogo(showName: false),
            const SizedBox(width: 10),
            Flexible(child: Text(l10n.adminTitle, overflow: TextOverflow.ellipsis)),
          ]),
          actions: const [LanguageToggle(), SizedBox(width: 4), SignOutButton()],
        ),
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _section.index,
          onDestinationSelected: (i) => setState(() => _section = _Section.values[i]),
          destinations: [
            NavigationDestination(
                key: const Key('admin.nav.overview'), icon: const Icon(Icons.dashboard_outlined), label: l10n.overviewTitle),
            NavigationDestination(
              key: const Key('admin.nav.businesses'),
              icon: Badge(isLabelVisible: pendingCount > 0, label: Text('$pendingCount'), child: const Icon(Icons.store_outlined)),
              label: l10n.allBusinessesTitle,
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          _Sidebar(
            section: _section,
            pendingCount: pendingCount,
            onSelect: (s) => setState(() => _section = s),
          ),
          const VerticalDivider(width: 1),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.section, required this.pendingCount, required this.onSelect});

  final _Section section;
  final int pendingCount;
  final ValueChanged<_Section> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    Widget item(_Section s, IconData icon, String label, {int badge = 0}) {
      final active = s == section;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: ListTile(
          key: Key('admin.nav.${s.name}'),
          selected: active,
          selectedTileColor: context.tones.tealSoft,
          selectedColor: theme.colorScheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          leading: Icon(icon),
          title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: badge > 0
              ? Pill(label: '$badge', background: context.tones.amberSoft, foreground: context.tones.amberInk)
              : null,
          onTap: () => onSelect(s),
        ),
      );
    }

    return Container(
      width: 248,
      color: theme.colorScheme.surface,
      padding: const EdgeInsets.fromLTRB(12, 20, 12, 12),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [
              const AppLogo(showName: false),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.appTitle, style: theme.textTheme.titleMedium),
                    Text(l10n.adminTitle,
                        style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 24),
            item(_Section.overview, Icons.dashboard_outlined, l10n.overviewTitle),
            item(_Section.businesses, Icons.store_outlined, l10n.allBusinessesTitle, badge: pendingCount),
            const Spacer(),
            const Align(alignment: AlignmentDirectional.centerStart, child: LanguageToggle()),
            const SizedBox(height: 8),
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              leading: const Icon(Icons.logout),
              title: Text(l10n.signOut),
              onTap: () => ref.read(sessionControllerProvider.notifier).signOut(),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverviewView extends ConsumerWidget {
  const _OverviewView({required this.onSetStatus});

  final Future<void> Function(BusinessListing, BusinessStatus) onSetStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final overview = ref.watch(_overviewProvider);
    final listingsAsync = ref.watch(_listingsProvider);
    final pending = (listingsAsync.value ?? const <BusinessListing>[])
        .where((l) => l.business.status == BusinessStatus.pending)
        .toList();

    return overview.when(
      loading: () => const LoadingSkeleton(),
      error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(_overviewProvider)),
      data: (o) {
        final messages = o.messagesToday.values.fold(0, (a, b) => a + b);
        final tiles = [
          (l10n.activeBusinesses, '${o.approvedBusinesses}', Icons.storefront_outlined),
          (l10n.waitingNowLabel, '${o.waitingNow}', Icons.people_outline),
          (l10n.servedTodayLabel, '${o.servedToday}', Icons.task_alt),
          (l10n.messagesTodayTitle, '$messages', Icons.chat_outlined),
          (l10n.pendingTitle, '${o.pendingApprovals}', Icons.pending_actions_outlined),
        ];
        // All five in one row on desktop, 3 on tablets, 2 on phones.
        final kpis = LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 1000 ? 5 : (c.maxWidth >= 600 ? 3 : 2);
          final w = (c.maxWidth - 12 * (cols - 1)) / cols;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (label, value, icon) in tiles)
                SizedBox(width: w, child: StatTile(label: label, value: value, icon: icon)),
            ],
          );
        });

        final pendingCard = _Panel(
          title: l10n.pendingTitle,
          subtitle: l10n.pendingHelp,
          children: [
            // Don't claim "no pending" while the list is loading or failed.
            if (!listingsAsync.hasValue && listingsAsync.hasError)
              ErrorRetryView(error: listingsAsync.error!, onRetry: () => ref.invalidate(_listingsProvider))
            else if (!listingsAsync.hasValue)
              const LoadingSkeleton(cards: 2)
            else if (pending.isEmpty)
              Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l10n.noPending)),
            for (final l in pending) _PendingRow(listing: l, onSetStatus: onSetStatus),
          ],
        );

        final messagesCard = _Panel(
          title: l10n.customerMessagesTitle,
          subtitle: l10n.messagesTodayTitle,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in MessageChannel.values)
                  Pill(
                    key: Key('admin.messages.${c.name}'),
                    label: '${l10n.messageChannel(c)} · ${o.messagesToday[c] ?? 0}',
                    background: context.tones.tealSoft,
                    foreground: context.tones.tealDark,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(l10n.messagesNotSentYet, style: theme.textTheme.bodySmall),
          ],
        );

        final typesCard = _Panel(
          title: l10n.businessTypesTitle,
          subtitle: l10n.activeBusinesses,
          children: [
            for (final e in (o.businessesByType.entries.toList()..sort((a, b) => b.value.compareTo(a.value))))
              _ShareRow(
                icon: businessIcon(e.key),
                label: l10n.businessType(e.key),
                count: e.value,
                total: o.approvedBusinesses,
              ),
          ],
        );

        final venuesCard = _Panel(
          title: l10n.liveVenuesTitle,
          subtitle: l10n.liveVenuesHelp,
          children: [_VenuesTable(venues: o.venues)],
        );

        return LayoutBuilder(builder: (context, c) {
          final twoCol = c.maxWidth >= 900;
          return ListView(
            key: const Key('admin.overview'),
            padding: const EdgeInsets.all(20),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.overviewTitle, style: theme.textTheme.headlineSmall),
                        Text(l10n.overviewHelp,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  IconButton.outlined(
                    key: const Key('admin.refresh'),
                    tooltip: l10n.refresh,
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      ref.invalidate(_overviewProvider);
                      ref.invalidate(_listingsProvider);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 16),
              kpis,
              const SizedBox(height: 16),
              if (twoCol)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: pendingCard),
                    const SizedBox(width: 16),
                    Expanded(flex: 2, child: Column(children: [messagesCard, const SizedBox(height: 16), typesCard])),
                  ],
                )
              else ...[
                pendingCard,
                const SizedBox(height: 16),
                messagesCard,
                const SizedBox(height: 16),
                typesCard,
              ],
              const SizedBox(height: 16),
              venuesCard,
            ],
          );
        });
      },
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.subtitle, required this.children});

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _PendingRow extends StatelessWidget {
  const _PendingRow({required this.listing, required this.onSetStatus});

  final BusinessListing listing;
  final Future<void> Function(BusinessListing, BusinessStatus) onSetStatus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final l = listing;
    return Container(
      key: Key('admin.pending.${l.business.id}'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.tones.infoSoft.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.tones.line),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 10,
        spacing: 12,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text([l.business.name, if (l.branchName != null) l.branchName!].join(' · '),
                    style: theme.textTheme.titleSmall),
                const SizedBox(height: 2),
                Text(
                  [l10n.businessType(l.business.type), if (l.address != null) l.address!].join(' · '),
                  style: theme.textTheme.bodySmall,
                ),
                Text(l10n.ownerLabel(l.ownerPhone), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton(
                key: Key('admin.suspend.${l.business.id}'),
                onPressed: () => onSetStatus(l, BusinessStatus.suspended),
                child: Text(l10n.decline),
              ),
              FilledButton(
                key: Key('admin.approve.${l.business.id}'),
                onPressed: () => onSetStatus(l, BusinessStatus.approved),
                child: Text(l10n.approve),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Share of approved businesses by type. Numbers are printed, so the bars
/// need no tooltip or separate table.
class _ShareRow extends StatelessWidget {
  const _ShareRow({required this.icon, required this.label, required this.count, required this.total});

  final IconData icon;
  final String label;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final share = total == 0 ? 0.0 : count / total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
            Text('$count · ${(share * 100).round()}%', style: theme.textTheme.titleSmall),
          ]),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: share,
              minHeight: 6,
              color: ChartColors.series1(context),
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
        ],
      ),
    );
  }
}

class _VenuesTable extends StatelessWidget {
  const _VenuesTable({required this.venues});

  final List<VenueLive> venues;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    if (venues.isEmpty) return Text(l10n.noVenuesYet);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        key: const Key('admin.venues'),
        headingTextStyle: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700, letterSpacing: 0.5),
        columns: [
          DataColumn(label: Text(l10n.venueColumn.toUpperCase())),
          DataColumn(label: Text(l10n.businessTypeLabel.toUpperCase())),
          DataColumn(label: Text(l10n.countersOpenColumn.toUpperCase()), numeric: true),
          DataColumn(label: Text(l10n.waitingNowLabel.toUpperCase()), numeric: true),
          DataColumn(label: Text(l10n.avgWaitTodayColumn.toUpperCase()), numeric: true),
          DataColumn(label: Text(l10n.statusColumn.toUpperCase())),
        ],
        rows: [
          for (final v in venues)
            DataRow(
              cells: [
                DataCell(Text('${v.business.name} · ${v.branch.name}',
                    key: Key('admin.venue.${v.branch.id}'), style: theme.textTheme.titleSmall)),
                DataCell(Text(l10n.businessType(v.business.type))),
                DataCell(Text('${v.openCounters}/${v.totalCounters}')),
                DataCell(Text('${v.waiting}', style: theme.textTheme.titleSmall)),
                DataCell(Text(v.avgWaitMinutesToday == null ? '–' : l10n.minutesValue(v.avgWaitMinutesToday!))),
                DataCell(!v.isOpenNow
                    ? Pill(label: l10n.closedShort)
                    : v.isBusy
                        ? Pill(dot: true, label: l10n.busyLabel, background: context.tones.amberSoft, foreground: context.tones.amberInk)
                        : Pill(dot: true, label: l10n.liveLabel, background: context.tones.successSoft, foreground: context.tones.success)),
              ],
            ),
        ],
      ),
    );
  }
}

/// Every business, any status (approve, suspend, re-approve).
class _BusinessesView extends ConsumerWidget {
  const _BusinessesView({required this.onSetStatus});

  final Future<void> Function(BusinessListing, BusinessStatus) onSetStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final listings = ref.watch(_listingsProvider);
    return listings.when(
      loading: () => const LoadingSkeleton(),
      error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(_listingsProvider)),
      data: (all) {
        final pending = all.where((l) => l.business.status == BusinessStatus.pending).toList();
        final others = all.where((l) => l.business.status != BusinessStatus.pending).toList();
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(l10n.pendingTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            if (pending.isEmpty)
              Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l10n.noPending)),
            for (final l in pending) _PendingRow(listing: l, onSetStatus: onSetStatus),
            const SizedBox(height: 20),
            Text(l10n.allBusinessesTitle, style: theme.textTheme.titleMedium),
            for (final l in others)
              Card(
                child: ListTile(
                  key: Key('admin.business.${l.business.id}'),
                  leading: Icon(businessIcon(l.business.type), color: theme.colorScheme.primary),
                  title: Text(l.business.name),
                  subtitle: Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(l10n.businessType(l.business.type)),
                    Pill(
                      label: l10n.businessStatus(l.business.status),
                      background: l.business.status == BusinessStatus.approved ? context.tones.successSoft : context.tones.amberSoft,
                      foreground: l.business.status == BusinessStatus.approved ? context.tones.success : context.tones.amberInk,
                    ),
                  ]),
                  trailing: l.business.status == BusinessStatus.approved
                      ? TextButton(
                          onPressed: () => onSetStatus(l, BusinessStatus.suspended),
                          child: Text(l10n.suspend),
                        )
                      : TextButton(
                          onPressed: () => onSetStatus(l, BusinessStatus.approved),
                          child: Text(l10n.reapprove),
                        ),
                ),
              ),
          ],
        );
      },
    );
  }
}
