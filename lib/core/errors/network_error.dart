import 'dart:async';

import 'network_error_stub.dart' if (dart.library.io) 'network_error_io.dart' as platform;

/// True when [e] means "couldn't reach the server" (no internet, DNS failure,
/// timeout, dropped socket) rather than an answer from the server.
bool isNetworkError(Object e) => e is TimeoutException || platform.isPlatformNetworkError(e);
