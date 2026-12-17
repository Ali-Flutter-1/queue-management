import 'dart:async';

import 'package:flutter/material.dart';

import '../core/errors/failure_message.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../core/realtime/connection_status.dart';

/// Full-area error state with a Try again button (ADR-046). Offline errors
/// say so plainly and also retry on their own every [autoRetryEvery], so an
/// unattended screen (waiting-room TV) recovers when the connection returns.
/// Anything else shows the translated failure message.
class ErrorRetryView extends StatefulWidget {
  const ErrorRetryView({
    super.key,
    required this.error,
    this.onRetry,
    this.autoRetryEvery = const Duration(seconds: 15),
  });

  final Object error;

  /// Usually `() => ref.invalidate(theProvider)`. No button when null.
  final VoidCallback? onRetry;

  final Duration autoRetryEvery;

  @override
  State<ErrorRetryView> createState() => _ErrorRetryViewState();
}

class _ErrorRetryViewState extends State<ErrorRetryView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.onRetry != null && isNetworkFailure(widget.error)) {
      _timer = Timer.periodic(widget.autoRetryEvery, (_) => widget.onRetry?.call());
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.error;
    final onRetry = widget.onRetry;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final offline = isNetworkFailure(error);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                offline ? Icons.wifi_off_rounded : Icons.error_outline_rounded,
                size: 48,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                offline ? l10n.offlineTitle : l10n.errorTitle,
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                offline ? l10n.offlineBody : failureMessage(l10n, error),
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 16),
                FilledButton.tonalIcon(
                  key: const Key('error.retry'),
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.tryAgain),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Thin strip shown above every screen while the last server call failed for
/// lack of a connection. Screens keep their last known data underneath.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.offline, required this.child});

  final bool offline;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!offline) return child;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Material(
          key: const Key('offline.banner'),
          color: scheme.inverseSurface,
          child: SafeArea(
            bottom: false,
            child: Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off_rounded, size: 18, color: scheme.onInverseSurface),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).offlineBanner,
                        style: TextStyle(color: scheme.onInverseSurface),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: child)),
      ],
    );
  }
}
