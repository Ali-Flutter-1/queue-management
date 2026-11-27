import 'package:flutter/material.dart';

import '../errors/failure_message.dart';
import '../l10n/generated/app_localizations.dart';

/// Runs [action], shows a translated error (or [success]) in a SnackBar.
/// Returns whether it succeeded.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    if (success != null) messenger.showSnackBar(SnackBar(content: Text(success)));
    return true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(failureMessage(l10n, e))));
    return false;
  }
}
