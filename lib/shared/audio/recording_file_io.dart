import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// A new file for a take in the temporary folder (the system clears it).
Future<String> newRecordingPath() async {
  final dir = await getTemporaryDirectory();
  return '${dir.path}${Platform.pathSeparator}take-${DateTime.now().microsecondsSinceEpoch}.wav';
}

Future<Uint8List> readRecording(String path) => File(path).readAsBytes();
