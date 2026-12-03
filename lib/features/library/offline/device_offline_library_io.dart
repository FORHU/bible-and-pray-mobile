import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/offline_book.dart';
import 'offline_library.dart';

/// Downloaded books as JSON files in the app's support folder, with a small index so the list
/// does not read every verse.
class FileOfflineLibrary implements OfflineLibrary {
  FileOfflineLibrary({Future<Directory> Function()? root}) : _root = root ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _root;
  Directory? _dir;

  Future<Directory> _folder() async {
    final dir = _dir ??= Directory('${(await _root()).path}${Platform.pathSeparator}offline_books');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Version and book ids are API ids (letters, digits, dashes), safe as file names.
  Future<File> _file(String version, String bookId) async => File('${(await _folder()).path}${Platform.pathSeparator}${version}__$bookId.json');

  Future<File> _index() async => File('${(await _folder()).path}${Platform.pathSeparator}index.json');

  Future<List<OfflineBookInfo>> _readIndex() async {
    final file = await _index();
    if (!await file.exists()) return [];
    try {
      return [for (final e in jsonDecode(await file.readAsString()) as List<dynamic>) OfflineBookInfo.fromJson(e as Map<String, dynamic>)];
    } on FormatException {
      return [];
    }
  }

  Future<void> _writeIndex(List<OfflineBookInfo> infos) async {
    await (await _index()).writeAsString(jsonEncode([for (final i in infos) i.toJson()]), flush: true);
  }

  @override
  Future<List<OfflineBookInfo>> list() => _readIndex();

  @override
  Future<OfflineBook?> read(String version, String bookId) async {
    final file = await _file(version, bookId);
    if (!await file.exists()) return null;
    try {
      return OfflineBook.fromJson(jsonDecode(await file.readAsString()) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  @override
  Future<void> save(OfflineBook book) async {
    // The book first, then the index: a crash in between leaves an unlisted file, never a listed
    // book without its text.
    await (await _file(book.version, book.bookId)).writeAsString(jsonEncode(book.toJson()), flush: true);
    final infos = (await _readIndex())..removeWhere((i) => i.version == book.version && i.bookId == book.bookId);
    await _writeIndex([...infos, book.info]);
  }

  @override
  Future<void> remove(String version, String bookId) async {
    await _writeIndex((await _readIndex())..removeWhere((i) => i.version == version && i.bookId == bookId));
    final file = await _file(version, bookId);
    if (await file.exists()) await file.delete();
  }
}

OfflineLibrary createDeviceOfflineLibrary() => FileOfflineLibrary();
