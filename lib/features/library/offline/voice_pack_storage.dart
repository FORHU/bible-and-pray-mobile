import '../../../shared/sha256.dart';
import '../models/voice_pack.dart';

export 'offline_library.dart' show OfflineStorageFull;

/// A downloaded voice file was not the file the server listed (cut short or changed on the way).
/// It is not saved; downloading it again usually works.
class VoiceFileMismatch implements Exception {
  const VoiceFileMismatch(this.id);

  final String id;

  @override
  String toString() => 'VoiceFileMismatch: voice $id did not match its checksum';
}

/// Throws [VoiceFileMismatch] unless [bytes] are exactly [file] as the server listed it.
void checkVoiceBytes(VoiceFile file, List<int> bytes) {
  if (sha256Hex(bytes) != file.sha256.toLowerCase()) throw VoiceFileMismatch(file.id);
}

/// Voice packs on this device, kept apart for each account: another account signing in on the
/// same phone does not see (or play) yours.
abstract interface class VoicePackStorage {
  /// False where voices cannot be kept for offline listening (the web).
  bool get supported;

  /// Every complete pack of [account].
  Future<List<VoicePack>> list(String account);

  Future<VoicePack?> read(String account, String version, String bookId);

  /// Whether [file] is already saved whole, for example by a download that was stopped. Those
  /// files are not downloaded again.
  Future<bool> has(String account, String version, String bookId, VoiceFile file);

  /// Checks [bytes] against the file's checksum and saves them, never leaving half a file behind.
  /// Throws [VoiceFileMismatch], or `OfflineStorageFull` when the device is full.
  Future<void> saveFile(String account, String version, String bookId, VoiceFile file, List<int> bytes);

  /// Lists [pack], once all its files are saved, and deletes saved files it no longer has (a voice
  /// a moderator removed, or one a reader replaced).
  Future<void> commit(String account, VoicePack pack);

  /// Where [file] is on the device, for the player. Null where files are kept in memory.
  Future<String?> pathOf(String account, String version, String bookId, VoiceFile file);

  /// Deletes the pack and every file of it, finished or not.
  Future<void> remove(String account, String version, String bookId);
}

/// Keeps voice packs in memory: tests and example data.
class MemoryVoicePackStorage implements VoicePackStorage {
  final _files = <String, List<int>>{};
  final _packs = <String, VoicePack>{};

  static String _book(String account, String version, String bookId) => '$account/$version/$bookId';

  /// Files saved, by `account/version/book/id` (for tests).
  Map<String, List<int>> get files => Map.unmodifiable(_files);

  @override
  bool get supported => true;

  @override
  Future<List<VoicePack>> list(String account) async => [
    for (final MapEntry(:key, :value) in _packs.entries)
      if (key.startsWith('$account/')) value,
  ];

  @override
  Future<VoicePack?> read(String account, String version, String bookId) async => _packs[_book(account, version, bookId)];

  @override
  Future<bool> has(String account, String version, String bookId, VoiceFile file) async =>
      _files.containsKey('${_book(account, version, bookId)}/${file.id}');

  @override
  Future<void> saveFile(String account, String version, String bookId, VoiceFile file, List<int> bytes) async {
    checkVoiceBytes(file, bytes);
    _files['${_book(account, version, bookId)}/${file.id}'] = List.unmodifiable(bytes);
  }

  @override
  Future<void> commit(String account, VoicePack pack) async {
    final prefix = '${_book(account, pack.version, pack.bookId)}/';
    final keep = {for (final f in pack.files) '$prefix${f.id}'};
    _files.removeWhere((key, _) => key.startsWith(prefix) && !keep.contains(key));
    _packs[_book(account, pack.version, pack.bookId)] = pack;
  }

  @override
  Future<String?> pathOf(String account, String version, String bookId, VoiceFile file) async => null;

  @override
  Future<void> remove(String account, String version, String bookId) async {
    final prefix = '${_book(account, version, bookId)}/';
    _files.removeWhere((key, _) => key.startsWith(prefix));
    _packs.remove(_book(account, version, bookId));
  }
}
