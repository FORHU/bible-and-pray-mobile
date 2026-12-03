import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:biblenprayer/shared/bidi.dart';
import 'package:flutter_test/flutter_test.dart';

final _start = String.fromCharCode(0x2068);
final _end = String.fromCharCode(0x2069);

void main() {
  test('a right-to-left name is isolated so what follows it keeps its place', () {
    expect(isolateDirection('التكوين'), [_start, 'التكوين', _end].join());
    expect(isolateDirection('پەیدابوون'), [_start, 'پەیدابوون', _end].join());
  });

  test('left-to-right names are left as they are', () {
    expect(isolateDirection('Genesis'), 'Genesis');
    expect(isolateDirection('1. Mose'), '1. Mose');
    expect(isolateDirection('Ʋɔnudrɔ̃lawo'), 'Ʋɔnudrɔ̃lawo');
  });

  test('an Arabic reference reads book, then chapter and verse, inside an English sentence', () {
    const arabic = Verse(book: 'التكوين', bookId: 'genesis', chapter: 1, number: 1, text: '');
    const english = Verse(book: 'Psalms', bookId: 'psalms', chapter: 23, number: 1, text: '');
    expect(arabic.reference, [_start, 'التكوين', _end, ' 1:1'].join());
    expect(english.reference, 'Psalms 23:1');
  });
}
