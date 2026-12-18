import 'package:biblenprayer/app/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers.dart';

/// A chapter or book opened from Home or Points opens over that screen, so the back button, the
/// iOS edge swipe and Android's back gesture all return there. Inside the Bible tab, back still
/// steps from chapter to book to the book list.
void main() {
  Future<String> openJourneyChapter(WidgetTester tester) async {
    await startApp(tester);
    final book = services.bible.nextBookToRead!.id;
    await tapText(tester, 'Read a verse');
    expect(topLocation(tester), '/bible/$book/1');
    return book;
  }

  void expectHome(WidgetTester tester) {
    expect(topLocation(tester), '/home');
    expect(find.text('Today’s journey'), findsOneWidget);
  }

  group('a chapter opened from Home', () {
    testWidgets('iOS: a swipe from the left edge returns to Home', (tester) async {
      await openJourneyChapter(tester);
      await swipeBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('Android back returns to Home', (tester) async {
      await openJourneyChapter(tester);
      await systemBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('the back button returns to Home', (tester) async {
      await openJourneyChapter(tester);
      await tapKey(tester, 'chapter-back');
      expectHome(tester);
    });

    testWidgets('paging to the next chapter still goes back to Home', (tester) async {
      final book = await openJourneyChapter(tester);
      await tapKey(tester, 'next-chapter');
      expect(topLocation(tester), '/bible/$book/2');
      await systemBack(tester);
      expectHome(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  });

  group('a book opened from Points', () {
    Future<void> openRuthFromPoints(WidgetTester tester) async {
      await startApp(tester);
      await services.library.download('ruth', 'en-asv');
      await goToRoute(tester, '/points');
      await tester.ensureVisible(find.text('Your offline books'));
      await tapKey(tester, 'offline-ruth');
      expect(topLocation(tester), '/bible/ruth');
    }

    void expectPoints(WidgetTester tester) {
      expect(topLocation(tester), '/points');
      expect(find.text('Your offline books'), findsOneWidget);
    }

    testWidgets('Android back returns to Points', (tester) async {
      await openRuthFromPoints(tester);
      await systemBack(tester);
      expectPoints(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('iOS: a swipe from the left edge returns to Points', (tester) async {
      await openRuthFromPoints(tester);
      await swipeBack(tester);
      expectPoints(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

    testWidgets('a chapter opened from that book backs out to the book, then to Points', (tester) async {
      await openRuthFromPoints(tester);
      await tapKey(tester, 'chapter-1');
      expect(topLocation(tester), '/bible/ruth/1');
      await tapKey(tester, 'chapter-back');
      expect(topLocation(tester), '/bible/ruth');
      await tapKey(tester, 'book-back');
      expectPoints(tester);
    });
  });

  group('inside the Bible tab', () {
    testWidgets('back steps from chapter to book to the book list', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'book-genesis');
      await tapKey(tester, 'chapter-1');
      expect(topLocation(tester), '/bible/genesis/1');
      await tapKey(tester, 'next-chapter');
      expect(topLocation(tester), '/bible/genesis/2');
      await tapKey(tester, 'chapter-back');
      expect(topLocation(tester), '/bible/genesis');
      await tapKey(tester, 'book-back');
      expect(topLocation(tester), '/bible');
    });

    testWidgets('going back from a downloaded translation keeps that translation', (tester) async {
      await startApp(tester);
      await services.library.download('ruth', 'de-tkw');
      await goToRoute(tester, '/bible/ruth?version=de-tkw');
      await tapKey(tester, 'chapter-1');
      expect(topLocation(tester), '/bible/ruth/1?version=de-tkw');
      await tapKey(tester, 'chapter-back');
      expect(topLocation(tester), '/bible/ruth?version=de-tkw');
    });
  });
}

/// The location of the screen on top, pushed or not.
String topLocation(WidgetTester tester) {
  final router = GoRouter.of(tester.element(find.byKey(const Key('nav-home'))));
  final config = router.routerDelegate.currentConfiguration;
  final top = config.last;
  return (top is ImperativeRouteMatch ? top.matches.uri : config.uri).toString();
}

/// The iOS back swipe: a drag that starts at the very left edge of the screen.
Future<void> swipeBack(WidgetTester tester) async {
  await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
  await settle(tester);
}

/// Android's system back (the gesture or the button).
Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}
