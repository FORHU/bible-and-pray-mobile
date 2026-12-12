import 'reading.dart';
import 'verse.dart';

/// One community voice-over, with the verse it belongs to and when it was recorded — for the Home
/// feed's Voices tab. [Reading] alone carries neither a verse reference nor a time.
class RecentReading {
  const RecentReading({
    required this.verse,
    required this.reading,
    required this.occurredAt,
  });

  final Verse verse;
  final Reading reading;
  final DateTime occurredAt;
}
