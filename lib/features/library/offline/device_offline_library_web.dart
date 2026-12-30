import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/offline_book.dart';
import 'offline_library.dart';

/// Downloaded books in the browser's storage (a few books fit; browsers cap it at a few MB).
class PrefsOfflineLibrary implements OfflineLibrary {
  static const _indexKey = 'offline_books.index';
  static String _bookKey(String version, String bookId) => 'offline_books.$version.$bookId';

  Future<List<OfflineBookInfo>> _readIndex(SharedPreferences prefs) async {
    final raw = prefs.getString(_indexKey);
    if (raw == null) return [];
    final index = await readOfflineIndex(raw, read);
    if (index.completed) await prefs.setString(_indexKey, jsonEncode([for (final i in index.infos) i.toJson()]));
    return index.infos;
  }

  @override
  Future<List<OfflineBookInfo>> list() async => _readIndex(await SharedPreferences.getInstance());

  @override
  Future<OfflineBook?> read(String version, String bookId) async {
    final raw = (await SharedPreferences.getInstance()).getString(_bookKey(version, bookId));
    return raw == null ? null : OfflineBook.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> save(OfflineBook book) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bookKey(book.version, book.bookId), jsonEncode(book.toJson()));
    final infos = (await _readIndex(prefs))..removeWhere((i) => i.version == book.version && i.bookId == book.bookId);
    await prefs.setString(_indexKey, jsonEncode([for (final i in [...infos, book.info]) i.toJson()]));
  }

  @override
  Future<void> remove(String version, String bookId) async {
    final prefs = await SharedPreferences.getInstance();
    final infos = (await _readIndex(prefs))..removeWhere((i) => i.version == version && i.bookId == bookId);
    await prefs.setString(_indexKey, jsonEncode([for (final i in infos) i.toJson()]));
    await prefs.remove(_bookKey(version, bookId));
  }
}

/// The browser keeps one shared list; [account] is used on phones only.
OfflineLibrary createDeviceOfflineLibrary({String? Function()? account}) => PrefsOfflineLibrary();
