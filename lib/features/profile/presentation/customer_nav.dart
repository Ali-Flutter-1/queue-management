import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../booking/presentation/booking_providers.dart';

enum CustomerTab { explore, ticket, profile }

/// Customer bottom bar (Stitch "Profile & History", ADR-036): Explore,
/// Live ticket (the active one, if any), Profile.
/// Width from which customer screens show a side rail instead of the bottom
/// bar (Material window-size class "expanded" starts at 840).
const customerRailBreakpoint = 840.0;

bool useCustomerRail(BuildContext context) => MediaQuery.sizeOf(context).width >= customerRailBreakpoint;

void _go(BuildContext context, WidgetRef ref, int index) {
  final l10n = AppLocalizations.of(context);
  final active = ref.read(myActiveTicketsProvider).value ?? const [];
  switch (CustomerTab.values[index]) {
    case CustomerTab.explore:
      context.go(Routes.customer);
    case CustomerTab.ticket:
      if (active.isEmpty) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.noActiveTicket)));
      } else {
        context.go(Routes.ticket(active.first.id));
      }
    case CustomerTab.profile:
      context.go(Routes.profile);
  }
}

Widget _ticketIcon(int count) =>
    Badge(isLabelVisible: count > 0, label: Text('$count'), child: const Icon(Icons.confirmation_number_outlined));

/// Customer bottom bar (Stitch "Profile & History", ADR-036): Explore,
/// Live ticket (the active one, if any), Profile. Hidden on wide screens,
/// where [CustomerNavLayout] shows the same destinations as a side rail.
class CustomerNavBar extends ConsumerWidget {
  const CustomerNavBar({super.key, required this.current});

  final CustomerTab current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (useCustomerRail(context)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(myActiveTicketsProvider).value ?? const [];
    return NavigationBar(
      selectedIndex: current.index,
      onDestinationSelected: (i) => _go(context, ref, i),
      destinations: [
        NavigationDestination(
          key: const Key('nav.explore'),
          icon: const Icon(Icons.explore_outlined),
          label: l10n.navExplore,
        ),
        NavigationDestination(
          key: const Key('nav.ticket'),
          icon: _ticketIcon(active.length),
          label: l10n.navLiveTicket,
        ),
        NavigationDestination(
          key: const Key('nav.profile'),
          icon: const Icon(Icons.person_outline),
          label: l10n.navProfile,
        ),
      ],
    );
  }
}

/// Puts a side rail next to [child] on wide screens (tablets, desktop web);
/// on phones it returns [child] and the bottom bar does the job.
class CustomerNavLayout extends ConsumerWidget {
  const CustomerNavLayout({super.key, required this.current, required this.child});

  final CustomerTab current;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!useCustomerRail(context)) return child;
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(myActiveTicketsProvider).value ?? const [];
    return Row(
      children: [
        NavigationRail(
          selectedIndex: current.index,
          labelType: NavigationRailLabelType.all,
          onDestinationSelected: (i) => _go(context, ref, i),
          destinations: [
            NavigationRailDestination(
              icon: const KeyedSubtree(key: Key('nav.explore'), child: Icon(Icons.explore_outlined)),
              label: Text(l10n.navExplore),
            ),
            NavigationRailDestination(
              icon: KeyedSubtree(key: const Key('nav.ticket'), child: _ticketIcon(active.length)),
              label: Text(l10n.navLiveTicket),
            ),
            NavigationRailDestination(
              icon: const KeyedSubtree(key: Key('nav.profile'), child: Icon(Icons.person_outline)),
              label: Text(l10n.navProfile),
            ),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: child),
      ],
    );
  }
}
