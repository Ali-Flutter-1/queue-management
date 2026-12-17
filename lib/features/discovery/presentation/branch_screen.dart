import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/domain/entities.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../booking/data/booking_providers.dart';
import '../../booking/presentation/booking_providers.dart';
import '../domain/discovery_repository.dart';
import 'discovery_providers.dart';
import 'save_button.dart';
import 'discovery_screen.dart' show businessIcon;
import 'hours_label.dart';

/// Branch page (FR-7, FR-29): pick a service, optionally who serves you, and
/// join — styled after the Stitch "Branch details & live counter" design.
class BranchScreen extends ConsumerStatefulWidget {
  const BranchScreen({super.key, required this.branchId});

  final String branchId;

  @override
  ConsumerState<BranchScreen> createState() => _BranchScreenState();
}

class _BranchScreenState extends ConsumerState<BranchScreen> {
  /// One idempotency key per (service, person) join intent (ADR-009): a double
  /// tap or a retry reuses it, so it can never create two tickets.
  final Map<String, String> _joinKeys = {};
  bool _joining = false;
  String? _serviceId;
  String? _counterId;

  ServiceQueueInfo? _selected(BranchDetails d) {
    if (d.services.isEmpty) return null;
    return d.services.firstWhere((s) => s.service.id == _serviceId, orElse: () => d.services.first);
  }

  Future<void> _join(BranchDetails details, ServiceQueueInfo info) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final intent = '${info.service.id}/$_counterId';
    final key = _joinKeys.putIfAbsent(intent, () => const Uuid().v4());
    setState(() => _joining = true);
    try {
      final ticket = await ref
          .read(ticketRepositoryProvider)
          .joinQueue(
            branchId: widget.branchId,
            serviceId: info.service.id,
            preferredCounterId: _counterId,
            idempotencyKey: key,
          );
      _joinKeys.remove(intent);
      ref.invalidate(myActiveTicketsProvider);
      if (mounted) context.go(Routes.ticket(ticket.id));
    } on AppFailure catch (e) {
      _joinKeys.remove(intent);
      final existing = e.code == AppErrorCode.alreadyHasActiveTicket
          ? (await ref.read(
              myActiveTicketsProvider.future,
            )).where((t) => t.businessId == details.business.id).firstOrNull
          : null;
      messenger.showSnackBar(
        SnackBar(
          content: Text(failureMessage(l10n, e)),
          action: existing == null || !mounted
              ? null
              : SnackBarAction(label: l10n.viewMyTicket, onPressed: () => context.go(Routes.ticket(existing.id))),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final details = ref.watch(branchDetailsProvider(widget.branchId));

    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => context.go(Routes.customer)),
        actions: [
          SaveButton(branchId: widget.branchId),
          const SizedBox(width: 4),
        ],
        title: details.value == null
            ? null
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${details.value!.business.name} · ${details.value!.branch.name}'),
                  Text(l10n.businessType(details.value!.business.type), style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
      ),
      bottomNavigationBar: details.value == null ? null : ReadableWidth(child: _bottomBar(context, details.value!)),
      body: ReadableWidth(
        child: details.when(
          loading: () => const LoadingSkeleton(),
          error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(branchDetailsProvider(widget.branchId))),
          data: (d) => _content(context, d),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BranchDetails d) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = _selected(d);
    final hours = todayHoursLabel(l10n, d);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // Hero (photos come later; a branded banner for now).
        Container(
          height: 170,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [AppColors.teal, AppColors.tealDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              PositionedDirectional(
                end: -10,
                top: -6,
                child: Icon(businessIcon(d.business.type), size: 150, color: Colors.white.withValues(alpha: 0.12)),
              ),
              PositionedDirectional(
                start: 14,
                bottom: 14,
                child: Pill(
                  key: const Key('branch.hours'),
                  dot: true,
                  label: d.isOpenNow ? hours : '${l10n.closedNow} · $hours',
                  background: Colors.black.withValues(alpha: 0.45),
                  foreground: d.isOpenNow ? AppColors.heroOpen : Colors.white,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.location_on_outlined, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.branch.address, style: theme.textTheme.titleSmall),
                  if (d.branch.requireCheckIn)
                    Text(
                      l10n.qrCheckInAvailable,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                ],
              ),
            ),
          ],
        ),
        if (d.isHealthcare) ...[
          const SizedBox(height: 12),
          _Notice(text: '${l10n.notEmergencyNotice} ${l10n.urgentFirstNotice}'),
        ],
        const SizedBox(height: 16),
        _SectionLabel(d.services.length > 1 ? l10n.chooseServiceTitle : l10n.selectedService),
        for (final s in d.services)
          _ServiceCard(
            info: s,
            type: d.business.type,
            selected: s.service.id == selected?.service.id,
            onTap: () => setState(() {
              _serviceId = s.service.id;
              _counterId = null;
            }),
          ),
        if (selected != null && selected.providers.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: Text(l10n.selectWhoTitle, style: theme.textTheme.titleMedium)),
              Pill(label: l10n.liveStatus, background: context.tones.tealSoft, foreground: theme.colorScheme.primary),
            ],
          ),
          const SizedBox(height: 8),
          _ChoiceCard(
            key: const Key('provider.any'),
            icon: Icons.groups_outlined,
            title: l10n.anyoneAvailable,
            badge: Pill(label: l10n.recommended, background: context.tones.amber, foreground: Colors.black87),
            subtitle: '${l10n.shortestWaitTime} · ${l10n.waitInline(l10n.estimate(selected.estimate))}',
            selected: _counterId == null,
            highlight: true,
            onTap: () => setState(() => _counterId = null),
          ),
          for (final p in selected.providers) _providerCard(context, selected, p),
        ],
      ],
    );
  }

  Widget _providerCard(BuildContext context, ServiceQueueInfo s, ProviderOption p) {
    final l10n = AppLocalizations.of(context);
    final open = s.providers.where((x) => x.isOpen).toList();
    final fastest = open.isEmpty ? null : open.reduce((a, b) => a.estimate.maxMinutes <= b.estimate.maxMinutes ? a : b);
    final isFaster =
        p.isOpen &&
        fastest?.counterId == p.counterId &&
        open.where((x) => x.estimate.maxMinutes == p.estimate.maxMinutes).length == 1 &&
        open.length > 1;
    return _ChoiceCard(
      key: Key('provider.${p.counterId}'),
      icon: p.isOpen ? Icons.chair_alt_outlined : Icons.event_busy_outlined,
      title: p.name,
      badge: !p.isOpen
          ? Pill(label: l10n.away)
          : isFaster
          ? Pill(label: l10n.faster, background: context.tones.successSoft, foreground: context.tones.success)
          : null,
      subtitle: p.isOpen
          ? '${l10n.waitInline(l10n.estimate(p.estimate))} · ${l10n.aheadCount(p.peopleAhead)}'
          : l10n.staffClosed,
      selected: _counterId == p.counterId,
      enabled: p.isOpen,
      onTap: () => setState(() => _counterId = p.counterId),
    );
  }

  Widget _bottomBar(BuildContext context, BranchDetails d) {
    final l10n = AppLocalizations.of(context);
    final selected = _selected(d);
    if (selected == null) return const SizedBox.shrink();
    final bookable = selected.service.allowsAppointments && d.business.has(BusinessModule.appointments);
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: context.tones.line)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                if (bookable) ...[
                  OutlinedButton(
                    key: const Key('branch.book'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(96, 52)),
                    onPressed: () => context.go(Routes.book(widget.branchId, selected.service.id)),
                    child: Text(l10n.bookAppointment),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('branch.join'),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    icon: _joining
                        ? SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Theme.of(context).colorScheme.onPrimary),
                          )
                        : const Icon(Icons.confirmation_number_outlined),
                    label: Text(d.isOpenNow ? l10n.joinFree : l10n.closedNow),
                    onPressed: _joining || !d.isOpenNow ? null : () => _join(d, selected),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(l10n.freeCancelNote, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelMedium?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w700,
        letterSpacing: 1,
      ),
    ),
  );
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.info, required this.type, required this.selected, required this.onTap});

  final ServiceQueueInfo info;
  final BusinessType type;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = info.service;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? theme.colorScheme.primary : context.tones.line, width: selected ? 1.6 : 1),
      ),
      child: InkWell(
        key: Key('branch.service.${s.id}'),
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: context.tones.tealSoft, borderRadius: BorderRadius.circular(12)),
                child: Icon(businessIcon(type), color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.name, style: theme.textTheme.titleMedium),
                    Text(
                      info.openCounters == 0 ? l10n.noCounterOpen : l10n.waitingCount(info.waitingCount),
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (s.price != null)
                    Text(
                      l10n.priceLabel(s.price.toString()),
                      style: theme.textTheme.titleMedium?.copyWith(color: context.tones.tealDark),
                    ),
                  const SizedBox(height: 4),
                  Pill(
                    icon: Icons.schedule,
                    label: l10n.estimate(info.estimate),
                    background: context.tones.amberSoft,
                    foreground: context.tones.amberInk,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    this.badge,
    this.enabled = true,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? badge;
  final bool enabled;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Card(
        color: selected && highlight ? context.tones.tealSoft : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? scheme.primary : context.tones.line, width: selected ? 1.6 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: highlight ? scheme.primary : context.tones.infoSoft,
                  child: Icon(icon, color: highlight ? scheme.onPrimary : context.tones.info),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(title, style: theme.textTheme.titleSmall),
                          ?badge,
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(
                  !enabled
                      ? Icons.block
                      : selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? scheme.primary : scheme.outline,
                ),
              ],
            ),
          ),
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
      decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
          ),
        ],
      ),
    );
  }
}
