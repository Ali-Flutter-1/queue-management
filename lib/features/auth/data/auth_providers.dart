import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../../../core/config/app_config.dart';
import '../../../core/server_backend/server_backend_provider.dart';
import '../domain/auth_repository.dart';

/// Demo backend by default; `BACKEND=server` uses the Serverpod server (ADR-043).
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AppConfig.useServer
      ? ref.watch(serverBackendProvider)
      : ref.watch(fakeBackendProvider),
);
