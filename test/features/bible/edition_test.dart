import 'dart:ui' show TextDirection;

import 'package:biblenprayer/features/bible/models/edition.dart';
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
}
