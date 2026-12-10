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
        name: displayName == null || displayName.isEmpty ? _you(services.locale.language.code) : displayName,
        place: user.city,
        church: user.church,
        voice: 0,
      );
    }
    return Reader.named(reading.readerName, readerId: reading.readerId);
  }

  /// "You", in the interface language. [Reader] has no [BuildContext] to read [AppLocalizations]
  /// from, so this one short, stable word is kept in step with the ARB catalogs by hand instead.
  static String _you(String localeCode) => switch (localeCode) {
    'ko' => '나',
    'es' => 'Tú',
    'tl' => 'Ikaw',
    'ja' => 'あなた',
    _ => 'You',
  };

  /// "Community reader", for the same reason as [_you].
  static String _communityReader(String localeCode) => switch (localeCode) {
    'ko' => '커뮤니티 낭독자',
    'es' => 'Lector de la comunidad',
    'tl' => 'Mambabasa ng komunidad',
    'ja' => 'コミュニティの読み手',
    _ => 'Community reader',
  };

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
  String get detail => church ?? place ?? _communityReader(services.locale.language.code);
}

/// "Read by {name}", for a [PlaybackItem] subtitle. Built where there is no [BuildContext] (audio
/// items are constructed ahead of any widget needing one), so kept in step with the ARB catalogs
/// by hand instead, for the same reason as [Reader._you].
String readByName(String name) => switch (services.locale.language.code) {
  'ko' => '$name의 낭독',
  'es' => 'Leído por $name',
  'tl' => 'Binasa ni $name',
  'ja' => '$nameの朗読',
  _ => 'Read by $name',
};
