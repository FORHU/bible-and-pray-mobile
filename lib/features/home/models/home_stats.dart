/// The three counts behind Home's "Happening today" line.
///
/// The server works them out as aggregates over its own tables, so they do not depend on what
/// this device has loaded or on how a list happens to be paged. Each one is a plain total:
/// nothing here is derived on the phone.
class HomeStats {
  const HomeStats({required this.voices, required this.requests, required this.prayers});

  /// Every recording of a Bible verse that has not been removed, across all translations.
  final int voices;

  /// Prayer requests opened during the current calendar day in Manila, the hours the app's own
  /// day runs on.
  final int requests;

  /// Voice prayers people have given, across every request and round.
  final int prayers;

  /// Nothing counted yet: what Home shows before the first answer arrives.
  static const empty = HomeStats(voices: 0, requests: 0, prayers: 0);

  /// A missing or non-numeric field reads as zero rather than failing the whole line: a count
  /// the server has not started keeping should not take Home down with it.
  factory HomeStats.fromJson(Map<String, dynamic> json) => HomeStats(
    voices: _count(json['voicesTotal']),
    requests: _count(json['requestsToday']),
    prayers: _count(json['prayersTotal']),
  );

  static int _count(Object? value) {
    if (value is! num) return 0;
    final count = value.toInt();
    // A negative total is meaningless; treat it as nothing counted.
    return count < 0 ? 0 : count;
  }

  @override
  bool operator ==(Object other) =>
      other is HomeStats && other.voices == voices && other.requests == requests && other.prayers == prayers;

  @override
  int get hashCode => Object.hash(voices, requests, prayers);

  @override
  String toString() => 'HomeStats(voices: $voices, requests: $requests, prayers: $prayers)';
}
