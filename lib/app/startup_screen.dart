import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/presentation/session_controller.dart';
import 'error_view.dart';

/// First screen: a spinner while the saved session loads, or
/// "You're offline · Try again" if it couldn't be loaded. The saved sign-in is
/// kept, so the user isn't sent back to login just for being offline.
class StartupScreen extends ConsumerWidget {
  const StartupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final error = session.hasValue || session.isLoading ? null : session.error;
    return Scaffold(
      body: error == null
          ? const Center(child: CircularProgressIndicator())
          : ErrorRetryView(error: error, onRetry: () => ref.invalidate(sessionControllerProvider)),
    );
  }
}
