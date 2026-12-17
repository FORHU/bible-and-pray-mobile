import 'dart:convert';
import 'dart:io';

import 'package:biblenprayer/features/library/models/voice_pack.dart';
import 'package:biblenprayer/features/library/offline/device_voice_pack_storage_io.dart';
import 'package:biblenprayer/features/library/offline/voice_pack_storage.dart';
import 'package:biblenprayer/shared/sha256.dart';
import 'package:flutter_test/flutter_test.dart';

List<int> bytesOf(String id) => utf8.encode('voice $id');

VoiceFile voice(String id, int verse) {
  final bytes = bytesOf(id);
  return VoiceFile(
    id: id,
    chapter: 1,
    verse: verse,
    durationMs: 4000,
    sizeBytes: bytes.length,
    sha256: sha256Hex(bytes),
    contributorName: 'Ana',
    audioUrl: '/v1/voice-overs/$id/audio?variant=offline',
  );
}

VoicePack pack(List<VoiceFile> files) => VoicePack(
  version: 'en-asv',
  bookId: 'ruth',
  bookName: 'Ruth',
  revision: 'r1',
  files: files,
  savedAt: DateTime.utc(2026, 12, 17),
);

void main() {
  late Directory dir;
  late FileVoicePackStorage storage;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('offline-voices-');
    addTearDown(() => dir.delete(recursive: true));
    storage = FileVoicePackStorage(root: () async => dir);
  });

  test('saves files, lists the pack once committed, and plays them from the device', () async {
    final a = voice('a', 1);
    final b = voice('b', 2);
    await storage.saveFile('ana', 'en-asv', 'ruth', a, bytesOf('a'));

    expect(await storage.has('ana', 'en-asv', 'ruth', a), isTrue);
    expect(await storage.has('ana', 'en-asv', 'ruth', b), isFalse);
    // A stopped download is not a pack yet.
    expect(await storage.list('ana'), isEmpty);

    await storage.saveFile('ana', 'en-asv', 'ruth', b, bytesOf('b'));
    await storage.commit('ana', pack([a, b]));

    expect((await storage.list('ana')).single.files.map((f) => f.id), ['a', 'b']);
    final path = await storage.pathOf('ana', 'en-asv', 'ruth', b);
    expect(await File(path!).readAsBytes(), bytesOf('b'));
    // Survives an app restart.
    expect((await FileVoicePackStorage(root: () async => dir).read('ana', 'en-asv', 'ruth'))!.revision, 'r1');
  });

  test('a damaged file is not saved', () async {
    final a = voice('a', 1);

    await expectLater(storage.saveFile('ana', 'en-asv', 'ruth', a, utf8.encode('cut short')), throwsA(isA<VoiceFileMismatch>()));

    expect(await storage.has('ana', 'en-asv', 'ruth', a), isFalse);
  });

  test('committing deletes files the pack no longer has', () async {
    final a = voice('a', 1);
    final b = voice('b', 2);
    await storage.saveFile('ana', 'en-asv', 'ruth', a, bytesOf('a'));
    await storage.saveFile('ana', 'en-asv', 'ruth', b, bytesOf('b'));

    await storage.commit('ana', pack([b]));

    expect(await storage.has('ana', 'en-asv', 'ruth', a), isFalse);
    expect(await storage.has('ana', 'en-asv', 'ruth', b), isTrue);
  });

  test('each account keeps its own voices, and removing deletes every file', () async {
    final a = voice('a', 1);
    await storage.saveFile('ana', 'en-asv', 'ruth', a, bytesOf('a'));
    await storage.commit('ana', pack([a]));

    expect(await storage.list('ben'), isEmpty);
    expect(await storage.pathOf('ben', 'en-asv', 'ruth', a), isNull);

    await storage.remove('ana', 'en-asv', 'ruth');

    expect(await storage.list('ana'), isEmpty);
    expect(await storage.has('ana', 'en-asv', 'ruth', a), isFalse);
  });
}
