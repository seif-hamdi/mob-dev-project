import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

// The recorder returns a blob URL on stop and ignores the output path.
Future<String> recordingPath() async => '';

Future<Uint8List> readRecording(String url) async {
  final response = await web.window.fetch(url.toJS).toDart;
  if (!response.ok) throw StateError('Recording is no longer available.');
  return (await response.arrayBuffer().toDart).toDart.asUint8List();
}

Future<void> discardRecording(String path) async {
  if (path.startsWith('blob:')) web.URL.revokeObjectURL(path);
}
