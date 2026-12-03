import 'dart:typed_data';

import 'package:http/http.dart' as http;

/// The web recorder ignores the path and hands back a `blob:` URL.
Future<String> newRecordingPath() async => '';

/// Reads a `blob:` URL's bytes (the browser serves it locally).
Future<Uint8List> readRecording(String path) async => (await http.get(Uri.parse(path))).bodyBytes;
