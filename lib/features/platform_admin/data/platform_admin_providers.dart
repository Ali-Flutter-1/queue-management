import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/platform_admin_repository.dart';

final platformAdminRepositoryProvider =
    Provider<PlatformAdminRepository>((ref) => ref.watch(fakeBackendProvider));
