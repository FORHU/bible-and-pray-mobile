import 'package:biblenprayer/app/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// A screen opened over a tab paints its own background. Without one it is see-through, and
/// while you swipe it away the screen underneath shows through its text and cards.
void main() {
  /// Whether [text] sits on the app background painted by its own page, not only by the shell
  /// behind the page's navigator.
  bool paintsOwnBackground(WidgetTester tester, Finder text) {
    final textElement = tester.element(text.first);
    final navigator = textElement.findAncestorStateOfType<NavigatorState>();
    var found = false;
    textElement.visitAncestorElements((element) {
      if (element.widget case Material(:final color) when color == AppColors.bg) {
        found = element.findAncestorStateOfType<NavigatorState>() == navigator;
        if (found) return false;
      }
      return element.widget is! Navigator;
    });
    return found;
  }

  testWidgets('a book has its own background (as before)', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');
    expect(paintsOwnBackground(tester, find.byKey(const Key('chapter-1'))), isTrue);
  });

  testWidgets('Your request has its own background', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    await tapText(tester, 'Healing for my 6-year-old daughter');
    expect(paintsOwnBackground(tester, find.text('Your request')), isTrue);
  });

  testWidgets('the admin report queue has its own background', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Admin: report queue');
    expect(paintsOwnBackground(tester, find.text('Report queue')), isTrue);
  });

  testWidgets('halfway through swiping back, Your request still covers the list', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    await tapText(tester, 'Healing for my 6-year-old daughter');
    final gesture = await tester.startGesture(const Offset(2, 400));
    await gesture.moveBy(const Offset(40, 0));
    await gesture.moveBy(const Offset(60, 0));
    await tester.pump();
    expect(paintsOwnBackground(tester, find.text('Your request')), isTrue);
    await gesture.up();
    await settle(tester);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
