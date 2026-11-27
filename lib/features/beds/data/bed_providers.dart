import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/bed_repository.dart';

final bedRepositoryProvider = Provider<BedRepository>((ref) => ref.watch(fakeBackendProvider));
