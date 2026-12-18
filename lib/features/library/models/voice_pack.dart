import 'offline_book.dart' show creditLine;

/// One reader's voice for one verse, compressed for listening offline.
class VoiceFile {
  const VoiceFile({
    required this.id,
    required this.chapter,
    required this.verse,
    required this.durationMs,
    required this.sizeBytes,
    required this.sha256,
    required this.contributorName,
    required this.audioUrl,
    this.mimeType = 'audio/mp4',
  });

  factory VoiceFile.fromJson(Map<String, dynamic> json) => VoiceFile(
    id: json['id'] as String,
    chapter: json['chapter'] as int,
    verse: json['verse'] as int,
    durationMs: json['durationMs'] as int? ?? 0,
    sizeBytes: json['sizeBytes'] as int? ?? 0,
    sha256: json['sha256'] as String,
    mimeType: json['mimeType'] as String? ?? 'audio/mp4',
    contributorName: json['contributorName'] as String? ?? 'A reader',
    audioUrl: json['audioUrl'] as String,
  );

  /// The voice-over's id: the same id the chapter's voices have online.
  final String id;
  final int chapter;
  final int verse;
  final int durationMs;
  final int sizeBytes;

  /// Lower-case hex SHA-256 of the file, checked after every download.
  final String sha256;
  final String mimeType;

  /// The reader's display name, never their email.
  final String contributorName;

  /// Where to fetch it: `/v1/voice-overs/:id/audio?variant=offline` (a public route that sends the
  /// file or redirects to storage).
  final String audioUrl;

  Map<String, dynamic> toJson() => {
    'id': id,
    'chapter': chapter,
    'verse': verse,
    'durationMs': durationMs,
    'sizeBytes': sizeBytes,
    'sha256': sha256,
    'mimeType': mimeType,
    'contributorName': contributorName,
    'audioUrl': audioUrl,
  };
}

/// `GET /v1/store/books/:bookId/voices?version=…` (`format: biblenprayer.voices.v1`): every voice
/// of a book that can be downloaded, and how many more are still being prepared.
class VoiceManifest {
  const VoiceManifest({
    required this.version,
    required this.bookId,
    required this.bookName,
    required this.revision,
    required this.files,
    this.etag,
    this.pending = 0,
    this.translationName,
    this.attribution,
  });

  factory VoiceManifest.fromJson(Map<String, dynamic> json, {String? etag}) {
    final translation = json['translation'] as Map<String, dynamic>;
    final book = json['book'] as Map<String, dynamic>;
    return VoiceManifest(
      version: translation['id'] as String,
      bookId: book['id'] as String,
      bookName: book['name'] as String? ?? book['id'] as String,
      revision: json['revision'] as String,
      etag: etag,
      pending: json['pending'] as int? ?? 0,
      translationName: translation['name'] as String?,
      attribution: translation['attribution'] as String?,
      files: [for (final item in json['items'] as List<dynamic>) VoiceFile.fromJson(item as Map<String, dynamic>)],
    );
  }

  final String version;
  final String bookId;
  final String bookName;

  /// Changes whenever a voice is added, removed or replaced.
  final String revision;

  /// The response's ETag, sent back as `If-None-Match` to ask whether anything changed.
  final String? etag;

  /// Voices whose offline copy the server has not made yet.
  final int pending;
  final List<VoiceFile> files;

  /// The translation's name and credit line, kept with the saved voices.
  final String? translationName;
  final String? attribution;

  int get totalBytes => files.fold(0, (sum, f) => sum + f.sizeBytes);
}

/// The voices of one book in one translation, saved on this device for one account. Written only
/// once every file in it is saved and checked, so a listed pack always plays.
class VoicePack {
  const VoicePack({
    required this.version,
    required this.bookId,
    required this.bookName,
    required this.revision,
    required this.files,
    required this.savedAt,
    this.etag,
    this.translationName,
    this.attribution,
  });

  factory VoicePack.fromManifest(VoiceManifest manifest, {DateTime? at}) => VoicePack(
    version: manifest.version,
    bookId: manifest.bookId,
    bookName: manifest.bookName,
    revision: manifest.revision,
    etag: manifest.etag,
    files: manifest.files,
    savedAt: at ?? DateTime.now(),
    translationName: manifest.translationName,
    attribution: manifest.attribution,
  );

  factory VoicePack.fromJson(Map<String, dynamic> json) => VoicePack(
    version: json['version'] as String,
    bookId: json['bookId'] as String,
    bookName: json['bookName'] as String? ?? json['bookId'] as String,
    revision: json['revision'] as String,
    etag: json['etag'] as String?,
    files: [for (final item in json['files'] as List<dynamic>) VoiceFile.fromJson(item as Map<String, dynamic>)],
    savedAt: DateTime.tryParse(json['savedAt'] as String? ?? '') ?? DateTime.now(),
    translationName: json['translationName'] as String?,
    attribution: json['attribution'] as String?,
  );

  final String version;
  final String bookId;
  final String bookName;
  final String revision;
  final String? etag;
  final List<VoiceFile> files;
  final DateTime savedAt;

  /// The translation's name and credit line (a CC BY-SA translation's licence asks for it to be
  /// shown with the files). Missing on packs saved before the app kept them.
  final String? translationName;
  final String? attribution;

  String? get citation => creditLine(translationName, attribution);

  int get totalBytes => files.fold(0, (sum, f) => sum + f.sizeBytes);

  /// The voices of one chapter, by verse.
  Map<int, VoiceFile> chapter(int number) => {
    for (final f in files)
      if (f.chapter == number) f.verse: f,
  };

  Map<String, dynamic> toJson() => {
    'format': 'biblenprayer.voicepack.v1',
    'version': version,
    'bookId': bookId,
    'bookName': bookName,
    'revision': revision,
    'etag': etag,
    'files': [for (final f in files) f.toJson()],
    'savedAt': savedAt.toIso8601String(),
    if (translationName != null) 'translationName': translationName,
    if (attribution != null) 'attribution': attribution,
  };
}
