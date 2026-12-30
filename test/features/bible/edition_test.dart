import 'dart:ui' show Locale, TextDirection;

import 'package:biblenprayer/features/bible/models/edition.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _row([Map<String, dynamic> extra = const {}]) => {
  'id': 'arb-kehm',
  'name': 'Ketab El Hayat (New Arabic Version)',
  'abbreviation': 'KEHM',
  'language': 'العربية',
  'languageCode': 'ar',
  'attribution': '© 1988, 1997, 2012 Biblica, Inc.',
  ...extra,
};

void main() {
  test('KRV catalogue metadata and attribution are retained verbatim', () {
    const attribution =
        'Korean Revised Version (개역한글판), Korean Bible Society, 1961.';
    final edition = Edition.fromJson({
      'id': 'kor-korean',
      'name': 'Korean Revised Version (개역한글판)',
      'abbreviation': 'KRV',
      'language': '한국어',
      'languageCode': 'ko',
      'textDirection': 'ltr',
      'attribution': attribution,
    });

    expect(edition.id, 'kor-korean');
    expect(edition.language, '한국어');
    expect(edition.languageCode, 'ko');
    expect(edition.textDirection, TextDirection.ltr);
    expect(edition.attribution, attribution);
    expect(edition.citation, attribution);
  });

  test('an edition reads which way its text runs from the API', () {
    expect(
      Edition.fromJson(_row({'textDirection': 'rtl'})).textDirection,
      TextDirection.rtl,
    );
    expect(
      Edition.fromJson(_row({'textDirection': 'ltr'})).textDirection,
      TextDirection.ltr,
    );
  });

  test('an API that does not say means left to right', () {
    expect(Edition.fromJson(_row()).textDirection, TextDirection.ltr);
  });

  test('counting a new voice keeps the direction', () {
    expect(
      Edition.fromJson(_row({'textDirection': 'rtl'}))
          .withVoiced(5)
          .textDirection,
      TextDirection.rtl,
    );
  });

  group('a draft', () {
    final en = lookupAppLocalizations(const Locale('en'));
    final ko = lookupAppLocalizations(const Locale('ko'));

    Edition edition(String abbreviation, String attribution) => Edition.fromJson(
      _row({'name': 'Bible: $abbreviation', 'abbreviation': abbreviation, 'language': '한국어', 'attribution': attribution}),
    );

    test('is marked wherever it is named, in the interface language', () {
      final oat = edition('OAT', 'Draft — not yet human-approved. Open AI Translation (ko-oat).');
      expect(oat.isDraft, isTrue);
      expect(oat.shortName(en), 'OAT · Draft');
      expect(oat.label(en), '한국어 · OAT · Draft');
      expect(oat.fullName(en), 'Bible: OAT · Draft');
      expect(oat.shortName(ko), 'OAT · 초안');
    });

    test('loses the mark once the API stops calling it one', () {
      expect(edition('OAT', 'Open AI Translation (ko-oat).').shortName(en), 'OAT');
    });

    test('already named one is not marked twice', () {
      expect(edition('TL-DRAFT', 'Draft. Translated by AI.').shortName(en), 'TL-DRAFT');
    });

    test('published translations are not marked, even with some chapters unreviewed', () {
      final krv = edition('KRV', 'Korean Revised Version (개역한글판). Some chapters show our own new translation, not yet reviewed.');
      expect(krv.isDraft, isFalse);
      expect(krv.label(en), '한국어 · KRV');
    });
  });
}
