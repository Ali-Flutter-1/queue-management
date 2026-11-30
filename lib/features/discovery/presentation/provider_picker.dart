import 'package:flutter/material.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_labels.dart';
import '../domain/discovery_repository.dart';

/// Result of the "Who would you like?" sheet. `counterId == null` = anyone.
typedef ProviderChoice = ({String? counterId});

/// FR-29: lets the customer pick a staff member / counter or "anyone".
/// Returns `null` if dismissed. Skips the sheet when there is nothing to pick.
Future<ProviderChoice?> pickProvider(BuildContext context, ServiceQueueInfo info) async {
  if (info.providers.isEmpty) return (counterId: null);
  final l10n = AppLocalizations.of(context);
  return showModalBottomSheet<ProviderChoice>(
    context: context,
    builder: (context) => SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: Text(l10n.chooseStaffTitle, style: Theme.of(context).textTheme.titleMedium)),
          ListTile(
            key: const Key('provider.any'),
            leading: const Icon(Icons.groups_outlined),
            title: Text(l10n.anyoneAvailable),
            subtitle: Text(l10n.anyoneAvailableHelp),
            trailing: Text(l10n.estimate(info.estimate)),
            onTap: () => Navigator.pop(context, (counterId: null)),
          ),
          for (final p in info.providers)
            ListTile(
              key: Key('provider.${p.counterId}'),
              leading: const Icon(Icons.person_outline),
              title: Text(p.name),
              subtitle: p.isOpen ? null : Text(l10n.staffClosed),
              trailing: Text(l10n.estimate(p.estimate)),
              onTap: () => Navigator.pop(context, (counterId: p.counterId)),
            ),
        ],
      ),
    ),
  );
}
