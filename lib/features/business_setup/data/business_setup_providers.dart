import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/business_setup_repository.dart';

final businessSetupRepositoryProvider =
    Provider<BusinessSetupRepository>((ref) => ref.watch(fakeBackendProvider));
