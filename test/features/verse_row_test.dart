import 'package:biblenprayer/app/theme/app_colors.dart';
import 'package:biblenprayer/features/bible/components/verse_row.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _verse = Verse(book: 'Genesis', bookId: 'genesis', chapter: 1, number: 1, text: 'In the beginning...');

Future<void> _pump(WidgetTester tester, {required VerseVoice voice, bool playing = false, bool selected = false}) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: VerseRow(verse: _verse, tag: 'tag', voice: voice, playing: playing, selected: selected, onTap: () {}),
      ),
    ),
  );
}

void main() {
  testWidgets('an open verse has no recorded tint', (tester) async {
    await _pump(tester, voice: VerseVoice.open);
    final material = tester.widget<Material>(find.byKey(const Key('verse-1')));
    expect(material.color, Colors.transparent);
  });

  testWidgets('a recorded verse carries a subtle sage tint', (tester) async {
    await _pump(tester, voice: VerseVoice.someone);
    final material = tester.widget<Material>(find.byKey(const Key('verse-1')));
    expect(material.color, AppColors.good.withValues(alpha: .085));
  });

  testWidgets('a playing verse is never confused with a merely recorded one', (tester) async {
    await _pump(tester, voice: VerseVoice.mine, playing: true);
    final material = tester.widget<Material>(find.byKey(const Key('verse-1')));
    expect(material.color, AppColors.card);
  });

  testWidgets('the selected verse gets its own outline, with no outline otherwise', (tester) async {
    await _pump(tester, voice: VerseVoice.open, selected: false);
    expect(tester.widget<Container>(find.byKey(const Key('verse-wrap-1'))).decoration, isNull);

    await _pump(tester, voice: VerseVoice.open, selected: true);
    expect(tester.widget<Container>(find.byKey(const Key('verse-wrap-1'))).decoration, isNotNull);
  });

  testWidgets('selected and playing can coexist, each still visible', (tester) async {
    await _pump(tester, voice: VerseVoice.mine, playing: true, selected: true);
    final material = tester.widget<Material>(find.byKey(const Key('verse-1')));
    final wrap = tester.widget<Container>(find.byKey(const Key('verse-wrap-1')));
    expect(material.color, AppColors.card, reason: 'still looks like the playing verse');
    expect(wrap.decoration, isNotNull, reason: 'still carries the selected outline');
  });
}
