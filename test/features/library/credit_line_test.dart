import 'package:biblenprayer/features/library/models/offline_book.dart';
import 'package:biblenprayer/features/library/models/voice_pack.dart';
import 'package:flutter_test/flutter_test.dart';

/// The credit line of a CC BY-SA translation goes with its offline files, so it is kept with the
/// saved text and voices and survives being saved and read back.
void main() {
  const name = 'Kitab al-Hayat';
  const attribution = 'Biblica, Inc. Licensed under CC BY-SA 4.0.';

  Map<String, dynamic> bundle({Map<String, dynamic> extra = const {}}) => {
    'format': 'biblenprayer.book.v1',
    'translation': {'id': 'arb-kehm', 'abbreviation': 'KEH', 'textDirection': 'rtl', ...extra},
    'book': {'id': 'ruth', 'name': 'Ruth'},
    'chapters': [
      {
        'chapter': 1,
        'verses': [
          {'verse': 1, 'text': 'Verse one.'},
        ],
      },
    ],
  };

  test('a downloaded book keeps its credit line through saving', () {
    final book = OfflineBook.fromBundle(bundle(extra: {'name': name, 'attribution': attribution}));
    expect(book.citation, '$name. $attribution');

    final saved = OfflineBook.fromJson(book.toJson());
    expect(saved.translationName, name);
    expect(saved.attribution, attribution);
    expect(saved.citation, '$name. $attribution');
  });

  test('a book saved before credit lines were kept has none', () {
    final book = OfflineBook.fromJson(OfflineBook.fromBundle(bundle()).toJson());
    expect(book.citation, isNull);
  });

  test('downloaded voices keep the credit line from their manifest', () {
    final manifest = VoiceManifest.fromJson({
      'format': 'biblenprayer.voices.v1',
      'translation': {'id': 'arb-kehm', 'name': name, 'abbreviation': 'KEH', 'attribution': attribution},
      'book': {'id': 'ruth', 'name': 'Ruth'},
      'revision': 'r1',
      'items': <dynamic>[],
    });
    expect(manifest.attribution, attribution);

    final pack = VoicePack.fromJson(VoicePack.fromManifest(manifest).toJson());
    expect(pack.translationName, name);
    expect(pack.citation, '$name. $attribution');
  });

  test('a credit line that already names the translation is shown as is', () {
    expect(creditLine(name, '$name. $attribution'), '$name. $attribution');
    expect(creditLine(name, null), isNull);
    expect(creditLine(null, attribution), attribution);
  });
}
