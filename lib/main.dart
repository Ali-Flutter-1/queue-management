import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/retry_policy.dart';
import 'core/settings/settings_store.dart';

Future<void> main() async {
  // Plain paths (/b/<slug>, /t/<id>) so shared links and QR codes open the
  // right page on web. The host must serve index.html for unknown paths.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers();
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    retry: appRetry,
    overrides: [settingsStoreProvider.overrideWithValue(SharedPrefsSettingsStore(prefs))],
    child: const QueueApp(),
  ));
}

/// Last line of defence (ADR-046): an error nobody caught (a dropped socket,
/// a failed background call) is logged instead of crashing the app, and a
/// widget that fails to build shows a quiet placeholder in release builds.
void installErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Icon(Icons.error_outline_rounded, color: Color(0xFF9E9E9E)),
          ),
        );
  }
}
