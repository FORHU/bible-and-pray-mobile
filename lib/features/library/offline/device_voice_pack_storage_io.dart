import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/voice_pack.dart';
import 'device_offline_library_io.dart' show isOutOfSpace, safeFolderName;
import 'voice_pack_storage.dart';

/// Voice packs as files: `offline_voices/<account>/<version>/<book>/<voice id>.m4a`, with
/// `pack.json` beside them, written last. A folder without `pack.json` is a download that was
/// stopped; its finished files are kept and reused when the download starts again.
class FileVoicePackStorage implements VoicePackStorage {
  FileVoicePackStorage({Future<Directory> Function()? root}) : _root = root ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _root;

  static String get _sep => Platform.pathSeparator;

  Future<Directory> _accountDir(String account) async =>
      Directory('${(await _root()).path}${_sep}offline_voices$_sep${safeFolderName(account)}');

  Future<Directory> _bookDir(String account, String version, String bookId) async =>
      Directory('${(await _accountDir(account)).path}$_sep${safeFolderName(version)}$_sep${safeFolderName(bookId)}');

  File _voice(Directory dir, VoiceFile file) => File('${dir.path}$_sep${safeFolderName(file.id)}.m4a');

  File _packFile(Directory dir) => File('${dir.path}${_sep}pack.json');

  @override
  bool get supported => true;

  Future<VoicePack?> _readPack(Directory dir) async {
    final file = _packFile(dir);
    if (!await file.exists()) return null;
    try {
      return VoicePack.fromJson(jsonDecode(await file.readAsString()) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  @override
  Future<List<VoicePack>> list(String account) async {
    final root = await _accountDir(account);
    if (!await root.exists()) return const [];
    final packs = <VoicePack>[];
    await for (final version in root.list(followLinks: false)) {
      if (version is! Directory) continue;
      await for (final book in version.list(followLinks: false)) {
        if (book is! Directory) continue;
        final pack = await _readPack(book);
        if (pack != null) packs.add(pack);
      }
    }
    return packs;
  }

  @override
  Future<VoicePack?> read(String account, String version, String bookId) async =>
      _readPack(await _bookDir(account, version, bookId));

  @override
  Future<bool> has(String account, String version, String bookId, VoiceFile file) async {
    final saved = _voice(await _bookDir(account, version, bookId), file);
    if (!await saved.exists()) return false;
    // Files are renamed into place only after their checksum matched, so a whole file is a good one.
    return file.sizeBytes <= 0 || await saved.length() == file.sizeBytes;
  }

  @override
  Future<void> saveFile(String account, String version, String bookId, VoiceFile file, List<int> bytes) async {
    checkVoiceBytes(file, bytes);
    final dir = await _bookDir(account, version, bookId);
    final target = _voice(dir, file);
    final temp = File('${target.path}.part');
    try {
      if (!await dir.exists()) await dir.create(recursive: true);
      await temp.writeAsBytes(bytes, flush: true);
      await temp.rename(target.path);
    } on FileSystemException catch (e) {
      if (await temp.exists()) await temp.delete();
      if (isOutOfSpace(e)) throw const OfflineStorageFull();
      rethrow;
    }
  }

  @override
  Future<void> commit(String account, VoicePack pack) async {
    final dir = await _bookDir(account, pack.version, pack.bookId);
    if (!await dir.exists()) await dir.create(recursive: true);
    final target = _packFile(dir);
    final temp = File('${target.path}.part');
    try {
      await temp.writeAsString(jsonEncode(pack.toJson()), flush: true);
      await temp.rename(target.path);
    } on FileSystemException catch (e) {
      if (await temp.exists()) await temp.delete();
      if (isOutOfSpace(e)) throw const OfflineStorageFull();
      rethrow;
    }
    final keep = {for (final f in pack.files) '${safeFolderName(f.id)}.m4a'};
    await for (final entity in dir.list(followLinks: false)) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.last;
      if (name == 'pack.json') continue;
      if (!keep.contains(name)) await entity.delete();
    }
  }

  @override
  Future<String?> pathOf(String account, String version, String bookId, VoiceFile file) async {
    final saved = _voice(await _bookDir(account, version, bookId), file);
    return await saved.exists() ? saved.path : null;
  }

  @override
  Future<void> remove(String account, String version, String bookId) async {
    final dir = await _bookDir(account, version, bookId);
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}

VoicePackStorage createDeviceVoicePackStorage() => FileVoicePackStorage();
