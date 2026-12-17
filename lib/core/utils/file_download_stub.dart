import 'dart:typed_data';

/// Not a browser: nothing to download, the caller uses the share sheet.
Future<bool> downloadFile(Uint8List bytes, {required String name, required String mimeType}) async => false;
