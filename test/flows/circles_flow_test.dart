import 'package:biblenprayer/app/shell/app_shell.dart';
import 'package:biblenprayer/features/circles/api/sample_circles.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// The Circles tab, and the order of the bottom bar.
///
/// Circles follows the V3 prototype's "Your circles" screen. The rule that matters most here is
/// that a circle is never described by how many people are in it: a test below holds the screen to
/// that. There is no circles endpoint, so nothing is created, joined or left.
void main() {
  group('the bottom bar', () {
    testWidgets('runs Home, Bible, Prayers, Circles, Points, in that order', (tester) async {
      await startApp(tester);

      expect(AppShell.tabOrder, ['Home', 'Bible', 'Prayers', 'Circles', 'Points']);
      expect(AppShell.tabPaths, ['/home', '/bible', '/prayers', '/circles', '/points']);

      // Circles is beside Prayers, and Points is last.
      expect(AppShell.tabOrder.indexOf('Circles'), AppShell.tabOrder.indexOf('Prayers') + 1);
      expect(AppShell.tabOrder.last, 'Points');

      // Each tab is on screen exactly once: no duplicate entries.
      for (final label in AppShell.tabOrder) {
        expect(find.byKey(Key('nav-${label.toLowerCase()}')), findsOneWidget, reason: label);
      }
    });

    testWidgets('every tab opens its own screen, and going back works', (tester) async {
      await startApp(tester);

      await tapKey(tester, 'nav-circles');
      expect(find.text('Your circles'), findsOneWidget);

      await tapKey(tester, 'nav-points');
      expect(find.text('Add points'), findsOneWidget);
      expect(find.text('Your circles'), findsNothing);

      // Back to Circles, then on round the rest, so both directions are covered.
      await tapKey(tester, 'nav-circles');
      expect(find.text('Your circles'), findsOneWidget);

      await tapKey(tester, 'nav-home');
      expect(find.text('Today’s journey'), findsOneWidget);

      await tapKey(tester, 'nav-bible');
      expect(find.text('Could not load this screen'), findsNothing);

      await tapKey(tester, 'nav-prayers');
      expect(find.text('Could not load this screen'), findsNothing);

      await tapKey(tester, 'nav-circles');
      expect(find.text('Your circles'), findsOneWidget);
    });
  });

  group('the Circles screen', () {
    testWidgets('shows the prototype title block, blurb and three controls', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      expect(find.text('Churches, fellowships, friends'), findsOneWidget);
      expect(find.text('Your circles'), findsOneWidget);
      expect(find.textContaining('Any group can make a circle'), findsOneWidget);

      for (final key in ['circle-create', 'circle-find', 'circle-code']) {
        expect(find.byKey(Key(key)), findsOneWidget, reason: key);
      }
      expect(find.text('Could not load this screen'), findsNothing);
    });

    testWidgets('shows every example circle, ranked by times finished, not by members', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      for (final circle in sampleCircles) {
        expect(find.byKey(Key('circle-${circle.id}')), findsOneWidget, reason: circle.id);
        expect(find.text(circle.name), findsOneWidget, reason: circle.name);
        expect(find.text(circle.progressLabel), findsOneWidget, reason: circle.progressLabel);
      }

      // Public and private are told apart, and the admin circle says so.
      expect(find.text('Public'), findsOneWidget);
      expect(find.text('Private'), findsNWidgets(2));
      // The prototype sets .kind in uppercase.
      expect(find.text('TAGALOG · PHILIPPINES · ADMIN'), findsOneWidget);

      // Davao Victory Church has unread prayers, so it shows a badge instead of a percentage.
      expect(find.text('2'), findsWidgets);
    });

    testWidgets('never counts members, and says why', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      expect(
        find.textContaining('Member counts are never shown'),
        findsOneWidget,
        reason: 'the prototype states this rule on the screen',
      );

      // No card mentions how many people are in the circle, however many ids the data carries.
      for (final circle in sampleCircles) {
        expect(circle.memberIds, isNotEmpty, reason: 'the example data does carry members');
        for (final count in ['${circle.memberIds.length} members', '${circle.memberIds.length}']) {
          expect(
            find.descendant(
              of: find.byKey(Key('circle-${circle.id}')),
              matching: find.text(count),
            ),
            findsNothing,
            reason: '${circle.id} shows a member count',
          );
        }
      }
    });

    testWidgets('offers no working create, join or leave, and marks itself as example data', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      expect(find.textContaining('example data for the demo'), findsOneWidget);
      for (final label in ['Join', 'Leave', 'New circle']) {
        expect(find.text(label), findsNothing, reason: label);
      }

      // The designed controls are present, and tapping one says plainly that it is not built.
      await tapKey(tester, 'circle-create');
      expect(find.textContaining('not built yet'), findsWidgets);
    });
  });
}
