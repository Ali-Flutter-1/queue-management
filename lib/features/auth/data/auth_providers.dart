import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/auth_repository.dart';

/// Swap the body for the real implementation once ADR-004 is decided.
final authRepositoryProvider =
    Provider<AuthRepository>((ref) => ref.watch(fakeBackendProvider));
