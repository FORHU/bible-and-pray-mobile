import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'helpers.dart';

/// On Android, back on the first screen of Bible, Prayers, Circles or Points goes to Home; only
/// back on Home leaves the app. Inside a tab, back still steps back within it first.
void main() {
  String location(WidgetTester tester) => GoRouter.of(
    tester.element(find.byKey(const Key('nav-home'))),
  ).routerDelegate.currentConfiguration.uri.toString();

  /// Android's system back. True when the app handled it; false means the app would close.
  Future<bool> systemBack(WidgetTester tester) async {
    final handled = await tester.binding.handlePopRoute();
    await settle(tester);
    return handled;
  }

  for (final tab in ['bible', 'prayers', 'circles']) {
    testWidgets('back on $tab goes to Home', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-$tab');
      expect(location(tester), '/$tab');
      expect(await systemBack(tester), isTrue);
      expect(location(tester), '/home');
      expect(find.text('Today’s journey'), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  testWidgets('back on Points goes to Home', (tester) async {
    await startApp(tester);
    await goToRoute(tester, '/points');
    expect(await systemBack(tester), isTrue);
    expect(location(tester), '/home');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('back on Home is left to the system, which closes the app', (tester) async {
    await startApp(tester);
    expect(location(tester), '/home');
    expect(await systemBack(tester), isFalse);
    expect(location(tester), '/home');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('inside the Bible tab, back steps to the book list before Home', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');
    expect(location(tester), '/bible/genesis');
    expect(await systemBack(tester), isTrue);
    expect(location(tester), '/bible');
    expect(await systemBack(tester), isTrue);
    expect(location(tester), '/home');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
