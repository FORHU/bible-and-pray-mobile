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
  test('an edition reads which way its text runs from the API', () {
    expect(Edition.fromJson(_row({'textDirection': 'rtl'})).textDirection, TextDirection.rtl);
    expect(Edition.fromJson(_row({'textDirection': 'ltr'})).textDirection, TextDirection.ltr);
  });

  test('an API that does not say means left to right', () {
    expect(Edition.fromJson(_row()).textDirection, TextDirection.ltr);
  });

  test('counting a new voice keeps the direction', () {
    expect(Edition.fromJson(_row({'textDirection': 'rtl'})).withVoiced(5).textDirection, TextDirection.rtl);
  });
}
