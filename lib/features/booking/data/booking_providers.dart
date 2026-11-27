import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/fake_backend/fake_backend_provider.dart';
import '../domain/ticket_repository.dart';

final ticketRepositoryProvider =
    Provider<TicketRepository>((ref) => ref.watch(fakeBackendProvider));
