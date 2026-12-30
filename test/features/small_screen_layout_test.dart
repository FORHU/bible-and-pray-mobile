import 'package:biblenprayer/shared/components/layout.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../flows/helpers.dart';

// Bottom content cut off on a Samsung Galaxy Z Fold7, worst on the folded cover screen.
//
// Two separate causes, both fixed-size boxes rather than anything to do with the width:
//
//  * Boxes pinned to a height that the text inside grows past once the display size is turned
//    up, which is what a cover screen is usually set to. The verse of the day's card (250px) and
//    the "Today's journey" row (244px) both clipped their text.
//  * TabScreen reserved a flat 120px at the bottom for the bar. The bar draws inside its own
//    SafeArea, so it is the system inset taller than that: on a phone with a gesture bar the
//    last card sat behind it.
//
// These sweep the sizes the report asked for, folded and unfolded, with a real gesture inset.

/// Logical sizes from the report, as physical pixels at a ratio of 3.
const _sizes = <String, Size>{
  '411 x 960': Size(1233, 2880),
  '360 x 840 (folded cover screen)': Size(1080, 2520),
  '320 x 747 (narrowest)': Size(960, 2241),
  '673 x 841 (unfolded)': Size(2019, 2523),
};

/// A status bar and a gesture navigation bar, in physical pixels at a ratio of 3.
const _insets = FakeViewPadding(top: 96, bottom: 72);

Future<void> _sizeTo(WidgetTester tester, Size size, {double textScale = 1}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 3
    ..viewPadding = _insets
    ..padding = _insets;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await settle(tester);
}

/// Every tab, so a fixed-size box on any of them shows up.
Future<void> _visitEveryTab(WidgetTester tester) async {
  for (final tab in ['nav-home', 'nav-bible', 'nav-prayers', 'nav-circles']) {
    await tapKey(tester, tab);
    expect(
      tester.takeException(),
      isNull,
      reason: 'Laying out $tab overflowed.',
    );
  }
}

void main() {
  for (final entry in _sizes.entries) {
    for (final textScale in [1.0, 1.3]) {
      testWidgets('every tab lays out on ${entry.key} at text scale $textScale', (tester) async {
        await startApp(tester);
        await _sizeTo(tester, entry.value, textScale: textScale);
        await _visitEveryTab(tester);
      });
    }
  }

  // Scaffold already keeps the body clear of its own bottomNavigationBar, gesture inset and all,
  // so no screen needs to add that inset itself. This holds it to that on the cover screen, the
  // size the content was reported cut off on.
  testWidgets('a screen is laid out above the bottom bar, not behind it', (tester) async {
    await startApp(tester);
    await _sizeTo(tester, _sizes['360 x 840 (folded cover screen)']!);
    await tapKey(tester, 'nav-home');

    final screenBottom = tester.getRect(find.byType(TabScreen).last).bottom;
    final barTop = tester.getRect(find.byKey(const Key('nav-home'))).top;

    expect(
      screenBottom,
      lessThanOrEqualTo(barTop),
      reason: 'The scrolling body runs ${screenBottom - barTop}px under the bottom bar.',
    );
    // And the room each screen leaves at the end still clears the floating now-playing bar.
    expect(TabScreen.bottomRoom, greaterThan(0));
  });
}
