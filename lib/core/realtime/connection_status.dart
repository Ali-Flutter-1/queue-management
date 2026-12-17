import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/app_failure.dart';

/// Whether the last server call got through. Set by live screens
/// ([liveQuery]) and user actions; drives the offline banner.
class ConnectionStatus extends Notifier<bool> {
  @override
  bool build() => true;

  void online() {
    if (!state) state = true;
  }

  void offline() {
    if (state) state = false;
  }

  /// Marks offline when [error] is a network failure; other errors mean the
  /// server answered, so we're online.
  void reportError(Object error) => isNetworkFailure(error) ? offline() : online();
}

final connectionOnlineProvider = NotifierProvider<ConnectionStatus, bool>(ConnectionStatus.new);

bool isNetworkFailure(Object error) => error is AppFailure && error.code == AppErrorCode.network;
