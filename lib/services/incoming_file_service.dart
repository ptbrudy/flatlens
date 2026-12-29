import 'dart:io';

import 'package:flutter/services.dart';

/// Files opened with FlatLens from another app, such as a chat attachment.
/// The native side copies them to the cache and hands over the path.
class IncomingFileService {
  static const MethodChannel _channel = MethodChannel('flatlens/incoming_file');

  void listen(void Function(Uint8List bytes) onFile, void Function() onError) {
    Future<void> take() async {
      try {
        final path = await _channel.invokeMethod<String>('take');
        if (path == null) return;
        final file = File(path);
        final bytes = await file.readAsBytes();
        await file.delete();
        onFile(bytes);
      } on MissingPluginException {
        // Desktop and tests have no native side.
      } catch (_) {
        onError();
      }
    }

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'ready') await take();
      if (call.method == 'failed') onError();
    });
    take();
  }

  void dispose() => _channel.setMethodCallHandler(null);
}
