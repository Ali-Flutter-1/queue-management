import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../app/language_button.dart';
import '../../../app/theme.dart';
import '../../../app/sign_out_button.dart';
import '../../../core/domain/entities.dart';
import '../../../core/errors/failure_message.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../../../core/utils/run_action.dart';
import '../data/platform_admin_providers.dart';
import '../domain/platform_admin_repository.dart';

final _listingsProvider = FutureProvider.autoDispose<List<BusinessListing>>(
  (ref) => ref.watch(platformAdminRepositoryProvider).businesses(),
);

/// FR-2: approve or suspend businesses.
class PlatformAdminScreen extends ConsumerWidget {
  const PlatformAdminScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final listings = ref.watch(_listingsProvider);

    Future<void> setStatus(BusinessListing l, BusinessStatus status) async {
      final ok = await runAction(
        context,
        () => ref
            .read(platformAdminRepositoryProvider)
            .setBusinessStatus(l.business.id, status, idempotencyKey: const Uuid().v4()),
      );
      if (ok) ref.invalidate(_listingsProvider);
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          const AppLogo(showName: false),
          const SizedBox(width: 10),
          Flexible(child: Text(l10n.adminTitle, overflow: TextOverflow.ellipsis)),
        ]),
        actions: const [LanguageToggle(), SizedBox(width: 4), SignOutButton()],
      ),
      body: listings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(failureMessage(l10n, e))),
        data: (all) {
          final pending = all.where((l) => l.business.status == BusinessStatus.pending).toList();
          final others = all.where((l) => l.business.status != BusinessStatus.pending).toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.pendingTitle, style: Theme.of(context).textTheme.titleMedium),
              if (pending.isEmpty)
                Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(l10n.noPending)),
              for (final l in pending)
                Card(
                  key: Key('admin.pending.${l.business.id}'),
                  child: ListTile(
                    title: Text(l.business.name),
                    subtitle: Text([
                      l10n.businessType(l.business.type),
                      if (l.branchName != null) l.branchName!,
                      if (l.address != null) l.address!,
                      l10n.ownerLabel(l.ownerPhone),
                    ].join(' · ')),
                    isThreeLine: true,
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => setStatus(l, BusinessStatus.suspended),
                          child: Text(l10n.suspend),
                        ),
                        FilledButton(
                          key: Key('admin.approve.${l.business.id}'),
                          onPressed: () => setStatus(l, BusinessStatus.approved),
                          child: Text(l10n.approve),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              Text(l10n.allBusinessesTitle, style: Theme.of(context).textTheme.titleMedium),
              for (final l in others)
                Card(child: ListTile(
                  key: Key('admin.business.${l.business.id}'),
                  title: Text(l.business.name),
                  subtitle: Wrap(spacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text(l10n.businessType(l.business.type)),
                    Pill(
                      label: l10n.businessStatus(l.business.status),
                      background: l.business.status == BusinessStatus.approved ? AppColors.successSoft : AppColors.amberSoft,
                      foreground: l.business.status == BusinessStatus.approved ? AppColors.success : AppColors.amberInk,
                    ),
                  ]),
                  trailing: l.business.status == BusinessStatus.approved
                      ? TextButton(
                          onPressed: () => setStatus(l, BusinessStatus.suspended),
                          child: Text(l10n.suspend),
                        )
                      : TextButton(
                          onPressed: () => setStatus(l, BusinessStatus.approved),
                          child: Text(l10n.reapprove),
                        ),
                )),
            ],
          );
        },
      ),
    );
  }
}
