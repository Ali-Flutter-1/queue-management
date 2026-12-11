import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../../../core/config/app_config.dart';
import '../../../core/server_backend/server_backend_provider.dart';
import '../domain/platform_admin_repository.dart';

final platformAdminRepositoryProvider = Provider<PlatformAdminRepository>(
  (ref) => AppConfig.useServer
      ? ref.watch(serverBackendProvider)
      : ref.watch(fakeBackendProvider),
);
