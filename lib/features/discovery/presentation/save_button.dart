import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/utils/run_action.dart';
import '../data/discovery_providers.dart';
import 'discovery_providers.dart';

/// FR-33: bookmark a place. One tap; the list refetches after the server
/// confirms (no optimistic state to undo).
class SaveButton extends ConsumerWidget {
  const SaveButton({super.key, required this.branchId, this.placeName});

  final String branchId;

  /// Names the place for screen readers when several cards are on screen.
  final String? placeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved = ref.watch(savedBranchIdsProvider).contains(branchId);
    return IconButton(
      key: Key('save.$branchId'),
      tooltip: placeName == null
          ? (saved ? l10n.unsavePlace : l10n.savePlace)
          : (saved ? l10n.unsavePlaceNamed(placeName!) : l10n.savePlaceNamed(placeName!)),
      isSelected: saved,
      visualDensity: VisualDensity.compact,
      icon: const Icon(Icons.bookmark_border),
      selectedIcon: Icon(Icons.bookmark, color: Theme.of(context).colorScheme.primary),
      onPressed: () async {
        final ok = await runAction(
          context,
          () => ref.read(discoveryRepositoryProvider).setSaved(branchId, !saved, idempotencyKey: const Uuid().v4()),
          success: saved ? l10n.placeRemoved : l10n.placeSaved,
        );
        if (ok) ref.invalidate(savedPlacesProvider);
      },
    );
  }
}
