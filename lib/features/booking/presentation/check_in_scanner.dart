import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/l10n/generated/app_localizations.dart';

/// Full-screen QR scanner. Pops with the raw QR text, or `null`.
/// Only offered on Android/iOS/macOS; elsewhere the user types the code.
class CheckInScannerPage extends StatefulWidget {
  const CheckInScannerPage({super.key});

  static bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  @override
  State<CheckInScannerPage> createState() => _CheckInScannerPageState();
}

class _CheckInScannerPageState extends State<CheckInScannerPage> {
  bool _done = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.scanTitle)),
      body: MobileScanner(
        onDetect: (capture) {
          final raw = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
          if (raw == null || _done) return;
          _done = true;
          Navigator.pop(context, raw);
        },
        errorBuilder: (context, error) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(l10n.cameraUnavailable, textAlign: TextAlign.center),
          ),
        ),
      ),
    );
  }
}
