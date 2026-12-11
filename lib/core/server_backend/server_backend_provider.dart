import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import 'server_backend.dart';

/// Used only when [AppConfig.useServer] (see each feature's data providers).
final serverBackendProvider = Provider<ServerBackend>((ref) {
  final backend = ServerBackend(AppConfig.serverUrl);
  ref.onDispose(backend.client.close);
  return backend;
});
