import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/reports_repository.dart';

final reportsRepositoryProvider =
    Provider<ReportsRepository>((ref) => ref.watch(fakeBackendProvider));
