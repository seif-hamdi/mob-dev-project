import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

Future<Directory> _recordings() async {
  final documents = await getApplicationDocumentsDirectory();
  return Directory('${documents.path}/recordings');
}

Future<String> recordingPath() async {
  final directory = await _recordings();
  await directory.create(recursive: true);
  return '${directory.path}/${DateTime.now().microsecondsSinceEpoch}.m4a';
}

Future<Uint8List> readRecording(String path) => File(path).readAsBytes();

Future<void> discardRecording(String path) async {
  // Never delete an original selected through the file picker.
  final file = File(path);
  if (file.parent.path == (await _recordings()).path && await file.exists()) {
    await file.delete();
  }
}
