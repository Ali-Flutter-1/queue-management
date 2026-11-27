import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/discovery_repository.dart';

final discoveryRepositoryProvider =
    Provider<DiscoveryRepository>((ref) => ref.watch(fakeBackendProvider));
