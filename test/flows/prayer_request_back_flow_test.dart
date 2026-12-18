import 'package:biblenprayer/features/home/components/feed_cards.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// "Your request" (one of your own prayer requests) is its own screen over the For me list, so the
/// edge swipe, Android back and its back chevron all close it.
void main() {
  const title = 'Healing for my 6-year-old daughter';
  final requestScreen = find.text('Your request');

  Future<void> openRequest(WidgetTester tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    await tapText(tester, title);
    expect(requestScreen, findsOneWidget);
  }

  void expectHome() {
    expect(requestScreen, findsNothing);
    expect(find.text('Today’s journey'), findsOneWidget);
  }

  void expectForMeList() {
    expect(requestScreen, findsNothing);
    expect(find.text(title), findsWidgets);
  }

  testWidgets(
    'iOS: a swipe from the left edge closes Your request',
    (tester) async {
      await openRequest(tester);
      await swipeBack(tester);
      expectForMeList();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android with 3-button navigation: a swipe from the left edge closes Your request',
    (tester) async {
      await openRequest(tester);
      await swipeBack(tester);
      expectForMeList();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android back goes from Your request to the For me list, then to Home',
    (tester) async {
      await openRequest(tester);

      await systemBack(tester);
      expectForMeList();

      await systemBack(tester);
      expectHome();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('the back chevron still closes Your request', (tester) async {
    await openRequest(tester);
    await tester.tap(find.bySemanticsLabel('Back to your requests'));
    await settle(tester);
    expectForMeList();
  });

  testWidgets('opened from the For you card on Home, swiping back returns to Home', (tester) async {
    await startApp(tester);
    final listen = find.descendant(of: find.byType(ForYouNoticeFeedCard), matching: find.text('Listen')).first;
    await tester.scrollUntilVisible(listen, 300, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(listen);
    await settle(tester);
    expect(requestScreen, findsOneWidget);
    await swipeBack(tester);
    expectHome();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('swiping back after opening a request again closes it again', (tester) async {
    await openRequest(tester);
    await swipeBack(tester);
    await tapText(tester, title);
    expect(requestScreen, findsOneWidget);
    await swipeBack(tester);
    expectForMeList();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}

Future<void> swipeBack(WidgetTester tester) async {
  await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
  await settle(tester);
}

Future<void> systemBack(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await settle(tester);
}
