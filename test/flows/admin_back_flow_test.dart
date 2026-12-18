import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'helpers.dart';

/// The admin report queue opens over Home, so every way back (the on-screen button, the iOS edge
/// swipe, Android's back gesture) returns to Home.
void main() {
  Future<void> openQueue(WidgetTester tester) async {
    await startApp(tester);
    await tapText(tester, 'Admin: report queue');
    expect(find.text('Report queue'), findsOneWidget);
  }

  void expectHome() {
    expect(find.text('Report queue'), findsNothing);
    expect(find.text('Today’s journey'), findsOneWidget);
  }

  testWidgets('iOS: a swipe from the left edge returns to Home', (tester) async {
    await openQueue(tester);
    await tester.dragFrom(const Offset(2, 400), const Offset(300, 0));
    await settle(tester);
    expectHome();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('Android back returns to Home', (tester) async {
    await openQueue(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expectHome();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the back button returns to Home', (tester) async {
    await openQueue(tester);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft).first);
    await settle(tester);
    expectHome();
  });

  testWidgets('opened straight from its address, the back button still goes to Home', (tester) async {
    await startApp(tester);
    await goToRoute(tester, '/admin');
    expect(find.text('Report queue'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.chevronLeft).first);
    await settle(tester);
    expectHome();
  });
}
