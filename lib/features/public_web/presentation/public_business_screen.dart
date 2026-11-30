import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../core/domain/entities.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/realtime/live_query.dart';
import '../../auth/presentation/login_screen.dart' show normalizePkPhone;
import '../../auth/presentation/session_controller.dart';
import '../../booking/data/booking_providers.dart';
import '../../booking/presentation/booking_providers.dart';
import '../../discovery/domain/discovery_repository.dart';
import '../../discovery/presentation/provider_picker.dart';
import '../data/public_providers.dart';

/// Resolves the slug once, then follows the branch live.
final publicPageProvider = StreamProvider.autoDispose.family<BranchDetails, String>((ref, slug) async* {
  final repo = ref.watch(publicRepositoryProvider);
  final first = await repo.businessPage(slug);
  yield* liveQuery(ref, first.branch.id, () => repo.businessPage(slug));
});

/// FR-26: public business page `/b/<slug>`. Works signed out (no app, no
/// account) and signed in (joins as the account holder).
class PublicBusinessScreen extends ConsumerWidget {
  const PublicBusinessScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final page = ref.watch(publicPageProvider(slug));
    final signedIn = ref.watch(sessionControllerProvider).value != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(page.value?.business.name ?? ''),
        actions: [
          const LanguageButton(),
          if (!signedIn)
            TextButton(onPressed: () => context.go(Routes.login), child: Text(l10n.loginTitle)),
        ],
      ),
      body: page.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              e is AppFailure && e.code == AppErrorCode.notFound ? l10n.pageNotFound : failureMessage(l10n, e),
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (d) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(d.business.name, style: Theme.of(context).textTheme.headlineSmall),
                Text('${l10n.businessType(d.business.type)} · ${d.branch.name}'),
                Text(d.branch.address, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Text(
                  d.isOpenNow
                      ? (d.today.open == null
                          ? ''
                          : l10n.openToday(formatMinutes(d.today.open!.start), formatMinutes(d.today.open!.end)))
                      : l10n.closedNow,
                  key: const Key('public.hours'),
                ),
                if (d.isHealthcare) ...[
                  const SizedBox(height: 8),
                  Text(l10n.notEmergencyNotice, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: 16),
                for (final s in d.services)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.service.name, style: Theme.of(context).textTheme.titleMedium),
                          Text(s.openCounters == 0
                              ? l10n.noCounterOpen
                              : '${l10n.waitingCount(s.waitingCount)} · ${l10n.estimate(s.estimate)}'),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              FilledButton(
                                key: Key('public.join.${s.service.id}'),
                                onPressed: d.isOpenNow ? () => _join(context, ref, d, s, signedIn) : null,
                                child: Text(l10n.joinQueue),
                              ),
                              if (s.service.allowsAppointments && d.business.has(BusinessModule.appointments))
                                OutlinedButton(
                                  onPressed: () => context.go(
                                      signedIn ? Routes.book(d.branch.id, s.service.id) : Routes.login),
                                  child: Text(signedIn ? l10n.bookAppointment : l10n.signInToBook),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _join(BuildContext context, WidgetRef ref, BranchDetails d, ServiceQueueInfo s, bool signedIn) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final choice = await pickProvider(context, s);
    if (choice == null || !context.mounted) return;
    if (signedIn) {
      try {
        final t = await ref.read(ticketRepositoryProvider).joinQueue(
            branchId: d.branch.id,
            serviceId: s.service.id,
            preferredCounterId: choice.counterId,
            idempotencyKey: const Uuid().v4());
        ref.invalidate(myActiveTicketsProvider);
        if (context.mounted) context.go(Routes.ticket(t.id));
      } catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
      }
      return;
    }
    final route = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _GuestJoinDialog(
        branchId: d.branch.id,
        serviceId: s.service.id,
        serviceName: s.service.name,
        price: s.service.price,
        preferredCounterId: choice.counterId,
      ),
    );
    if (route != null && context.mounted) context.go(route);
  }
}

class _GuestJoinDialog extends ConsumerStatefulWidget {
  const _GuestJoinDialog({
    required this.branchId,
    required this.serviceId,
    required this.serviceName,
    this.price,
    this.preferredCounterId,
  });

  final num? price;

  final String branchId;
  final String serviceId;
  final String serviceName;
  final String? preferredCounterId;

  @override
  ConsumerState<_GuestJoinDialog> createState() => _GuestJoinDialogState();
}

class _GuestJoinDialogState extends ConsumerState<_GuestJoinDialog> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _key = const Uuid().v4();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final g = await ref.read(publicRepositoryProvider).joinAsGuest(
            branchId: widget.branchId,
            serviceId: widget.serviceId,
            name: _name.text,
            phone: _phone.text.trim().isEmpty ? null : normalizePkPhone(_phone.text),
            preferredCounterId: widget.preferredCounterId,
            idempotencyKey: _key,
          );
      if (mounted) Navigator.pop(context, Routes.guestTicket(g.ticket.id, g.accessToken));
    } catch (e) {
      if (mounted) setState(() => _error = failureMessage(AppLocalizations.of(context), e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.webWalkInPass.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary, letterSpacing: 1)),
          Text(l10n.joinNoApp, style: theme.textTheme.titleLarge),
          Text(l10n.guestJoinIntro, style: theme.textTheme.bodySmall),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.primary,
                  child: const Icon(Icons.content_cut, color: Colors.white, size: 18)),
              title: Text(widget.serviceName),
              subtitle: Text([
                if (widget.price != null) l10n.priceLabel(widget.price.toString()),
                l10n.anyAvailable,
              ].join(' · ')),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            key: const Key('guest.name'),
            controller: _name,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.yourNameLabel, prefixIcon: const Icon(Icons.person_outline)),
          ),
          const SizedBox(height: 10),
          TextField(
            key: const Key('guest.phone'),
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: l10n.phoneForUpdatesLabel,
              hintText: '300 1234567',
              prefixText: '+92  ',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ],
          const SizedBox(height: 14),
          FilledButton.icon(
            key: const Key('guest.submit'),
            style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.confirmation_number_outlined),
            label: Text(l10n.getWebTicket),
            onPressed: _busy ? null : _submit,
          ),
          const SizedBox(height: 6),
          Text(l10n.noPasswordNote, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
