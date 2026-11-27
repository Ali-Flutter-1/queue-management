import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../core/settings/settings_store.dart';

/// App-bar language picker (FR-23). Urdu switches the whole app to RTL.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      key: const Key('app.language'),
      tooltip: l10n.language,
      icon: const Icon(Icons.translate),
      onSelected: (code) => ref.read(localeProvider.notifier).set(Locale(code)),
      itemBuilder: (_) => [
        PopupMenuItem(value: 'en', child: Text(l10n.languageEnglish)),
        PopupMenuItem(value: 'ur', child: Text(l10n.languageUrdu)),
      ],
    );
  }
}
