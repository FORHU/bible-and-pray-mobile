import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/app/theme/app_theme.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_data.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/report.dart';
import 'package:biblenprayer/shared/locale/app_locale.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Future<void> _openGenesis1(WidgetTester tester) async {
  await tapKey(tester, 'nav-bible');
  await tapKey(tester, 'book-genesis');
  await tapKey(tester, 'chapter-1');
}

MockBibleRepository get _mock => services.bible.repository as MockBibleRepository;

void main() {
  group('language and navigation', () {
    testWidgets('the Bible tab opens in English with all 66 books', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');

      expect(find.text('English · ASV · Round 1'), findsOneWidget);
      expect(find.text('Old Testament'), findsOneWidget);
      expect(find.text('Genesis'), findsOneWidget);
      await tester.ensureVisible(find.text('Revelation'));
      expect(find.text('Revelation'), findsOneWidget);
      expect(find.text('New Testament'), findsOneWidget);
    });

    testWidgets('choosing Deutsch shows the German books, and the choice stays when you come back', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');

      await tapKey(tester, 'top-bar-region');
      await tapKey(tester, 'region-bible-language-field');
      await tapKey(tester, 'edition-de-tkw');
      await tapText(tester, 'Done');

      expect(find.text('Deutsch · TKW · Round 1'), findsOneWidget);
      expect(find.text('1. Mose'), findsOneWidget);
      await tapKey(tester, 'nav-home');
      await tapKey(tester, 'nav-bible');
      expect(find.text('1. Mose'), findsOneWidget);
      expect(services.bible.version, 'de-tkw');
    });

    testWidgets('choosing a country never changes the profile country or the Bible language', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      expect(find.text('English · ASV · Round 1'), findsOneWidget);

      await tapKey(tester, 'top-bar-region');
      await tapKey(tester, 'region-country-field');
      await enterField(tester, 'country-picker-search', 'Japan');
      await tapKey(tester, 'region-JP');
      await tapText(tester, 'Done');

      expect(services.region.country.code, 'JP');
      expect(services.bible.language, 'English');
      expect(find.text('English · ASV · Round 1'), findsOneWidget);
    });

    testWidgets('choosing a language never changes the country', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');

      await tapKey(tester, 'top-bar-region');
      final before = services.region.country.code;
      await tapKey(tester, 'region-bible-language-field');
      await tapKey(tester, 'edition-de-tkw');
      await tapText(tester, 'Done');

      expect(services.region.country.code, before);
    });

    testWidgets('Arabic reads right to left: verses, the verse sheet and the verse of the day', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'top-bar-region');
      await tapKey(tester, 'region-bible-language-field');
      await tapKey(tester, 'edition-arb-kehm');
      await tapText(tester, 'Done');
      expect(find.text('العربية · KEHM · Round 1'), findsOneWidget);

      await tapKey(tester, 'book-genesis');
      await tapKey(tester, 'chapter-1');
      expect(find.text(MockBibleData.genesis1Kehm.first), findsOneWidget);
      expect(Directionality.of(tester.element(find.byKey(const Key('verse-1')))), TextDirection.rtl);

      await tapKey(tester, 'verse-1');
      final rtl = find.byWidgetPredicate(
        (w) => w is Text && w.data == MockBibleData.genesis1Kehm.first && w.textDirection == TextDirection.rtl,
      );
      expect(rtl, findsOneWidget);
    });

    testWidgets('the verse of the day follows the chosen translation’s direction', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'top-bar-region');
      await tapKey(tester, 'region-bible-language-field');
      await tapKey(tester, 'edition-arb-kehm');
      await tapText(tester, 'Done');
      await tapKey(tester, 'nav-home');

      final verse = find.byWidgetPredicate(
        (w) => w is Text && w.textDirection == TextDirection.rtl && (w.data ?? '').startsWith('Psalms 23:1'),
      );
      expect(verse, findsOneWidget);
    });

    testWidgets('a book shows its chapters; a chapter shows its verses and voices', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'book-genesis');

      expect(find.text('Chapters'), findsOneWidget);
      expect(find.byKey(const Key('chapter-50')), findsOneWidget);

      await tapKey(tester, 'chapter-1');

      expect(find.text('Genesis 1'), findsOneWidget);
      expect(find.text('Chapter 1 of 50'), findsOneWidget);
      expect(find.text('English · ASV'), findsOneWidget);
      expect(find.text(MockBibleData.genesis1Asv.first), findsOneWidget);
      expect(find.text('Maria Santos · Davao'), findsWidgets);
      expect(find.text('Next in line. Tap to voice it.'), findsOneWidget);
      expect(find.text('Voice Genesis 1:12'), findsOneWidget);
    });

    // The reader used to end with the translation's credit paragraph, under the chapter pager:
    // the edition name, its licence, the third-party source it came from, and whatever review
    // note the server sends with it. The chapter itself keeps everything else it had. The credit
    // still shows on the book list, so a translation that asks for attribution still gets it.
    testWidgets('a chapter ends with its pager, with no attribution paragraph', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);

      // Gone: the edition's whole credit line, however the server words it.
      final edition = services.bible.edition;
      expect(find.text(edition.citation), findsNothing);
      expect(find.textContaining('wldeh/bible-api'), findsNothing);
      expect(find.textContaining('Public domain'), findsNothing);
      expect(find.textContaining(edition.name), findsNothing);

      // Kept: the chapter text, its verse numbers, Mark as read and the chapter pager.
      expect(find.text(MockBibleData.genesis1Asv.first), findsOneWidget);
      expect(find.text('1'), findsWidgets, reason: 'verse numbers');
      expect(find.text('Mark as read'), findsOneWidget);
      expect(find.byKey(const Key('next-chapter')), findsOneWidget);
      expect(find.text('Chapter 1 of 50'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('next chapter moves through the book', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);

      await tapKey(tester, 'next-chapter');

      expect(find.text('Genesis 2'), findsOneWidget);
      expect(find.byKey(const Key('previous-chapter')), findsOneWidget);
    });

    testWidgets('the large text size makes verses bigger', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);

      await tapKey(tester, 'text-size-large');

      final text = tester.widget<Text>(find.text(MockBibleData.genesis1Asv.first));
      expect(text.style!.fontSize, 24);
      expect(text.style!.fontFamily, AppFonts.word);
    });

    testWidgets('books you voiced a verse in say so', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      final psalms = find.byKey(const Key('book-psalms'));
      await tester.ensureVisible(psalms);
      expect(find.descendant(of: psalms, matching: find.textContaining('You voiced Psalms 23:4')), findsOneWidget);
    });

    for (final language in AppLocale.values) {
      testWidgets('a chapter does not overflow at a narrow width in ${language.code}, short book or long', (
        tester,
      ) async {
        // A phone-width surface, not the test default: the overflow this guards against (the
        // Play Chapter row against TextSizeControl) only showed up once the row was this tight.
        await tester.binding.setSurfaceSize(const Size(360, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await startApp(tester);
        await services.locale.setLanguage(language);
        await settle(tester);

        await _openGenesis1(tester);
        expect(tester.takeException(), isNull, reason: 'Genesis 1, a 50-chapter book, must not overflow in ${language.code}');

        await tapKey(tester, 'next-chapter');
        await settle(tester);
        expect(
          tester.takeException(),
          isNull,
          reason: 'chapter 2, where both the previous- and next-chapter pager buttons show, must not overflow in ${language.code}',
        );

        await tapKey(tester, 'nav-bible');
        final psalms = find.byKey(const Key('book-psalms'));
        await tester.ensureVisible(psalms);
        await tapKey(tester, 'book-psalms');
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'the Psalms book view, a 150-chapter book, must not overflow in ${language.code}');

        await tapKey(tester, 'chapter-1');
        await settle(tester);
        expect(tester.takeException(), isNull, reason: 'Psalms 1, where the chapter count label is longer ("of 150"), must not overflow in ${language.code}');
      });
    }
  });

  group('reading', () {
    Finder inBook(String id, Finder what) => find.descendant(of: find.byKey(Key('book-$id')), matching: what);

    testWidgets('each book shows the chapters you read, not its voices', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');

      expect(inBook('genesis', find.text('0 / 50 chapters read')), findsOneWidget);
      expect(inBook('genesis', find.text('0%')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('book-jonah')));
      expect(inBook('jonah', find.text('50%')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('book-ruth')));
      expect(inBook('ruth', find.text('Read')), findsOneWidget, reason: 'every chapter of Ruth is read');
      await tester.ensureVisible(find.byKey(const Key('book-matthew')));
      expect(inBook('matthew', find.text('25%')), findsOneWidget, reason: 'fully voiced, but 7 of 28 chapters read');
    });

    testWidgets('Mark as read after a chapter moves its book along, and can be undone', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);

      await tapKey(tester, 'mark-read');

      expect(find.text('Marked as read'), findsOneWidget);
      expect(services.bible.reading.isRead('en-asv', 'genesis', 1), isTrue);
      expect((await _mock.fetchReadChapters('en-asv'))['genesis'], {1});

      await tapKey(tester, 'nav-bible');
      expect(inBook('genesis', find.text('1 / 50 chapters read')), findsOneWidget);
      expect(inBook('genesis', find.text('2%')), findsOneWidget);

      await tapKey(tester, 'book-genesis');
      expect(find.textContaining('2% read'), findsOneWidget);
      expect(find.bySemanticsLabel('Chapter 1, read'), findsOneWidget);
      expect(find.bySemanticsLabel('Chapter 2'), findsOneWidget);

      await tapKey(tester, 'chapter-1');
      await tapKey(tester, 'mark-read');
      expect(find.text('Mark as read'), findsOneWidget);
      expect(services.bible.reading.isRead('en-asv', 'genesis', 1), isFalse);
    });
  });

  group('voice-overs', () {
    testWidgets('recording an open verse: record, listen back, upload', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);

      await tapText(tester, 'Voice Genesis 1:12');
      expect(find.text('This verse is yours to voice.'), findsOneWidget);

      await recordFor(tester, const Duration(seconds: 4));
      await tapText(tester, 'Listen back');
      expect(services.player.isPlaying('recorder-take'), isTrue);
      await tapKey(tester, 'upload-verse');

      expect(find.text('Uploaded'), findsOneWidget);
      expect(find.textContaining('You are the voice of Genesis 1:12'), findsOneWidget);
      expect(services.bible.myVerseIn('genesis'), 'Genesis 1:12');

      await tapText(tester, 'Done');
      expect(find.text('You · Davao'), findsOneWidget);
      expect(find.text('You voiced Genesis 1:12'), findsOneWidget);
      services.player.stop();
    });

    testWidgets('the chapter holding your voiced verse shows the completion mark, live and after navigating away', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);
      await tapText(tester, 'Voice Genesis 1:12');
      await recordFor(tester, const Duration(seconds: 3));
      await tapKey(tester, 'upload-verse');
      expect(find.text('Uploaded'), findsOneWidget);

      await tapText(tester, 'Done');
      final back = find.bySemanticsLabel('Back to Genesis');
      await tester.ensureVisible(back);
      await tester.tap(back);
      await settle(tester);
      // Back on the book view, no restart needed: chapter 1 already shows as voiced.
      expect(find.bySemanticsLabel('Chapter 1, voiced'), findsOneWidget);
      expect(find.bySemanticsLabel('Chapter 2'), findsOneWidget, reason: 'an untouched chapter is not marked complete');
      expect(services.bible.reading.isRead('en-asv', 'genesis', 1), isFalse, reason: 'voicing a verse is not the same as marking the chapter read');

      await tapKey(tester, 'nav-prayers');
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'book-genesis');
      expect(find.bySemanticsLabel('Chapter 1, voiced'), findsOneWidget, reason: 'the mark persists across navigation');
    });

    testWidgets('you can pick any open verse, not only the next in line', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);

      await tapText(tester, MockBibleData.genesis1Asv[19]);

      expect(find.text('Genesis 1:20 · English · ASV'), findsOneWidget);
      expect(find.text('This verse is yours to voice.'), findsOneWidget);
    });

    testWidgets('one verse per book: after recording one, another verse in the book is for someone else', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);
      await tapText(tester, 'Voice Genesis 1:12');
      await recordFor(tester, const Duration(seconds: 3));
      await tapKey(tester, 'upload-verse');
      await tapText(tester, 'Done');

      await tapText(tester, MockBibleData.genesis1Asv[19]);

      expect(find.text('You have already contributed a voice-over for this book.'), findsOneWidget);
      expect(find.byKey(const Key('recorder-mic')), findsNothing);
    });

    testWidgets('when someone voices the verse first, the upload is refused and their voice shows', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);
      await tapText(tester, 'Voice Genesis 1:12');
      await recordFor(tester, const Duration(seconds: 3));

      _mock.addExampleVoice('en-asv', 'genesis', 1, 12, 'p5');
      await tapKey(tester, 'upload-verse');

      expect(find.text('This verse already has a voice-over contributed by another user.'), findsOneWidget);
      expect(find.text('Pastor Ben'), findsOneWidget);
      expect(find.text('Uploaded'), findsNothing);
    });

    testWidgets('you cannot upload before recording', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);
      await tapText(tester, 'Voice Genesis 1:12');

      await tapKey(tester, 'upload-verse');

      expect(find.text('Uploaded'), findsNothing);
      expect(services.bible.myVerseIn('genesis'), isNull);
    });

    testWidgets('listening to a verse’s voice-over', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);
      await tapText(tester, MockBibleData.genesis1Asv[1]);
      expect(find.text('Joshua Reyes'), findsOneWidget);

      await tester.tap(find.bySemanticsLabel('Play Genesis 1:2 read by Joshua Reyes'));
      await tester.pump();

      expect(services.player.isPlaying('genesis-1-2'), isTrue);
      services.player.stop();
    });

    testWidgets('a voice-over waiting for a moderator says so and keeps playing', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);

      expect(find.textContaining('under review'), findsOneWidget);
      await tapText(tester, MockBibleData.genesis1Asv[6]);
      expect(find.text('Under review'), findsOneWidget);
      expect(find.textContaining('a moderator is reviewing it'), findsOneWidget);
    });
  });

  group('reporting', () {
    testWidgets('reporting a voice-over with Other and an explanation, once', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);
      await tapText(tester, MockBibleData.genesis1Asv[1]);

      await tapKey(tester, 'report-voice-over');
      expect(find.text('What is wrong with this voice-over?'), findsOneWidget);
      for (final label in ['Profanity or offensive language', 'Unintelligible or unclear recording', 'Incorrect verse reading', 'Inappropriate or abusive content']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.byKey(const Key('report-note')), findsNothing);

      await tapText(tester, 'Other');
      await enterField(tester, 'report-note', 'Background music drowns the reading');
      await tapKey(tester, 'send-report');

      expect(find.text('Report sent'), findsOneWidget);
      expect(find.textContaining('Genesis 1:2 now has 1 report.'), findsOneWidget);

      await tapText(tester, 'Done');
      await tapText(tester, MockBibleData.genesis1Asv[1]);
      expect(find.text('You have already reported this voice-over. A moderator will review it.'), findsOneWidget);
      expect(find.byKey(const Key('report-voice-over')), findsNothing);
    });

    testWidgets('the sixth report sends a voice-over to the moderators', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);
      final reading = (await _mock.fetchReadings('en-asv', 'genesis', 1))[3]!;
      for (var i = 0; i < 5; i++) {
        await _mock.addExampleReport(reading.id, ReportReason.wrongVerse);
      }
      await tapText(tester, MockBibleData.genesis1Asv[2]);

      await tapKey(tester, 'report-voice-over');
      await tapText(tester, 'Incorrect verse reading');
      await tapKey(tester, 'send-report');

      expect(find.textContaining('now has 6 reports. A moderator will listen and decide'), findsOneWidget);
    });

    testWidgets('your own voice-over cannot be reported', (tester) async {
      await startApp(tester);
      await _openGenesis1(tester);
      await tapText(tester, 'Voice Genesis 1:12');
      await recordFor(tester, const Duration(seconds: 3));
      await tapKey(tester, 'upload-verse');
      await tapText(tester, 'Done');

      await tapText(tester, 'You · Davao');

      expect(find.text('This is your verse'), findsOneWidget);
      expect(find.byKey(const Key('report-voice-over')), findsNothing);
    });
  });
}
