/// What a listener can say is wrong with a recording. Accent, age and pronunciation never are.
abstract final class ReportReasons {
  static const all = ['Not the Bible verse', 'Cursing or insults', 'Sexual content', 'Politics or ads', 'Other'];
}

enum ReportStatus { open, kept, removed }

/// A recording listeners reported, waiting for an admin. Nothing is hidden until the admin decides.
class ReportedRecording {
  const ReportedRecording({
    required this.id,
    required this.reference,
    required this.readerId,
    required this.reasons,
    this.verse,
    this.status = ReportStatus.open,
  });

  final String id;

  /// "Genesis 1:7".
  final String reference;

  /// The verse number in Genesis 1 (the chapter in the mock data), or null for other books.
  final int? verse;

  /// Who read it, or null when the recording is yours.
  final String? readerId;

  /// How many reports gave each reason.
  final Map<String, int> reasons;
  final ReportStatus status;

  int get reports => reasons.values.fold(0, (a, b) => a + b);
  bool get isOpen => status == ReportStatus.open;

  ReportedRecording copyWith({Map<String, int>? reasons, ReportStatus? status}) => ReportedRecording(
    id: id,
    reference: reference,
    verse: verse,
    readerId: readerId,
    reasons: reasons ?? this.reasons,
    status: status ?? this.status,
  );
}

class ReportQueue {
  const ReportQueue({required this.items, required this.removedThisWeek});

  final List<ReportedRecording> items;
  final int removedThisWeek;
}
