import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../core/realtime/connection_status.dart';
import '../core/settings/settings_store.dart';
import 'error_view.dart';
import 'router.dart';
import 'theme.dart';

class QueueApp extends ConsumerWidget {
  const QueueApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final urdu = ref.watch(urduEnabledProvider);
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: urdu ? AppLocalizations.supportedLocales : const [Locale('en')],
      locale: urdu ? ref.watch(localeProvider) : const Locale('en'),
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => OfflineBanner(
        offline: !ref.watch(connectionOnlineProvider),
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
