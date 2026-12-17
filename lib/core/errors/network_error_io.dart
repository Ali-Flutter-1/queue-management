import 'dart:io';

bool isPlatformNetworkError(Object e) =>
    e is SocketException || e is HttpException || e is HandshakeException || e is WebSocketException;
