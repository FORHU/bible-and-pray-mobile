import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/app/theme/app_colors.dart';
import 'package:biblenprayer/features/bible/models/progress.dart';
import 'package:biblenprayer/features/home/components/feed_cards.dart';
import 'package:biblenprayer/features/home/components/verse_of_the_day_card.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:biblenprayer/shared/components/basics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

// The two Home cards against the prototype they come from.
//
// Verse of the day is the design's `.votd-slim`: an espresso ground with white type and no
// border, and a translucent-white circle for the action. It had been built light-on-white with
// a hairline border, which is what these pin down.
//
// The level card is the design's `.level` panel: 34px steps, the number you are on filled in
// espresso with a dot above it, levels already passed in ink, levels ahead muted, and the two
// stats under a hairline rule.

Widget _host(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

/// The card's own background box, which carries the ground colour and the corner radius.
BoxDecoration _cardBox(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .descendant(of: find.byType(VerseOfTheDayCard), matching: find.byType(Container))
        .first,
  );
  return container.decoration! as BoxDecoration;
}

TextStyle _styleOf(WidgetTester tester, Finder finder) =>
    tester.widget<Text>(finder).style!;

void main() {
  setUp(() => services = Services.mock(latency: Duration.zero));

  group('the verse of the day bar', () {
    Future<void> pumpCard(WidgetTester tester) async {
      // The card draws nothing until the Bible store has a verse of the day.
      await services.bible.load();
      await tester.pumpWidget(_host(const VerseOfTheDayCard()));
      await tester.pump();
      expect(find.byKey(const Key('votd-open-text')), findsOneWidget);
    }

    testWidgets('sits on an espresso ground with no border', (tester) async {
      await pumpCard(tester);
      final box = _cardBox(tester);

      expect(box.color, AppColors.espresso, reason: 'the ground is espresso, not white');
      expect(box.border, isNull, reason: 'the design has no hairline around this bar');
      expect(box.borderRadius, BorderRadius.circular(18));
    });

    testWidgets('writes the verse and its reference in white', (tester) async {
      await pumpCard(tester);

      final verse = _styleOf(
        tester,
        find.descendant(
          of: find.byKey(const Key('votd-open-text')),
          matching: find.byType(Text),
        ).last,
      );
      expect(verse.color, AppColors.card, reason: 'white verse on the espresso ground');
      expect(verse.fontSize, 16);

      final reference = _styleOf(
        tester,
        find.descendant(
          of: find.byKey(const Key('votd-open-text')),
          matching: find.byType(Text),
        ).first,
      );
      expect(reference.fontSize, 10.5);
      expect(reference.fontWeight, FontWeight.w600);
      expect(
        reference.color!.a,
        closeTo(.7, .01),
        reason: 'the supporting label is white held back to 70%',
      );
    });

    testWidgets('gives the action a translucent white circle, not a dark one', (tester) async {
      await pumpCard(tester);

      // The mock verse of the day has a reading, so this is the play control.
      final button = tester.widget<CircleIconButton>(
        find.byKey(const Key('votd-play')),
      );
      expect(button.size, 36);
      expect(button.iconColor, AppColors.card, reason: 'white glyph');
      expect(button.bordered, isFalse);
      expect(
        button.color.a,
        closeTo(.16, .01),
        reason: 'rgba(255, 255, 255, .16) behind the glyph',
      );
      expect(button.color.r, AppColors.card.r);
    });
  });

  group('the level card', () {
    Future<void> pumpLevel(WidgetTester tester, int books) async {
      await tester.pumpWidget(
        _host(
          LevelUpFeedCard(
            level: Level.forBooks(books),
            booksVoiced: books,
            booksToNext: Level.booksToNext(books),
            occurredAt: DateTime(2026, 1, 1),
          ),
        ),
      );
      await tester.pump();
    }

    Color? stepFill(WidgetTester tester, int step) {
      final container = tester.widget<Container>(find.byKey(Key('level-step-$step')));
      return (container.decoration! as BoxDecoration).color;
    }

    Color? stepText(WidgetTester tester, int step) => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(Key('level-step-$step')),
            matching: find.byType(Text),
          ),
        )
        .style!
        .color;

    testWidgets('fills the step you are on and marks it with a dot', (tester) async {
      await pumpLevel(tester, 0); // Level 1, Listener

      expect(stepFill(tester, 1), AppColors.espresso);
      expect(stepText(tester, 1), AppColors.card);
      expect(find.byKey(const Key('level-current-dot')), findsOneWidget);

      final size = tester.getSize(find.byKey(const Key('level-step-1')));
      expect(size.width, 34);
      expect(size.height, 34);
    });

    testWidgets('levels passed read in ink, levels ahead stay muted', (tester) async {
      await pumpLevel(tester, 10); // Level 3, Faithful Reader

      expect(stepText(tester, 1), AppColors.ink, reason: 'already passed');
      expect(stepText(tester, 2), AppColors.ink, reason: 'already passed');
      expect(stepFill(tester, 3), AppColors.espresso, reason: 'the level you are on');
      expect(stepText(tester, 4), AppColors.muted, reason: 'still ahead');
      expect(stepText(tester, 5), AppColors.muted, reason: 'still ahead');
    });

    // The whole point of the row: it has to look different as you climb.
    testWidgets('the filled step moves with the books you have voiced', (tester) async {
      for (final (books, expected) in [(0, 1), (5, 2), (10, 3), (25, 4), (50, 5)]) {
        await pumpLevel(tester, books);
        for (final step in [1, 2, 3, 4, 5]) {
          expect(
            stepFill(tester, step),
            step == expected ? AppColors.espresso : AppColors.card,
            reason: 'with $books books voiced, step $expected should be the filled one',
          );
        }
      }
    });

    // The badge used to be a fixed chart glyph. It now draws the reader's own level: bar n
    // stands up once level n is reached. The icon area is unchanged, so nothing around it moves.
    double barHeight(WidgetTester tester, int bar) =>
        tester.getSize(find.byKey(Key('level-bar-$bar'))).height;

    Color? barColour(WidgetTester tester, int bar) =>
        (tester
                    .widget<AnimatedContainer>(find.byKey(Key('level-bar-$bar')))
                    .decoration!
                as BoxDecoration)
            .color;

    for (final (books, level) in [(0, 1), (5, 2), (10, 3), (25, 4), (50, 5)]) {
      testWidgets('level $level raises $level of the five bars', (tester) async {
        await pumpLevel(tester, books);

        expect(find.byKey(const Key('level-bars-icon')), findsOneWidget);
        for (var bar = 1; bar <= LevelBarsIcon.bars; bar++) {
          final reached = bar <= level;
          expect(
            barColour(tester, bar),
            reached ? AppColors.good : AppColors.good.withValues(alpha: .22),
            reason: 'bar $bar should be ${reached ? "reached" : "still ahead"} at level $level',
          );
          expect(
            barHeight(tester, bar),
            reached ? LevelBarsIcon.heightOf(bar) : 3.0,
            reason: 'bar $bar height at level $level',
          );
        }
      });
    }

    testWidgets('the raised bars climb, so the five read as a rising chart', (tester) async {
      await pumpLevel(tester, 50); // Level 5, every bar up.

      for (var bar = 2; bar <= LevelBarsIcon.bars; bar++) {
        expect(
          barHeight(tester, bar),
          greaterThan(barHeight(tester, bar - 1)),
          reason: 'bar $bar should stand taller than bar ${bar - 1}',
        );
      }
      expect(barHeight(tester, 5), LevelBarsIcon.side, reason: 'the tallest fills the icon square');
    });

    testWidgets('the bars keep the badge, and the row beside it, exactly as they were', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          Column(
            children: [
              // The same header with the glyph it used to carry, as the measuring stick.
              const FeedCardHeader(
                icon: LucideIcons.barChart3,
                title: 'Reference',
                time: 'now',
              ),
              LevelUpFeedCard(
                level: Level.forBooks(10),
                booksVoiced: 10,
                booksToNext: Level.booksToNext(10),
                occurredAt: DateTime(2026, 1, 1),
              ),
            ],
          ),
        ),
      );
      await tester.pump();

      Finder badgeOf(Finder header) => find
          .descendant(of: header, matching: find.byType(Container))
          .first;

      final headers = find.byType(FeedCardHeader);
      final reference = badgeOf(headers.at(0));
      final levelBadge = badgeOf(headers.at(1));

      expect(tester.getSize(reference), const Size(32, 32));
      expect(
        tester.getSize(levelBadge),
        tester.getSize(reference),
        reason: 'the badge must stay the size it was',
      );
      expect(
        tester.getSize(find.byKey(const Key('level-bars-icon'))),
        const Size(LevelBarsIcon.side, LevelBarsIcon.side),
        reason: 'the glyph fills the same 16px square the icon did',
      );

      // The title sits the same distance from the badge in both, so nothing shifted sideways.
      double titleGap(Finder badge, Finder title) =>
          tester.getTopLeft(title).dx - tester.getTopRight(badge).dx;
      expect(
        titleGap(levelBadge, find.text('You reached a new level')),
        titleGap(reference, find.text('Reference')),
      );
    });

    testWidgets('the card does not overflow on the narrow phones', (tester) async {
      for (final width in [320.0, 360.0, 411.0]) {
        tester.view.physicalSize = Size(width * 3, 900 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await pumpLevel(tester, 10);

        expect(tester.takeException(), isNull, reason: 'at ${width}px wide');
        expect(tester.getSize(find.byKey(const Key('level-step-1'))), const Size(34, 34));
        expect(
          tester.getSize(find.byKey(const Key('level-bars-icon'))),
          const Size(LevelBarsIcon.side, LevelBarsIcon.side),
        );
      }
    });

    // The hairlines between the circles now show how far along the reader is.
    double connectorFill(WidgetTester tester, int segment) => tester
        .widget<FractionallySizedBox>(find.byKey(Key('level-connector-fill-$segment')))
        .widthFactor!;

    testWidgets('the segment being walked fills by the books voiced', (tester) async {
      // Level 2 at 5 books, level 3 at 10: seven books is two of the five in between.
      await pumpLevel(tester, 7);

      expect(connectorFill(tester, 1), 1.0, reason: 'level 1 to 2 is behind them');
      expect(connectorFill(tester, 2), closeTo(0.4, 0.001), reason: '(7 - 5) / (10 - 5)');
      expect(connectorFill(tester, 3), 0.0, reason: 'not started');
      expect(connectorFill(tester, 4), 0.0, reason: 'not started');
    });

    testWidgets('a level just reached leaves the segment behind it full and the next empty', (
      tester,
    ) async {
      await pumpLevel(tester, 10); // Exactly level 3.

      expect(connectorFill(tester, 1), 1.0);
      expect(connectorFill(tester, 2), 1.0);
      expect(connectorFill(tester, 3), 0.0, reason: 'none of the 15 books to level 4 yet');
      expect(connectorFill(tester, 4), 0.0);
    });

    testWidgets('reaching the next level runs its segment out to full and lights the circle', (
      tester,
    ) async {
      await pumpLevel(tester, 7); // Part way from level 2 to level 3.
      expect(connectorFill(tester, 2), closeTo(0.4, 0.001));
      expect(stepFill(tester, 2), AppColors.espresso, reason: 'still on level 2');

      await pumpLevel(tester, 10); // Level 3.
      await tester.pump(const Duration(milliseconds: 100));
      final midway = connectorFill(tester, 2);
      expect(midway, greaterThan(0.4), reason: 'the segment is running out, not jumping');
      expect(midway, lessThan(1.0));

      await tester.pump(const Duration(milliseconds: 400));
      expect(connectorFill(tester, 2), 1.0);
      expect(stepFill(tester, 3), AppColors.espresso, reason: 'the next circle is now lit');
      expect(connectorFill(tester, 3), 0.0, reason: 'and the following segment starts empty');
    });

    testWidgets('at level 5 every circle is behind them and every segment is full', (
      tester,
    ) async {
      await pumpLevel(tester, 50);

      for (var segment = 1; segment <= 4; segment++) {
        expect(connectorFill(tester, segment), 1.0, reason: 'segment $segment');
      }
      expect(stepFill(tester, 5), AppColors.espresso);
      for (var step = 1; step <= 4; step++) {
        expect(stepText(tester, step), AppColors.ink, reason: 'step $step is passed');
      }
      for (var bar = 1; bar <= LevelBarsIcon.bars; bar++) {
        expect(barColour(tester, bar), AppColors.good, reason: 'bar $bar');
      }
    });

    testWidgets('the connectors stay the hairline they were', (tester) async {
      await pumpLevel(tester, 7);

      for (var segment = 1; segment <= 4; segment++) {
        expect(
          tester.getSize(find.byKey(Key('level-connector-$segment'))).height,
          1.0,
          reason: 'segment $segment keeps its 1px line',
        );
      }
    });

    testWidgets('its two stats sit under a hairline rule', (tester) async {
      await pumpLevel(tester, 10);

      final ruled = tester.widgetList<Container>(find.byType(Container)).where((c) {
        final border = (c.decoration as BoxDecoration?)?.border;
        return border is Border && border.top.color == AppColors.line && border.bottom == BorderSide.none;
      });
      expect(ruled, isNotEmpty, reason: 'the stats row is separated by a top rule');

      expect(find.textContaining('10 of 66'), findsOneWidget);
      expect(find.textContaining('15'), findsWidgets, reason: 'books to the next level');
    });
  });
}
