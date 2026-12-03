import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/read_chapters.dart';

/// Where the chapters you marked read are remembered on this device, per account, so they show
/// offline and marks made offline are sent later.
abstract interface class ReadChaptersJournal {
  Future<ReadChaptersSnapshot?> read(String account);

  Future<void> write(String account, ReadChaptersSnapshot snapshot);
}

class MemoryReadChaptersJournal implements ReadChaptersJournal {
  final _saved = <String, ReadChaptersSnapshot>{};

  @override
  Future<ReadChaptersSnapshot?> read(String account) async => _saved[account];

  @override
  Future<void> write(String account, ReadChaptersSnapshot snapshot) async => _saved[account] = snapshot;
}

/// On the device (shared preferences: user defaults, Android preferences, browser storage).
class DeviceReadChaptersJournal implements ReadChaptersJournal {
  static String _key(String account) => 'bible.readChapters.$account';

  @override
  Future<ReadChaptersSnapshot?> read(String account) async {
    final raw = (await SharedPreferences.getInstance()).getString(_key(account));
    if (raw == null) return null;
    try {
      return ReadChaptersSnapshot.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  @override
  Future<void> write(String account, ReadChaptersSnapshot snapshot) async =>
      (await SharedPreferences.getInstance()).setString(_key(account), jsonEncode(snapshot.toJson()));
}
