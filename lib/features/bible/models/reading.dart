/// The one recording of a verse. First come, first served: a verse has a reading or it is open.
class Reading {
  const Reading({required this.readerId, required this.seconds});

  /// The reader's person id, or null when the reading is yours.
  final String? readerId;
  final int seconds;

  bool get isMine => readerId == null;
}
