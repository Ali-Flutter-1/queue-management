import '../../../app/error_view.dart';
import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/theme.dart';
import '../../discovery/presentation/discovery_screen.dart' show businessIcon;
import '../../discovery/presentation/hours_label.dart';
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
/// Join intents in flight / their keys (kept across rebuilds of this screen).
final _joining = <String>{};
final _joinKeys = <String, String>{};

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
        title: const AppLogo(),
        actions: [
          const LanguageButton(),
          if (!signedIn)
            TextButton(onPressed: () => context.go(Routes.login), child: Text(l10n.loginTitle)),
          const SizedBox(width: 8),
        ],
      ),
      body: page.when(
        loading: () => const LoadingSkeleton(),
        error: (e, _) => e is AppFailure && e.code == AppErrorCode.notFound
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.pageNotFound, textAlign: TextAlign.center),
                ),
              )
            : ErrorRetryView(error: e, onRetry: () => ref.invalidate(publicPageProvider(slug))),
        data: (d) => ReadableWidth(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              _Hero(details: d),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.location_on_outlined, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(d.branch.address, style: Theme.of(context).textTheme.titleSmall)),
                ],
              ),
              if (d.isHealthcare) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.local_hospital_outlined, color: Theme.of(context).colorScheme.onErrorContainer),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l10n.notEmergencyNotice,
                          style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Text(l10n.chooseServiceTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final s in d.services)
                _PublicServiceCard(
                  details: d,
                  info: s,
                  signedIn: signedIn,
                  onJoin: d.isOpenNow ? () => _join(context, ref, d, s, signedIn) : null,
                ),
              const SizedBox(height: 12),
              Text(
                l10n.guestJoinIntro,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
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
      // One key per intent (branch, service, counter) until it succeeds, and
      // no second join while one is in flight (rule 11).
      final intent = '${d.branch.id}/${s.service.id}/${choice.counterId}';
      if (!_joining.add(intent)) return;
      final key = _joinKeys.putIfAbsent(intent, () => const Uuid().v4());
      try {
        final t = await ref.read(ticketRepositoryProvider).joinQueue(
            branchId: d.branch.id, serviceId: s.service.id, preferredCounterId: choice.counterId, idempotencyKey: key);
        _joinKeys.remove(intent);
        ref.invalidate(myActiveTicketsProvider);
        if (context.mounted) context.go(Routes.ticket(t.id));
      } on AppFailure catch (e) {
        _joinKeys.remove(intent);
        final existing = e.code == AppErrorCode.alreadyHasActiveTicket
            ? (await ref.read(myActiveTicketsProvider.future)).where((t) => t.businessId == d.business.id).firstOrNull
            : null;
        messenger.showSnackBar(SnackBar(
          content: Text(failureMessage(l10n, e)),
          action: existing == null || !context.mounted
              ? null
              : SnackBarAction(label: l10n.viewMyTicket, onPressed: () => context.go(Routes.ticket(existing.id))),
        ));
      } catch (e) {
        messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
      } finally {
        _joining.remove(intent);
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
                  child: Icon(Icons.content_cut, color: theme.colorScheme.onPrimary, size: 18)),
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

/// Brand banner with today's hours, matching the in-app branch page.
class _Hero extends StatelessWidget {
  const _Hero({required this.details});

  final BranchDetails details;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final d = details;
    final hours = todayHoursLabel(l10n, d);
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          colors: [AppColors.teal, AppColors.tealDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            end: -16,
            top: -12,
            child: Icon(businessIcon(d.business.type), size: 120, color: Colors.white.withValues(alpha: 0.12)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                d.business.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${l10n.businessType(d.business.type)} · ${d.branch.name}',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
              ),
              const SizedBox(height: 18),
              Pill(
                key: const Key('public.hours'),
                dot: true,
                label: d.isOpenNow ? hours : '${l10n.closedNow} · $hours',
                background: Colors.black.withValues(alpha: 0.35),
                foreground: d.isOpenNow ? AppColors.heroOpen : Colors.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PublicServiceCard extends StatelessWidget {
  const _PublicServiceCard({required this.details, required this.info, required this.signedIn, required this.onJoin});

  final BranchDetails details;
  final ServiceQueueInfo info;
  final bool signedIn;
  final VoidCallback? onJoin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final s = info.service;
    final d = details;
    final bookable = s.allowsAppointments && d.business.has(BusinessModule.appointments);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(color: context.tones.tealSoft, borderRadius: BorderRadius.circular(12)),
                  child: Icon(businessIcon(d.business.type), color: theme.colorScheme.primary),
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
                    if (info.openCounters > 0) ...[
                      const SizedBox(height: 4),
                      Pill(
                        icon: Icons.schedule,
                        label: l10n.estimate(info.estimate),
                        background: context.tones.amberSoft,
                        foreground: context.tones.amberInk,
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (bookable) ...[
                  OutlinedButton(
                    onPressed: () => context.go(signedIn ? Routes.book(d.branch.id, s.id) : Routes.login),
                    child: Text(signedIn ? l10n.bookAppointment : l10n.signInToBook),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: FilledButton(
                    key: Key('public.join.${s.id}'),
                    onPressed: onJoin,
                    child: Text(l10n.joinQueue, semanticsLabel: l10n.joinQueueAt('${s.name}, ${d.business.name}')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
