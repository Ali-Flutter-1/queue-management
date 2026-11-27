import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/routes.dart';
import '../../../app/language_button.dart';
import '../../../app/sign_out_button.dart';
import '../../../core/domain/entities.dart';
import '../../../core/domain/ticket_status.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/clock.dart';
import '../../booking/presentation/booking_providers.dart';
import 'discovery_providers.dart';

/// Customer home (FR-6): search, category filter, active ticket banner.
class DiscoveryScreen extends ConsumerWidget {
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(searchFilterProvider);
    final results = ref.watch(searchResultsProvider);
    final myTickets = ref.watch(myActiveTicketsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.findPlaceTitle),
        actions: [
          IconButton(
            key: const Key('home.registerBusiness'),
            tooltip: l10n.registerBusinessTitle,
            icon: const Icon(Icons.add_business_outlined),
            onPressed: () => context.go(Routes.registerBusiness),
          ),
          const LanguageButton(),
          const SignOutButton(),
        ],
      ),
      body: Column(
        children: [
          for (final t in myTickets)
            Card(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: ListTile(
                key: Key('home.myTicket.${t.id}'),
                leading: const Icon(Icons.confirmation_number_outlined),
                title: Text(l10n.yourTicketBanner(t.tokenLabel)),
                subtitle: Text(t.status == TicketStatus.booked && t.slotTime != null
                    ? l10n.appointmentOn(l10n.dayLabel(t.slotTime!, ref.read(clockProvider)()), l10n.timeOf(t.slotTime!))
                    : l10n.ticketStatus(t.status)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(Routes.ticket(t.id)),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const Key('home.search'),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.searchHint,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: ref.read(searchFilterProvider.notifier).setQuery,
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final type in <BusinessType?>[null, ...BusinessType.values])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(type == null ? l10n.allCategories : l10n.businessType(type)),
                      selected: filter.category == type,
                      onSelected: (_) =>
                          ref.read(searchFilterProvider.notifier).setCategory(type),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: results.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
              data: (items) => items.isEmpty
                  ? Center(child: Text(l10n.noResults))
                  : ListView(
                      children: [
                        for (final r in items)
                          ListTile(
                            key: Key('home.branch.${r.branch.id}'),
                            leading: CircleAvatar(child: Text(r.business.name.characters.first)),
                            title: Text(r.business.name),
                            subtitle: Text('${l10n.businessType(r.business.type)} · ${r.branch.name}'),
                            trailing: Text(l10n.waitingCount(r.waitingCount)),
                            onTap: () => context.go(Routes.branch(r.branch.id)),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
