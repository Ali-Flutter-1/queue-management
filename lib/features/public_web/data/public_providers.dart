import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/public_repository.dart';

final publicRepositoryProvider = Provider<PublicRepository>((ref) => ref.watch(fakeBackendProvider));
