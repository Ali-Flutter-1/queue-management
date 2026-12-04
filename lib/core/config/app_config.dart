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

  static String absolute(String path) => '$publicBaseUrl$path';

  /// Shown in Help & support. Must match `version:` in pubspec.yaml (a test
  /// checks it).
  static const version = '1.0.0';

  /// Terms and Privacy are drafts until a lawyer signs them off (ROADMAP:
  /// legal review). While false, both pages show a "draft" banner.
  static const legalReviewed = false;
}
