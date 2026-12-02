import '../../../app/services.dart';
import '../../../shared/people.dart';

/// Who read a recording, for labels and the simulated voice: "You" or one of the example people.
class Reader {
  const Reader({required this.name, required this.city, required this.church, required this.voice});

  /// [readerId] null means the recording is yours.
  factory Reader.of(String? readerId) {
    if (readerId == null) {
      final user = services.session.user;
      return Reader(name: 'You', city: user.city, church: user.church, voice: 0);
    }
    final person = personById(readerId);
    return Reader(name: person.name, city: person.city, church: person.church, voice: mockPeople.indexOf(person));
  }

  final String name;
  final String city;
  final String church;

  /// Which stand-in voice plays it.
  final int voice;
}
