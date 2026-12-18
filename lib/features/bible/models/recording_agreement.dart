/// What a reader agrees to before recording a verse (`GET /v1/voice-overs/agreement`). The wording
/// comes from the server, so it can change without an app release; a new wording has a new
/// [version], and the reader is asked again.
///
/// Only recordings by readers who accepted the current version go into offline voice downloads.
/// Recordings by readers who have not keep streaming as before.
class RecordingAgreement {
  const RecordingAgreement({
    required this.version,
    required this.title,
    required this.body,
    required this.accepted,
    this.draft = false,
    this.acceptedAt,
  });

  factory RecordingAgreement.fromJson(Map<String, dynamic> json) => RecordingAgreement(
    version: json['version'] as String,
    title: json['title'] as String? ?? '',
    body: [for (final line in json['body'] as List<dynamic>? ?? const []) line as String],
    accepted: json['accepted'] == true,
    draft: json['draft'] == true,
    acceptedAt: DateTime.tryParse(json['acceptedAt'] as String? ?? ''),
  );

  /// For a server that has no agreement route yet: nothing to agree to, so recording goes on.
  static const notRequired = RecordingAgreement(version: '', title: '', body: [], accepted: true);

  final String version;
  final String title;

  /// The agreement's paragraphs, shown in order.
  final List<String> body;

  /// Whether the signed-in reader accepted this version (and has not withdrawn it).
  final bool accepted;

  /// True while the server's wording is a placeholder pending legal review.
  final bool draft;
  final DateTime? acceptedAt;
}
