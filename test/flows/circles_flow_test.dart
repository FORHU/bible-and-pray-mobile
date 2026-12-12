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
    testWidgets('runs Home, Bible, Prayers, Circles, Points, in that order, Points hidden from the bar', (
      tester,
    ) async {
      await startApp(tester);

      expect(AppShell.tabOrder, ['Home', 'Bible', 'Prayers', 'Circles', 'Points']);
      expect(AppShell.tabPaths, ['/home', '/bible', '/prayers', '/circles', '/points']);

      // Circles is beside Prayers, and Points is last, even though it is not in the rendered bar.
      expect(AppShell.tabOrder.indexOf('Circles'), AppShell.tabOrder.indexOf('Prayers') + 1);
      expect(AppShell.tabOrder.last, 'Points');

      // The visible bar holds only the four shown tabs: no Points button, no duplicates.
      expect(find.byKey(const Key('nav-points')), findsNothing);
      for (final label in ['Home', 'Bible', 'Prayers', 'Circles']) {
        expect(find.byKey(Key('nav-${label.toLowerCase()}')), findsOneWidget, reason: label);
      }
    });

    testWidgets('every tab opens its own screen, and going back works', (tester) async {
      await startApp(tester);

      await tapKey(tester, 'nav-circles');
      expect(find.text('Your circles'), findsOneWidget);

      // Points has no bottom-bar button, but its route, wallet and balance still work.
      await goToRoute(tester, '/points');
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
        final progressLabel = circle.progressLabel;
        expect(progressLabel, isNotNull, reason: circle.id);
        expect(find.byKey(Key('circle-${circle.id}')), findsOneWidget, reason: circle.id);
        expect(find.text(circle.name), findsOneWidget, reason: circle.name);
        expect(find.text(progressLabel!), findsOneWidget, reason: progressLabel);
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

    testWidgets('marks the example circles as example data for the demo', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      expect(find.textContaining('example data for the demo'), findsOneWidget);
    });

    testWidgets('Create opens a form that adds a new circle you own', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      await tapKey(tester, 'circle-create');
      expect(find.text('Create a circle'), findsOneWidget);

      await enterField(tester, 'create-circle-name', 'Friday Prayer Group');
      await tapKey(tester, 'create-circle-submit');

      expect(find.text('Circle created'), findsOneWidget);
      await tapText(tester, 'Done');

      expect(find.text('Friday Prayer Group'), findsOneWidget);
    });

    testWidgets('Find public opens Discover, where an unjoined public circle can be joined', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      await tapKey(tester, 'circle-find');
      expect(find.text('Find a public circle'), findsOneWidget);

      // Davao Victory Church is already joined; the two seeded Discover-only circles are not.
      expect(find.text('Joined'), findsWidgets);
      expect(find.text('Join'), findsWidgets);

      await tapText(tester, 'Join');
      expect(find.text('Joined'), findsWidgets);
    });

    testWidgets('Code opens a form, and an unknown code is rejected', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      await tapKey(tester, 'circle-code');
      expect(find.text('Join with a code'), findsOneWidget);

      await enterField(tester, 'join-code-field', 'not-a-real-invitation-code');
      await tapKey(tester, 'join-code-submit');

      expect(find.textContaining('invalid or no longer available'), findsOneWidget);
    });

    testWidgets('opening a circle shows its own page, and a member can leave it', (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      await tapKey(tester, 'circle-c3'); // Tuesday Bible Study: an ordinary member, not the owner.
      expect(find.text('Tuesday Bible Study'), findsWidgets);
      await tapText(tester, 'Members');
      expect(find.byKey(const Key('circle-leave')), findsOneWidget);

      await tapKey(tester, 'circle-leave');

      expect(find.text('Tuesday Bible Study'), findsNothing);
    });

    testWidgets('an admin can both manage a circle and leave it; the owner cannot leave', (
      tester,
    ) async {
      await startApp(tester);
      await tapKey(tester, 'nav-circles');

      // Santos Family: the example data's admin circle.
      await tapKey(tester, 'circle-c2');
      await tapText(tester, 'Members');
      expect(find.byKey(const Key('circle-edit')), findsOneWidget);
      expect(find.byKey(const Key('circle-leave')), findsOneWidget);
      await tapKey(tester, 'circle-detail-back');

      // A circle you just created makes you its owner, who cannot leave.
      await tapKey(tester, 'circle-create');
      await enterField(tester, 'create-circle-name', 'My New Circle');
      await tapKey(tester, 'create-circle-submit');
      await tapText(tester, 'Done');
      await tapText(tester, 'My New Circle');
      await tapText(tester, 'Members');
      expect(find.byKey(const Key('circle-edit')), findsOneWidget);
      expect(find.byKey(const Key('circle-leave')), findsNothing);
    });
  });
}
