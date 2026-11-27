import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../core/domain/entities.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../booking/data/booking_providers.dart';
import '../../booking/presentation/booking_providers.dart';
import '../domain/discovery_repository.dart';
import 'discovery_providers.dart';

/// Branch page: services with live wait, and "Join queue" (FR-7).
class BranchScreen extends ConsumerStatefulWidget {
  const BranchScreen({super.key, required this.branchId});

  final String branchId;

  @override
  ConsumerState<BranchScreen> createState() => _BranchScreenState();
}

class _BranchScreenState extends ConsumerState<BranchScreen> {
  /// One idempotency key per service per join intent (ADR-009): a double tap
  /// or a retry reuses it, so it can never create two tickets.
  final Map<String, String> _joinKeys = {};
  String? _joining;

  Future<void> _join(BranchDetails details, ServiceQueueInfo info) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final key = _joinKeys.putIfAbsent(info.service.id, () => const Uuid().v4());
    setState(() => _joining = info.service.id);
    try {
      final ticket = await ref.read(ticketRepositoryProvider).joinQueue(
            branchId: widget.branchId,
            serviceId: info.service.id,
            idempotencyKey: key,
          );
      _joinKeys.remove(info.service.id);
      ref.invalidate(myActiveTicketsProvider);
      if (mounted) context.go(Routes.ticket(ticket.id));
    } on AppFailure catch (e) {
      _joinKeys.remove(info.service.id);
      final existing = e.code == AppErrorCode.alreadyHasActiveTicket
          ? (await ref.read(myActiveTicketsProvider.future))
              .where((t) => t.businessId == details.business.id)
              .firstOrNull
          : null;
      messenger.showSnackBar(SnackBar(
        content: Text(failureMessage(l10n, e)),
        action: existing == null || !mounted
            ? null
            : SnackBarAction(
                label: l10n.viewMyTicket,
                onPressed: () => context.go(Routes.ticket(existing.id)),
              ),
      ));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    } finally {
      if (mounted) setState(() => _joining = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(branchDetailsProvider(widget.branchId));

    return Scaffold(
      appBar: AppBar(title: Text(details.value?.business.name ?? '')),
      body: details.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
        data: (d) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(d.branch.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(d.branch.address),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.schedule,
                    size: 18,
                    color: d.isOpenNow
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.error),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    key: const Key('branch.hours'),
                    [
                      if (!d.isOpenNow) l10n.closedNow,
                      if (d.isHolidayToday)
                        l10n.holidayToday
                      else if (d.today.open == null)
                        l10n.closedToday
                      else
                        l10n.openToday(formatMinutes(d.today.open!.start), formatMinutes(d.today.open!.end)),
                    ].join(' · '),
                  ),
                ),
              ],
            ),
            if (d.isHealthcare) ...[
              const SizedBox(height: 12),
              _Notice(text: '${l10n.notEmergencyNotice} ${l10n.urgentFirstNotice}'),
            ],
            const SizedBox(height: 24),
            Text(l10n.servicesTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final s in d.services)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.service.name, style: Theme.of(context).textTheme.titleSmall),
                            if (s.service.price != null)
                              Text(l10n.priceLabel(s.service.price!.toString())),
                            const SizedBox(height: 4),
                            Text(
                              s.openCounters == 0
                                  ? l10n.noCounterOpen
                                  : '${l10n.waitingCount(s.waitingCount)} · ${l10n.estimate(s.estimate)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (s.service.allowsAppointments && d.business.has(BusinessModule.appointments)) ...[
                        OutlinedButton(
                          key: Key('branch.book.${s.service.id}'),
                          onPressed: () => context.go(Routes.book(widget.branchId, s.service.id)),
                          child: Text(l10n.bookAppointment),
                        ),
                        const SizedBox(width: 8),
                      ],
                      FilledButton(
                        key: Key('branch.join.${s.service.id}'),
                        onPressed: _joining != null || !d.isOpenNow ? null : () => _join(d, s),
                        child: _joining == s.service.id
                            ? const SizedBox.square(
                                dimension: 16, child: CircularProgressIndicator(strokeWidth: 2))
                            : Text(l10n.joinQueue),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(color: scheme.onErrorContainer))),
        ],
      ),
    );
  }
}
