import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../booking/presentation/booking_providers.dart';

enum CustomerTab { explore, ticket, profile }

/// Customer bottom bar (Stitch "Profile & History", ADR-036): Explore,
/// Live ticket (the active one, if any), Profile.
class CustomerNavBar extends ConsumerWidget {
  const CustomerNavBar({super.key, required this.current});

  final CustomerTab current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final active = ref.watch(myActiveTicketsProvider).value ?? const [];
    return NavigationBar(
      selectedIndex: current.index,
      onDestinationSelected: (i) {
        switch (CustomerTab.values[i]) {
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
      },
      destinations: [
        NavigationDestination(
            key: const Key('nav.explore'), icon: const Icon(Icons.explore_outlined), label: l10n.navExplore),
        NavigationDestination(
          key: const Key('nav.ticket'),
          icon: Badge(
            isLabelVisible: active.isNotEmpty,
            label: Text('${active.length}'),
            child: const Icon(Icons.confirmation_number_outlined),
          ),
          label: l10n.navLiveTicket,
        ),
        NavigationDestination(
            key: const Key('nav.profile'), icon: const Icon(Icons.person_outline), label: l10n.navProfile),
      ],
    );
  }
}
