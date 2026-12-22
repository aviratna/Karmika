import 'dart:io';
import 'dart:typed_data';

Future<Uint8List> readRecording(String path) async {
  final f = File(path);
  final bytes = await f.readAsBytes();
  await f.delete(); // the recording is not kept on the phone either
  return bytes;
}
