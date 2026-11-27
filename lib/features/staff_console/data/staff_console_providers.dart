import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/staff_queue_repository.dart';

final staffQueueRepositoryProvider =
    Provider<StaffQueueRepository>((ref) => ref.watch(fakeBackendProvider));
