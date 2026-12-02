import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/app/theme/app_theme.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<void> _openGenesis(WidgetTester tester) async {
  await tapKey(tester, 'nav-bible');
  await tapText(tester, 'Genesis');
}

void main() {
  testWidgets('Genesis 1 shows each verse’s one voice and which verses are open', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);

    expect(find.text('In the beginning'), findsOneWidget);
    expect(find.text('English · NIV'), findsOneWidget);
    expect(find.text('Maria Santos · Davao'), findsWidgets);
    expect(find.text('Next in line. Tap to read it.'), findsOneWidget);
    expect(find.text('Open, waiting for a voice'), findsOneWidget);
    expect(find.text('Read Genesis 1:12'), findsOneWidget);
  });

  testWidgets('reading the next open verse: record, listen back, upload', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);

    await tapText(tester, 'Read Genesis 1:12');
    expect(find.text('This verse is yours to read.'), findsOneWidget);

    await recordFor(tester, const Duration(seconds: 4));
    await tapText(tester, 'Upload my verse');

    expect(find.text('Uploaded'), findsOneWidget);
    expect(find.textContaining('You are the voice of Genesis 1:12'), findsOneWidget);
    expect(services.bible.myVerse, 12);

    await tapText(tester, 'Done');
    expect(find.text('You · Davao'), findsOneWidget);
    expect(find.text('You read Genesis 1:12'), findsOneWidget);
    expect(find.text('Open, waiting for a voice'), findsOneWidget);
    expect(find.text('Next in line. Tap to read it.'), findsNothing);
  });

  testWidgets('tapping an open verse hands you the first one in line', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);

    await tapText(tester, MockBibleData.genesis1[13]);

    expect(find.text('Genesis 1:12 · English · NIV'), findsOneWidget);
  });

  testWidgets('you cannot upload before recording', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);
    await tapText(tester, 'Read Genesis 1:12');

    await tapText(tester, 'Upload my verse');

    expect(find.text('Uploaded'), findsNothing);
    expect(services.bible.myVerse, isNull);
  });

  testWidgets('reporting a recording that is not the Bible', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);
    await tapText(tester, MockBibleData.genesis1[1]);
    expect(find.text('Joshua Reyes'), findsOneWidget);

    await tapText(tester, 'Report this recording');
    expect(find.text('What is wrong with this recording?'), findsOneWidget);

    await tapText(tester, 'Cursing or insults');
    await tapText(tester, 'Send report');

    expect(find.text('Report sent'), findsOneWidget);
    expect(find.textContaining('Genesis 1:2 now has 1 report.'), findsOneWidget);
    expect(services.bible.openReports, 5);
  });

  testWidgets('the large text size makes verses bigger', (tester) async {
    await startApp(tester);
    await _openGenesis(tester);

    await tapKey(tester, 'text-size-large');

    final text = tester.widget<Text>(find.text(MockBibleData.genesis1[0]));
    expect(text.style!.fontSize, 24);
    expect(text.style!.fontFamily, AppFonts.word);
  });

  testWidgets('choosing a language shows its own round and Bibles finished', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    expect(find.text('English · NIV · Round 201'), findsOneWidget);
    expect(find.text('Finished 200×'), findsOneWidget);

    await tapText(tester, 'Korean');

    expect(find.text('Korean · 개역개정 · Round 2,566'), findsOneWidget);
    expect(find.text('Korean: its own Bible, rounds and counter'), findsOneWidget);
  });

  testWidgets('books you read a verse in say so', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');

    expect(find.text('You read Psalm 23:4'), findsOneWidget);
    expect(find.text('Done'), findsNWidgets(3));
  });

  testWidgets('books other than Genesis are not in the prototype yet', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');

    await tapText(tester, 'Exodus');

    expect(find.text('Prototype: open Genesis to try reading'), findsOneWidget);
    expect(find.text('The Bible, read by all of us'), findsOneWidget);
  });
}
