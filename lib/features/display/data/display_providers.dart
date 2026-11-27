import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/display_repository.dart';

final displayRepositoryProvider =
    Provider<DisplayRepository>((ref) => ref.watch(fakeBackendProvider));
