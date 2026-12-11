import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake_backend/fake_backend_provider.dart';
import '../config/app_config.dart';
import '../server_backend/server_backend_provider.dart';
import 'realtime_client.dart';

final realtimeClientProvider = Provider<RealtimeClient>(
  (ref) => AppConfig.useServer
      ? ref.watch(serverBackendProvider)
      : ref.watch(fakeBackendProvider),
);
