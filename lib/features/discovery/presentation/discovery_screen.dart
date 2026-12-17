import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../app/sign_out_button.dart';
import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/ticket_status.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/location/location_service.dart';
import '../../../core/utils/clock.dart';
import '../../auth/presentation/session_controller.dart';
import '../../booking/presentation/booking_providers.dart';
import '../domain/discovery_repository.dart';
import '../../profile/presentation/customer_nav.dart';
import 'discovery_providers.dart';
import 'save_button.dart';

IconData businessIcon(BusinessType t) => switch (t) {
  BusinessType.barber => Icons.content_cut,
  BusinessType.salon => Icons.brush_outlined,
  BusinessType.clinic => Icons.medical_services_outlined,
  BusinessType.hospital => Icons.local_hospital_outlined,
  BusinessType.bank => Icons.account_balance_outlined,
  BusinessType.lab => Icons.biotech_outlined,
  BusinessType.other => Icons.storefront_outlined,
};

/// Customer home (FR-6, FR-28): greeting, search, categories, live ticket
/// card, places with their current wait.
class DiscoveryScreen extends ConsumerWidget {
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filter = ref.watch(searchFilterProvider);
    final results = ref.watch(searchResultsProvider);
    final myTickets = ref.watch(myActiveTicketsProvider).value ?? const <Ticket>[];
    final name = ref.watch(sessionControllerProvider).value?.name;
    final byBusiness = {for (final r in results.value ?? const <BranchSummary>[]) r.business.id: r};

    return Scaffold(
      bottomNavigationBar: const CustomerNavBar(current: CustomerTab.explore),
      body: CustomerNavLayout(
        current: CustomerTab.explore,
        child: ReadableWidth(
          child: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        // Wordmark only where there's room (small phones, Urdu).
                        AppLogo(showName: MediaQuery.sizeOf(context).width >= 420),
                        const Spacer(),
                        const LanguageToggle(),
                        IconButton(
                          key: const Key('home.registerBusiness'),
                          tooltip: l10n.registerBusinessTitle,
                          icon: const Icon(Icons.add_business_outlined),
                          onPressed: () => context.go(Routes.registerBusiness),
                        ),
                        const SignOutButton(),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverList.list(
                    children: [
                      Text(
                        name == null ? l10n.hiThere : l10n.hiName(name.split(' ').first),
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('home.search'),
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: l10n.searchPlacesHint,
                        ),
                        onChanged: ref.read(searchFilterProvider.notifier).setQuery,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 44,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final type in <BusinessType?>[null, ...BusinessType.values])
                              Padding(
                                padding: const EdgeInsetsDirectional.only(end: 8),
                                child: ChoiceChip(
                                  avatar: Icon(
                                    type == null ? Icons.auto_awesome : businessIcon(type),
                                    size: 16,
                                    color: filter.category == type
                                        ? Theme.of(context).colorScheme.onPrimary
                                        : theme.colorScheme.onSurface,
                                  ),
                                  label: Text(type == null ? l10n.allCategories : l10n.businessType(type)),
                                  selected: filter.category == type,
                                  showCheckmark: false,
                                  onSelected: (_) => ref.read(searchFilterProvider.notifier).setCategory(type),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                _SortChip(
                                  key: const Key('home.sortByWait'),
                                  icon: Icons.bolt,
                                  label: l10n.sortShortestWait,
                                  selected: filter.sortByWait,
                                  onSelected: () => ref.read(searchFilterProvider.notifier).toggleSortByWait(),
                                ),
                                _SortChip(
                                  key: const Key('home.sortByDistance'),
                                  icon: Icons.near_me_outlined,
                                  label: l10n.sortNearest,
                                  selected: filter.sortByDistance,
                                  onSelected: () => _toggleNearest(context, ref, filter),
                                ),
                              ],
                            ),
                          ),
                          if (results.value != null)
                            Text(
                              l10n.placesCount(results.value!.length),
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                      for (final t in myTickets)
                        _ActiveTicketCard(ticket: t, businessName: byBusiness[t.businessId]?.business.name),
                      const SizedBox(height: 20),
                      Text(l10n.exploreTitle, style: theme.textTheme.titleLarge),
                      const SizedBox(height: 6),
                    ],
                  ),
                ),
                results.when(
                  loading: () => const SliverToBoxAdapter(
                    child: Padding(padding: EdgeInsets.all(32), child: LoadingSkeleton()),
                  ),
                  error: (e, _) => SliverToBoxAdapter(child: ErrorRetryView(error: e, onRetry: () => ref.invalidate(searchResultsProvider))),
                  data: (items) => items.isEmpty
                      ? SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Center(child: Text(l10n.noResults)),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          sliver: SliverList.list(children: [for (final r in items) _PlaceCard(summary: r)]),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The customer's live ticket on the home screen (design: "Active in queue").
class _ActiveTicketCard extends ConsumerWidget {
  const _ActiveTicketCard({required this.ticket, this.businessName});

  final Ticket ticket;
  final String? businessName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = ticket;
    final pos = ref.watch(ticketPositionProvider(t.id)).value;
    final step = switch (t.status) {
      TicketStatus.booked => 1,
      TicketStatus.waiting => 2,
      TicketStatus.called => 3,
      _ => 4,
    };
    final staff = pos?.counterName ?? pos?.preferredCounterName;
    final booked = t.status == TicketStatus.booked && t.slotTime != null;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: theme.colorScheme.primary, width: 1.4),
        ),
        child: InkWell(
          key: Key('home.myTicket.${t.id}'),
          borderRadius: BorderRadius.circular(16),
          onTap: () => context.go(Routes.ticket(t.id)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Pill(
                      label: booked ? l10n.ticketStatus(t.status) : l10n.activeInQueue,
                      dot: true,
                      background: context.tones.tealSoft,
                      foreground: theme.colorScheme.primary,
                    ),
                    if (pos != null && t.status == TicketStatus.waiting)
                      Pill(icon: Icons.schedule, label: l10n.estShort(l10n.estimate(pos.estimate))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.yourTokenLabel.toUpperCase(),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            letterSpacing: 1,
                          ),
                        ),
                        Text(
                          t.tokenLabel,
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: context.tones.tealDark,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          if (businessName != null)
                            Text(businessName!, style: theme.textTheme.titleMedium, textAlign: TextAlign.end),
                          if (staff != null)
                            Text(
                              staff,
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        booked ? Icons.event_available_outlined : Icons.groups_outlined,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          booked
                              ? l10n.appointmentOn(
                                  l10n.dayLabel(t.slotTime!, ref.read(clockProvider)()),
                                  l10n.timeOf(t.slotTime!),
                                )
                              : t.status == TicketStatus.waiting && pos != null
                              ? l10n.peopleAhead(pos.peopleAhead)
                              : l10n.ticketStatus(t.status),
                          style: TextStyle(fontWeight: FontWeight.w600, color: theme.colorScheme.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TicketSteps(current: step),
                const Divider(height: 24),
                Row(
                  children: [
                    Text(
                      l10n.viewLiveTicket,
                      style: TextStyle(fontWeight: FontWeight.w700, color: theme.colorScheme.primary),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_forward, size: 18, color: theme.colorScheme.primary),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Joined → Waiting → Turn → In service.
class TicketSteps extends StatelessWidget {
  const TicketSteps({super.key, required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final labels = [l10n.stepJoined, l10n.stepWaiting, l10n.stepTurn, l10n.stepInService];
    return Row(
      children: [
        for (var i = 0; i < 4; i++)
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(end: i == 3 ? 0 : 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: i < current
                          ? (i == current - 1
                                ? theme.colorScheme.primary
                                : theme.colorScheme.primary.withValues(alpha: 0.55))
                          : theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${i + 1}. ${labels[i]}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: i < current ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// FR-28: ask for location only when the customer wants "nearest first".
Future<void> _toggleNearest(BuildContext context, WidgetRef ref, SearchFilter filter) async {
  final notifier = ref.read(searchFilterProvider.notifier);
  if (filter.sortByDistance) return notifier.sortByDistance(null);
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final here = await ref.read(locationServiceProvider).current();
  if (here == null) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.locationUnavailable)));
    return;
  }
  notifier.sortByDistance(here);
}

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({required this.summary});

  final BranchSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = summary;
    final wait = r.shortestWait;
    final status = wait == null
        ? Pill(label: l10n.closedShort)
        : wait.isNow
        ? Pill(label: l10n.availableNow, background: context.tones.successSoft, foreground: context.tones.success)
        : Pill(label: l10n.statusOpen, background: context.tones.successSoft, foreground: context.tones.success);
    final fast = wait != null && wait.isNow;

    return Card(
      child: InkWell(
        key: Key('home.branch.${r.branch.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.go(Routes.branch(r.branch.id)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(color: context.tones.tealSoft, borderRadius: BorderRadius.circular(12)),
                    child: Icon(businessIcon(r.business.type), color: theme.colorScheme.primary, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(r.business.name, style: theme.textTheme.titleMedium)),
                            SaveButton(branchId: r.branch.id, placeName: r.business.name),
                          ],
                        ),
                        Text(
                          '${r.branch.name} · ${l10n.businessType(r.business.type)}',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 6),
                        status,
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 20),
              Builder(
                builder: (context) {
                  final waitLine = <Widget>[
                    Icon(
                      fast ? Icons.bolt : Icons.timer_outlined,
                      size: 18,
                      color: fast ? context.tones.success : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: wait == null ? l10n.closedShort : l10n.estimate(wait),
                              style: theme.textTheme.titleSmall?.copyWith(color: fast ? context.tones.success : null),
                            ),
                            TextSpan(
                              text: '  (${l10n.waitingCount(r.waitingCount)})',
                              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                            ),
                          ],
                        ),
                        key: Key('home.wait.${r.branch.id}'),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ];
                  final actions = <Widget>[
                    if (r.distanceKm != null) ...[
                      const SizedBox(width: 8),
                      Pill(
                        key: Key('home.distance.${r.branch.id}'),
                        icon: Icons.near_me_outlined,
                        label: l10n.distanceKm(formatKm(r.distanceKm!)),
                      ),
                    ],
                    const SizedBox(width: 8),
                    FilledButton(
                      key: Key('home.join.${r.branch.id}'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 40),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: () => context.go(Routes.branch(r.branch.id)),
                      child: Text(l10n.joinQueue, semanticsLabel: l10n.joinQueueAt(r.business.name)),
                    ),
                  ];
                  // Large system text: the button gets its own line instead
                  // of squeezing the wait time off the card.
                  if (MediaQuery.textScalerOf(context).scale(10) > 14) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(children: waitLine),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.end,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [for (final w in actions) if (w is! SizedBox) w],
                        ),
                      ],
                    );
                  }
                  return Row(children: [...waitLine, ...actions]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "0.8" below 10 km, whole kilometres above.
String formatKm(double km) => km < 10 ? km.toStringAsFixed(1) : km.round().toString();

/// Sort toggle: tinted when off, filled when on, so the state reads without
/// relying on the small check mark.
class _SortChip extends StatelessWidget {
  const _SortChip({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fg = selected ? scheme.onPrimary : scheme.primary;
    return FilterChip(
      avatar: selected ? null : Icon(icon, size: 16, color: fg),
      label: Text(label),
      selected: selected,
      showCheckmark: selected,
      backgroundColor: context.tones.tealSoft,
      selectedColor: scheme.primary,
      checkmarkColor: fg,
      side: BorderSide.none,
      labelStyle: TextStyle(color: fg, fontWeight: FontWeight.w700),
      onSelected: (_) => onSelected(),
    );
  }
}
