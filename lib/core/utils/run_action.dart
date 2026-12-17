import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/failure_message.dart';
import '../l10n/generated/app_localizations.dart';
import '../realtime/connection_status.dart';

/// Runs [action], shows a translated error (or [success]) in a SnackBar.
/// Returns whether it succeeded. Never throws: offline, the user sees
/// "No internet connection" and can try again.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final status = ProviderScope.containerOf(context, listen: false).read(connectionOnlineProvider.notifier);
  try {
    await action();
    status.online();
    if (success != null) messenger.showSnackBar(SnackBar(content: Text(success)));
    return true;
  } catch (e) {
    status.reportError(e);
    messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    return false;
  }
}
