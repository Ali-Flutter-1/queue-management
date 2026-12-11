import 'package:serverpod/serverpod.dart';

import '../business/directory_service.dart';
import '../generated/protocol.dart';

/// The signed-in person (app Session).
class AccountEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  Future<MeInfo> me(Session session) => const DirectoryService().me(session);
}
