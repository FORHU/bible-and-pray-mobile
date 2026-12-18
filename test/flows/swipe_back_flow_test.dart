import 'package:biblenprayer/app/theme/app_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// Swiping back from an inner screen: the native edge swipe on iOS, and Android's back gesture
/// (predictive back on Android 14+), each landing on the page the screen opened over.
void main() {
  test('the theme sets the Android swipe back and the edge swipe on iOS', () {
    final PageTransitionsBuilder? android = AppTheme.light.pageTransitionsTheme.builders[TargetPlatform.android];
    final PageTransitionsBuilder? ios = AppTheme.light.pageTransitionsTheme.builders[TargetPlatform.iOS];
    expect(android, isA<AndroidSwipeBackPageTransitionsBuilder>());
    expect(ios, isA<CupertinoPageTransitionsBuilder>());
  });

  testWidgets(
    'iOS: a swipe from the left edge goes from a book back to the Bible list',
    (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-bible');
      await tapKey(tester, 'book-genesis');
      expect(find.byKey(const Key('chapter-1')), findsOneWidget);

      await swipeBack(tester);

      expect(find.byKey(const Key('chapter-1')), findsNothing);
      expect(find.byKey(const Key('book-genesis')), findsOneWidget);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('Android back goes from a chapter to its book, then to the Bible list', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');
    await tapKey(tester, 'chapter-1');
    expect(find.byKey(const Key('chapter-back')), findsOneWidget);

    await systemBack(tester);
    expect(find.byKey(const Key('chapter-back')), findsNothing);
    expect(find.byKey(const Key('chapter-1')), findsOneWidget);

    await systemBack(tester);
    expect(find.byKey(const Key('chapter-1')), findsNothing);
    expect(find.byKey(const Key('book-genesis')), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  final chapterScreen = find.byKey(const Key('chapter-back'));

  Future<void> openGenesisOne(WidgetTester tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');
    await tapKey(tester, 'chapter-1');
    expect(chapterScreen, findsOneWidget);
  }

  testWidgets('3-button Android: a swipe from the left edge goes from Genesis 1 back to Genesis', (tester) async {
    await openGenesisOne(tester);

    await swipeBack(tester);

    expect(chapterScreen, findsNothing);
    expect(find.byKey(const Key('chapter-1')), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('3-button Android: a short drag from the edge stays on the chapter', (tester) async {
    await openGenesisOne(tester);

    await tester.dragFrom(const Offset(2, 400), const Offset(40, 0));
    await settle(tester);

    expect(chapterScreen, findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('gesture-navigation Android keeps the system back preview', (tester) async {
    // Android reports a left system gesture inset only with gesture navigation.
    tester.view.systemGestureInsets = const FakeViewPadding(left: 30);
    addTearDown(tester.view.resetSystemGestureInsets);
    await openGenesisOne(tester);
    expect(AndroidSwipeBackPageTransitionsBuilder.hasSystemBackGesture(tester.element(chapterScreen)), isTrue);

    // The phone owns the left edge here, so the app draws no edge swipe of its own.
    await swipeBack(tester);
    expect(chapterScreen, findsOneWidget);

    final touch = {'touchOffset': [5.0, 400.0], 'progress': 0.0, 'swipeEdge': 0};
    await backGesture(tester, 'startBackGesture', touch);
    await tester.pump();
    await backGesture(tester, 'updateBackGestureProgress', {...touch, 'progress': 0.5});
    await tester.pump();
    await backGesture(tester, 'commitBackGesture');
    await settle(tester);

    expect(chapterScreen, findsNothing);
    expect(find.byKey(const Key('chapter-1')), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}

/// Android 14+'s back gesture, as the phone sends it to the app with gesture navigation.
Future<void> backGesture(WidgetTester tester, String method, [Object? arguments]) async {
  final message = const StandardMethodCodec().encodeMethodCall(MethodCall(method, arguments));
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage('flutter/backgesture', message, (_) {});
}

/// The iOS back swipe: a drag from the screen's left edge most of the way across.
Future<void> swipeBack(WidgetTester tester) async {
  await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
  await settle(tester);
}

/// Android's back button or back gesture, as the system sends it to the app.
Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}
