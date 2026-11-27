import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../features/auth/presentation/session_controller.dart';

class SignOutButton extends ConsumerWidget {
  const SignOutButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
        tooltip: AppLocalizations.of(context).signOut,
        icon: const Icon(Icons.logout),
        onPressed: () => ref.read(sessionControllerProvider.notifier).signOut(),
      );
}
