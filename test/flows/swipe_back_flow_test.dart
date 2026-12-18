import 'package:biblenprayer/app/theme/app_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show PageTransitionsBuilder, PredictiveBackPageTransitionsBuilder, TargetPlatform;

import 'helpers.dart';

/// Swiping back from an inner screen: the native edge swipe on iOS, and Android's back gesture
/// (predictive back on Android 14+), each landing on the page the screen opened over.
void main() {
  test('the theme sets predictive back on Android and the edge swipe on iOS', () {
    final PageTransitionsBuilder? android = AppTheme.light.pageTransitionsTheme.builders[TargetPlatform.android];
    final PageTransitionsBuilder? ios = AppTheme.light.pageTransitionsTheme.builders[TargetPlatform.iOS];
    expect(android, isA<PredictiveBackPageTransitionsBuilder>());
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
