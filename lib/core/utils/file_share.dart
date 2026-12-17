import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import 'file_download_stub.dart' if (dart.library.js_interop) 'file_download_web.dart';

/// Hands a generated file to the system: the share sheet on phones (save to
/// Files, WhatsApp, email…), a download in the browser. ADR-047.
typedef FileSharer = Future<void> Function(Uint8List bytes, {required String name, required String mimeType, Rect? origin});

/// Override in tests to capture files instead of opening the share sheet.
final fileSharerProvider = Provider<FileSharer>((ref) => shareFile);

Future<void> shareFile(Uint8List bytes, {required String name, required String mimeType, Rect? origin}) async {
  if (await downloadFile(bytes, name: name, mimeType: mimeType)) return;
  await SharePlus.instance.share(ShareParams(
    files: [XFile.fromData(bytes, name: name, mimeType: mimeType)],
    fileNameOverrides: [name],
    downloadFallbackEnabled: true,
    sharePositionOrigin: origin,
  ));
}
