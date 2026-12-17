import '../models/voice_pack.dart';
import 'voice_pack_storage.dart';

/// The browser cannot hold a book's voices (browsers cap storage at a few MB), so the web app
/// offers no offline voices and keeps streaming them.
class UnsupportedVoicePackStorage implements VoicePackStorage {
  @override
  bool get supported => false;

  @override
  Future<List<VoicePack>> list(String account) async => const [];

  @override
  Future<VoicePack?> read(String account, String version, String bookId) async => null;

  @override
  Future<bool> has(String account, String version, String bookId, VoiceFile file) async => false;

  @override
  Future<void> saveFile(String account, String version, String bookId, VoiceFile file, List<int> bytes) =>
      throw UnsupportedError('Offline voices are not kept in the browser.');

  @override
  Future<void> commit(String account, VoicePack pack) => throw UnsupportedError('Offline voices are not kept in the browser.');

  @override
  Future<String?> pathOf(String account, String version, String bookId, VoiceFile file) async => null;

  @override
  Future<void> remove(String account, String version, String bookId) async {}
}

VoicePackStorage createDeviceVoicePackStorage() => UnsupportedVoicePackStorage();
