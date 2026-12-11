import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../core/settings/settings_store.dart';

/// App-bar language picker (FR-23). Urdu switches the whole app to RTL.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(urduEnabledProvider)) return const SizedBox.shrink();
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

/// Compact "EN | اردو" switch used on the login and home headers. Hidden
/// while Urdu is off ([urduEnabledProvider]).
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(urduEnabledProvider)) return const SizedBox.shrink();
    final current = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    Widget option(String code, String label) {
      final selected = current == code;
      return InkWell(
        key: Key('lang.$code'),
        borderRadius: BorderRadius.circular(999),
        onTap: () => ref.read(localeProvider.notifier).set(Locale(code)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? scheme.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            boxShadow: selected ? [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6)] : null,
          ),
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: selected ? scheme.primary : scheme.onSurfaceVariant)),
        ),
      );
    }

    return Container(
      key: const Key('app.languageToggle'),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [option('en', 'EN'), option('ur', 'اردو')]),
    );
  }
}

