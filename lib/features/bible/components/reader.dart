import '../../../app/services.dart';
import '../../../shared/people.dart';
import '../models/reading.dart';

/// Who read a recording, for labels and the stand-in voice: "You", an example person, or a
/// community reader known only by display name.
class Reader {
  const Reader({
    required this.name,
    required this.voice,
    this.place,
    this.church,
  });

  factory Reader.of(Reading reading) {
    if (reading.mine) {
      final user = services.session.user;
      final displayName = services.session.account?.displayName?.trim();
      return Reader(
        name: displayName == null || displayName.isEmpty ? 'You' : displayName,
        place: user.city,
        church: user.church,
        voice: 0,
      );
    }
    return Reader.named(reading.readerName, readerId: reading.readerId);
  }

  /// [readerId] of an example person adds their city and church.
  factory Reader.named(String name, {String? readerId}) {
    for (var i = 0; i < mockPeople.length; i++) {
      final person = mockPeople[i];
      if (person.id == readerId) {
        return Reader(
          name: person.name,
          place: person.city,
          church: person.church,
          voice: i,
        );
      }
    }
    return Reader(name: name, voice: name.hashCode.abs() % mockPeople.length);
  }

  final String name;
  final String? place;
  final String? church;

  /// Which stand-in voice plays an example recording.
  final int voice;

  /// "Maria Santos · Davao", or just the name.
  String get label => place == null ? name : '$name · $place';

  /// A second line: their church, else their city, else what they are.
  String get detail => church ?? place ?? 'Community reader';
}
