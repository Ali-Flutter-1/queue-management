import 'package:flutter/foundation.dart';

/// Build-time settings. Pass with `--dart-define=PUBLIC_BASE_URL=https://...`.
abstract final class AppConfig {
  static const _publicBaseUrl = String.fromEnvironment('PUBLIC_BASE_URL');

  /// Origin used in shareable links and QR codes (FR-26). On web it falls back
  /// to the page's own origin; on mobile without a define, links are paths.
  static String get publicBaseUrl {
    if (_publicBaseUrl.isNotEmpty) return _publicBaseUrl;
    if (kIsWeb) return Uri.base.origin;
    return '';
  }

  /// `--dart-define=BACKEND=server` runs on the Serverpod server (ADR-043);
  /// anything else (the default) uses the in-memory demo backend.
  static const backend = String.fromEnvironment(
    'BACKEND',
    defaultValue: 'demo',
  );

  static const useServer = backend == 'server';

  /// Public demo build (`--dart-define=DEMO=true`, server in demo mode): sign
  /// in with the fixed code 123456. The in-memory backend is always a demo.
  static const isDemo = bool.fromEnvironment('DEMO') || !useServer;

  /// Serverpod API origin, `--dart-define=SERVER_URL=https://api.example.com/`.
  static const serverUrl = String.fromEnvironment(
    'SERVER_URL',
    defaultValue: 'http://localhost:8080/',
  );

  /// Urdu is hidden for now (English only). `--dart-define=URDU=true` brings
  /// back the language switch; the Urdu translations are kept up to date.
  static const urdu = bool.fromEnvironment('URDU');

  static String absolute(String path) => '$publicBaseUrl$path';

  /// Shown in Help & support. Must match `version:` in pubspec.yaml (a test
  /// checks it).
  static const version = '1.0.0';

  /// Terms and Privacy are drafts until a lawyer signs them off (ROADMAP:
  /// legal review). While false, both pages show a "draft" banner.
  static const legalReviewed = false;
}
