import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/domain/ticket_status.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../auth/presentation/session_controller.dart';
import '../../booking/data/booking_providers.dart';
import '../../booking/domain/ticket_repository.dart';
import '../../booking/presentation/booking_providers.dart';
import '../../discovery/presentation/discovery_providers.dart';
import 'customer_nav.dart';

final myHistoryProvider = FutureProvider.autoDispose<List<VisitRecord>>((ref) {
  ref.watch(sessionControllerProvider);
  return ref.watch(ticketRepositoryProvider).myHistory();
});

enum _Filter { all, completed, cancelled }

/// Customer profile (Stitch "Profile & History"): who you are, what you get
/// notified about, and your past visits with "Book again".
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = ref.watch(sessionControllerProvider).value;
    final history = ref.watch(myHistoryProvider);
    final active = ref.watch(myActiveTicketsProvider).value ?? const [];
    final visits = history.value ?? const <VisitRecord>[];
    final completed = visits.where((v) => v.ticket.status == TicketStatus.completed).toList();
    final waits = [for (final v in completed) ?v.waitMinutes];
    final avgWait = waits.isEmpty ? null : (waits.reduce((a, b) => a + b) / waits.length).round();
    final shown = switch (_filter) {
      _Filter.all => visits,
      _Filter.completed => completed,
      // No-shows count as "didn't happen" too.
      _Filter.cancelled => visits.where((v) => v.ticket.status != TicketStatus.completed).toList(),
    };
    final name = session?.name;
    final phone = session?.phone ?? '';
    final initials = name == null || name.trim().isEmpty
        ? (phone.length >= 2 ? phone.substring(phone.length - 2) : '?')
        : name.trim().split(RegExp(r'\s+')).take(2).map((w) => w[0].toUpperCase()).join();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle), actions: const [LanguageToggle(), SizedBox(width: 12)]),
      bottomNavigationBar: const CustomerNavBar(current: CustomerTab.profile),
      body: CustomerNavLayout(
        current: CustomerTab.profile,
        child: ReadableWidth(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(myHistoryProvider.future),
          child: ListView(
            key: const Key('profile.list'),
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundColor: context.tones.tealSoft,
                            child: Text(
                              initials,
                              style: theme.textTheme.titleLarge?.copyWith(color: context.tones.tealDark),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(name ?? phone, style: theme.textTheme.titleLarge),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    if (name != null) Text(phone, style: theme.textTheme.bodyMedium),
                                    Pill(
                                      key: const Key('profile.verified'),
                                      icon: Icons.verified,
                                      label: l10n.phoneVerified,
                                      background: context.tones.successSoft,
                                      foreground: context.tones.success,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 28),
                      Row(
                        children: [
                          _Stat(
                            key: const Key('profile.visits'),
                            value: '${completed.length}',
                            label: l10n.visitsTotal,
                          ),
                          const SizedBox(width: 8),
                          _Stat(value: '${active.length}', label: l10n.activeNow),
                          const SizedBox(width: 8),
                          _Stat(value: avgWait == null ? '–' : l10n.minutesValue(avgWait), label: l10n.avgWaitLabel),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.notificationsTitle.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 1, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      for (final (icon, text) in [
                        (Icons.check_circle_outline, l10n.msgConfirmed),
                        (Icons.directions_walk, l10n.msgNearTurn),
                        (Icons.campaign_outlined, l10n.msgYourTurn),
                        (Icons.schedule, l10n.msgDelayed),
                      ])
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(icon, size: 18, color: theme.colorScheme.primary),
                              const SizedBox(width: 10),
                              Expanded(child: Text(text)),
                              Icon(Icons.check, size: 18, color: context.tones.success),
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      Text(l10n.notificationsHelp, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(l10n.recentVisitsTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final (f, label) in [
                    (_Filter.all, l10n.filterAll),
                    (_Filter.completed, l10n.ticketStatus(TicketStatus.completed)),
                    (_Filter.cancelled, l10n.ticketStatus(TicketStatus.cancelled)),
                  ])
                    ChoiceChip(
                      key: Key('profile.filter.${f.name}'),
                      label: Text(label),
                      selected: _filter == f,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: _filter == f ? Theme.of(context).colorScheme.onPrimary : theme.colorScheme.onSurface,
                      ),
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (history.isLoading && visits.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: LoadingSkeleton(),
                )
              else if (history.hasError)
                Text(failureMessage(l10n, history.error!))
              else if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: Text(l10n.noVisitsYet, key: const Key('profile.empty'))),
                )
              else
                for (final v in shown) _VisitCard(visit: v),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  key: const Key('profile.saved'),
                  leading: const Icon(Icons.bookmark_border),
                  title: Text(l10n.savedPlacesRow(ref.watch(savedBranchIdsProvider).length)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(Routes.saved),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  key: const Key('profile.help'),
                  leading: const Icon(Icons.help_outline),
                  title: Text(l10n.helpSupport),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go(Routes.help),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  key: const Key('profile.signOut'),
                  leading: Icon(Icons.logout, color: theme.colorScheme.error),
                  title: Text(
                    l10n.signOut,
                    style: TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w600),
                  ),
                  onTap: () => ref.read(sessionControllerProvider.notifier).signOut(),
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

class _Stat extends StatelessWidget {
  const _Stat({super.key, required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(color: context.tones.infoSoft, borderRadius: BorderRadius.circular(12)),
        child: Column(
          children: [
            Text(value, style: theme.textTheme.titleMedium?.copyWith(color: context.tones.tealDark)),
            Text(label, textAlign: TextAlign.center, maxLines: 2, style: theme.textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit});

  final VisitRecord visit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final t = visit.ticket;
    final done = t.status == TicketStatus.completed;
    final when = DateFormat.MMMd(l10n.localeName).add_Hm().format(visit.when);
    return Card(
      key: Key('profile.visit.${t.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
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
                      Text('${visit.businessName} · ${visit.branchName}', style: theme.textTheme.titleSmall),
                      Text(
                        '${visit.serviceName} · ${l10n.tokenLabel} ${t.tokenLabel}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Pill(
                    label: l10n.ticketStatus(t.status),
                    background: done ? context.tones.successSoft : context.tones.amberSoft,
                    foreground: done ? context.tones.success : context.tones.amberInk,
                  ),
                ),
              ],
            ),
            const Divider(height: 18),
            Row(
              children: [
                Expanded(child: Text(when, style: theme.textTheme.bodySmall)),
                TextButton.icon(
                  key: Key('profile.bookAgain.${t.id}'),
                  onPressed: () => context.go(Routes.branch(t.branchId)),
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: Text(l10n.bookAgain, semanticsLabel: l10n.bookAgainAt(visit.businessName)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
