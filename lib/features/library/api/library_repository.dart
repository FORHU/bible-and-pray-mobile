import '../models/offline_book.dart';
import '../models/voice_pack.dart';

/// Offline books and voices. Downloads are free for every signed-in reader; nothing is bought.
abstract interface class LibraryRepository {
  /// The whole book in [version]. Throws `Unauthorized` when no one is signed in.
  Future<OfflineBook> download(String bookId, String version, {void Function(double progress)? onProgress});

  /// The voices of [bookId] in [version] that can be kept for offline listening. Null when [etag]
  /// (from an earlier answer) still matches: nothing changed. Throws `Conflict`
  /// (`offline_voices_unavailable`) when the translation's voices cannot be downloaded yet.
  Future<VoiceManifest?> fetchVoiceManifest(String bookId, String version, {String? etag});

  /// The bytes of one voice file from a manifest.
  Future<List<int>> downloadVoice(VoiceFile file);
}
