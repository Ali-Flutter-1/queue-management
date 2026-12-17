import '../../../app/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/language_button.dart';
import '../../../app/routes.dart';
import '../../../app/theme.dart';
import '../../../core/config/app_config.dart';
import '../../../core/l10n/generated/app_localizations.dart';

enum LegalDoc { terms, privacy }

/// The document text lives in `assets/legal/<doc>_<lang>.md` (ADR-041), not in
/// the ARB files: it is long, versioned as a whole, and reviewed by a lawyer.
final legalTextProvider = FutureProvider.family<String, (LegalDoc, String)>(
  // No bundle cache: small files, rarely opened, always the shipped version.
  (ref, key) => rootBundle.loadString('assets/legal/${key.$1.name}_${key.$2}.md', cache: false),
);

/// Terms of Service / Privacy Policy. Public: works signed out (web guests).
class LegalScreen extends ConsumerWidget {
  const LegalScreen({super.key, required this.doc, this.from});

  final LegalDoc doc;

  /// In-app path to return to; only local paths are honoured.
  final String? from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode == 'ur' ? 'ur' : 'en';
    final text = ref.watch(legalTextProvider((doc, lang)));
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(
          onPressed: () =>
              context.go(from != null && from!.startsWith('/') && !from!.startsWith('//') ? from! : Routes.customer),
        ),
        title: Text(doc == LegalDoc.terms ? l10n.termsOfService : l10n.privacyPolicy),
        actions: const [LanguageToggle(), SizedBox(width: 12)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: text.when(
            loading: () => const LoadingSkeleton(),
            error: (_, _) => Center(child: Text(l10n.errorGeneric)),
            data: (md) => ListView(
              key: Key('legal.${doc.name}'),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                if (!AppConfig.legalReviewed)
                  Container(
                    key: const Key('legal.draft'),
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: context.tones.amberSoft, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        Icon(Icons.edit_note, color: context.tones.amberInk),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(l10n.legalDraftNotice, style: TextStyle(color: context.tones.amberInk)),
                        ),
                      ],
                    ),
                  ),
                ...renderSimpleMarkdown(md, theme),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Just enough Markdown for the legal files: `#`/`##` headings, `- ` bullets,
/// `**bold**` spans and paragraphs.
List<Widget> renderSimpleMarkdown(String md, ThemeData theme) {
  InlineSpan spans(String line, TextStyle? style) {
    final parts = line.split('**');
    return TextSpan(
      style: style,
      children: [
        for (final (i, p) in parts.indexed)
          TextSpan(
            text: p,
            style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null,
          ),
      ],
    );
  }

  final out = <Widget>[];
  for (final raw in md.split('\n')) {
    final line = raw.trimRight();
    if (line.isEmpty) continue;
    if (line.startsWith('# ')) {
      out.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(line.substring(2), style: theme.textTheme.headlineSmall),
        ),
      );
    } else if (line.startsWith('## ')) {
      out.add(
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: Text(line.substring(3), style: theme.textTheme.titleMedium),
        ),
      );
    } else if (line.startsWith('- ')) {
      out.add(
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('•  '),
              Expanded(child: Text.rich(spans(line.substring(2), theme.textTheme.bodyMedium))),
            ],
          ),
        ),
      );
    } else {
      out.add(
        Padding(padding: const EdgeInsets.only(bottom: 8), child: Text.rich(spans(line, theme.textTheme.bodyMedium))),
      );
    }
  }
  return out;
}
