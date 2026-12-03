import 'reading.dart';

/// What a listener can say is wrong with a voice-over. Accent, age and pronunciation never are.
enum ReportReason {
  profanity('profanity', 'Profanity or offensive language'),
  unclear('unclear', 'Unintelligible or unclear recording'),
  wrongVerse('wrong_verse', 'Incorrect verse reading'),
  inappropriate('inappropriate', 'Inappropriate or abusive content'),
  other('other', 'Other');

  const ReportReason(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ReportReason? parse(String value) {
    for (final r in values) {
      if (r.apiValue == value) return r;
    }
    return null;
  }
}

/// After a report: how many listeners have reported it, and whether it went to the moderators.
class ReportOutcome {
  const ReportOutcome({required this.reportCount, required this.status});

  final int reportCount;
  final VoiceOverStatus status;
}

/// What a moderator decides about a reported voice-over.
enum ModerationAction {
  review('review'),
  approve('approve'),
  remove('remove');

  const ModerationAction(this.apiValue);

  final String apiValue;
}

/// A voice-over in the moderation queue. Nothing is hidden until a moderator removes it.
class ReportedRecording {
  const ReportedRecording({
    required this.id,
    required this.reference,
    required this.readerName,
    required this.reasons,
    required this.status,
    this.readerId,
    this.notes = const [],
    this.audioUrl,
    this.bookId,
    this.chapter,
    this.verse,
  });

  factory ReportedRecording.fromJson(Map<String, dynamic> json, {String Function(String path)? resolve}) {
    final reasons = <ReportReason, int>{};
    (json['reasons'] as Map<String, dynamic>? ?? const {}).forEach((key, value) {
      final reason = ReportReason.parse(key);
      if (reason != null) reasons[reason] = value as int;
    });
    final contributor = json['contributor'] as Map<String, dynamic>? ?? const {};
    final url = json['audioUrl'] as String?;
    return ReportedRecording(
      id: json['id'] as String,
      reference: json['reference'] as String,
      readerName: contributor['name'] as String? ?? 'A reader',
      readerId: contributor['id'] as String?,
      reasons: reasons,
      status: VoiceOverStatus.parse(json['status'] as String?),
      notes: [for (final n in json['notes'] as List<dynamic>? ?? const []) n as String],
      audioUrl: url == null ? null : (resolve?.call(url) ?? url),
      bookId: json['book'] as String?,
      chapter: json['chapter'] as int?,
      verse: json['verse'] as int?,
    );
  }

  final String id;

  /// "Genesis 1:7".
  final String reference;
  final String readerName;
  final String? readerId;

  /// How many reports gave each reason.
  final Map<ReportReason, int> reasons;
  final VoiceOverStatus status;

  /// What listeners wrote with "Other".
  final List<String> notes;
  final String? audioUrl;
  final String? bookId;
  final int? chapter;
  final int? verse;

  int get reports => reasons.values.fold(0, (a, b) => a + b);

  /// Still waiting for a decision.
  bool get isOpen => status.awaitingReview;

  ReportedRecording copyWith({VoiceOverStatus? status}) => ReportedRecording(
    id: id,
    reference: reference,
    readerName: readerName,
    readerId: readerId,
    reasons: reasons,
    status: status ?? this.status,
    notes: notes,
    audioUrl: audioUrl,
    bookId: bookId,
    chapter: chapter,
    verse: verse,
  );
}

class ReportQueue {
  const ReportQueue({required this.items, required this.awaitingReview, required this.totalReports, required this.removedThisWeek});

  final List<ReportedRecording> items;
  final int awaitingReview;
  final int totalReports;
  final int removedThisWeek;
}
