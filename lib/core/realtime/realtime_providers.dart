import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../fake_backend/fake_backend_provider.dart';
import 'realtime_client.dart';

final realtimeClientProvider =
    Provider<RealtimeClient>((ref) => ref.watch(fakeBackendProvider));
