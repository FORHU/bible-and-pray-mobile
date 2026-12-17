import '../../../app/api/api_client.dart';
import '../models/offline_book.dart';
import '../models/voice_pack.dart';
import 'library_repository.dart';

export 'library_repository.dart';

/// The offline download routes (`/v1/store/books/*`) on bible-and-pray-api.
class ApiLibraryRepository implements LibraryRepository {
  ApiLibraryRepository(this._client);

  final ApiClient _client;

  static Map<String, dynamic> _map(Object? value) => value as Map<String, dynamic>;

  @override
  Future<OfflineBook> download(String bookId, String version, {void Function(double progress)? onProgress}) async {
    final body = await _client.download(
      '/v1/store/books/${Uri.encodeComponent(bookId)}/download?version=${Uri.encodeQueryComponent(version)}',
      auth: true,
      onProgress: onProgress,
    );
    return OfflineBook.fromBundle(_map(body));
  }

  @override
  Future<VoiceManifest?> fetchVoiceManifest(String bookId, String version, {String? etag}) async {
    final answer = await _client.getIfChanged(
      '/v1/store/books/${Uri.encodeComponent(bookId)}/voices?version=${Uri.encodeQueryComponent(version)}',
      etag: etag,
      auth: true,
    );
    if (answer == null) return null;
    return VoiceManifest.fromJson(_map(answer.body), etag: answer.etag);
  }

  /// A public route: it sends the file or redirects to storage, which the HTTP client follows.
  @override
  Future<List<int>> downloadVoice(VoiceFile file) async =>
      (await _client.getBytesFromUrl(_client.resolve(file.audioUrl), limit: const Duration(minutes: 2))).bytes;
}
