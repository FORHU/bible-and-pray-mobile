/// Where a voice-over stands with moderation. Reported recordings stay up until a moderator
/// decides; only `removed` takes one down.
enum VoiceOverStatus {
  active,
  flagged,
  underReview,
  approved,
  removed;

  static VoiceOverStatus parse(String? value) => switch (value) {
    'flagged' => flagged,
    'under_review' => underReview,
    'approved' => approved,
    'removed' => removed,
    _ => active,
  };

  /// Waiting for a moderator.
  bool get awaitingReview => this == flagged || this == underReview;
}

/// The one community voice-over of a verse. First come, first served: a verse has one or is open.
class Reading {
  const Reading({
    required this.id,
    required this.readerName,
    required this.seconds,
    this.readerId,
    this.audioUrl,
    this.localPath,
    this.requiresAuthentication = false,
    this.status = VoiceOverStatus.active,
    this.mine = false,
    this.reportedByMe = false,
  });

  /// A voice-over from the API. [resolve] turns its relative `audioUrl` into an absolute one.
  factory Reading.fromJson(
    Map<String, dynamic> json, {
    String Function(String path)? resolve,
    bool Function(String url)? isAuthenticatedAudioUrl,
  }) {
    final contributor =
        json['contributor'] as Map<String, dynamic>? ?? const {};
    final rawUrl = json['audioUrl'] as String?;
    final url = rawUrl == null ? null : (resolve?.call(rawUrl) ?? rawUrl);
    return Reading(
      id: json['id'] as String,
      readerName: contributor['name'] as String? ?? 'A reader',
      readerId: contributor['id'] as String?,
      seconds: ((json['durationMs'] as int? ?? 0) / 1000).round(),
      audioUrl: url,
      requiresAuthentication:
          url != null && (isAuthenticatedAudioUrl?.call(url) ?? true),
      status: VoiceOverStatus.parse(json['status'] as String?),
      mine: json['mine'] as bool? ?? false,
      reportedByMe: json['reportedByMe'] as bool? ?? false,
    );
  }

  final String id;

  /// The contributor's display name. Never their email.
  final String readerName;

  /// The contributor's id (an example person's id in the mock data).
  final String? readerId;
  final int seconds;

  /// Where to stream it; null for the example recordings, which are simulated.
  final String? audioUrl;

  /// The same recording saved on this device (a downloaded voice pack). Plays instead of
  /// [audioUrl] when set, so it works offline and uses no data.
  final String? localPath;

  /// Whether the audio URL is served by the authenticated API rather than a public signed URL.
  final bool requiresAuthentication;
  final VoiceOverStatus status;

  /// Recorded by the signed-in reader.
  final bool mine;

  /// The signed-in reader already reported it (once per voice-over).
  final bool reportedByMe;

  bool get isMine => mine;

  Reading copyWith({bool? reportedByMe, VoiceOverStatus? status, String? localPath}) => Reading(
    id: id,
    readerName: readerName,
    readerId: readerId,
    seconds: seconds,
    audioUrl: audioUrl,
    localPath: localPath ?? this.localPath,
    requiresAuthentication: requiresAuthentication,
    status: status ?? this.status,
    mine: mine,
    reportedByMe: reportedByMe ?? this.reportedByMe,
  );
}

/// One of your voice-overs, for "one per book" and your level.
class MyVoiceOver {
  const MyVoiceOver({
    required this.bookId,
    required this.version,
    required this.chapter,
    required this.verse,
    this.status = VoiceOverStatus.active,
  });

  factory MyVoiceOver.fromJson(Map<String, dynamic> json) => MyVoiceOver(
    bookId: json['book'] as String,
    version: json['version'] as String,
    chapter: json['chapter'] as int,
    verse: json['verse'] as int,
    status: VoiceOverStatus.parse(json['status'] as String?),
  );

  final String bookId;
  final String version;
  final int chapter;
  final int verse;
  final VoiceOverStatus status;

  /// Still holds its verse and its book (not removed by a moderator).
  bool get isLive => status != VoiceOverStatus.removed;
}
