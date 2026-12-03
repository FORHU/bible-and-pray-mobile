import 'package:biblenprayer/features/bible/components/verse_row.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _text = 'فِي الْبَدْءِ خَلَقَ اللهُ السَّمَاوَاتِ وَالأَرْضَ،';

Widget _row({TextDirection? direction}) => MaterialApp(
  home: Scaffold(
    body: direction == null
        ? VerseRow(
            verse: const Verse(book: 'التكوين', bookId: 'genesis', chapter: 1, number: 1, text: _text),
            tag: 'Open, waiting for a voice',
            voice: VerseVoice.open,
            playing: false,
            onTap: () {},
          )
        : VerseRow(
            verse: const Verse(book: 'التكوين', bookId: 'genesis', chapter: 1, number: 1, text: _text),
            tag: 'Open, waiting for a voice',
            voice: VerseVoice.open,
            playing: false,
            onTap: () {},
            textDirection: direction,
          ),
  ),
);

void main() {
  testWidgets('a right-to-left verse has its number on the right and keeps the English tag readable', (tester) async {
    await tester.pumpWidget(_row(direction: TextDirection.rtl));

    expect(tester.getCenter(find.text('1')).dx, greaterThan(tester.getCenter(find.text(_text)).dx));
    expect(Directionality.of(tester.element(find.byKey(const Key('verse-1')))), TextDirection.rtl);
    expect(tester.widget<Text>(find.text('Open, waiting for a voice')).textDirection, TextDirection.ltr);
  });

  testWidgets('a verse runs left to right unless told otherwise', (tester) async {
    await tester.pumpWidget(_row());

    expect(tester.getCenter(find.text('1')).dx, lessThan(tester.getCenter(find.text(_text)).dx));
  });
}
