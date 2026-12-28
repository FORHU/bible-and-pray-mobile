import 'package:biblenprayer/app/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('creating an account on the welcome screen opens Home', (
    tester,
  ) async {
    await startApp(tester, signedIn: false);
    expect(find.text('Read the Word together'), findsOneWidget);

    await tapText(tester, 'Create new account');
    await enterField(tester, 'auth-name', 'Ruth Martin');
    await enterField(tester, 'auth-email', 'ruth@example.com');
    await enterField(tester, 'auth-password', 'password1');
    await tapKey(tester, 'auth-submit');

    expect(find.text('RM'), findsWidgets);
    expect(find.text('Today’s journey'), findsOneWidget);
    expect(
      find.text('Jehovah is my shepherd; I shall not want.'),
      findsOneWidget,
    );
    expect(
      find.text('Psalms 23:1 · Read by Kim Ji-hoon · Seoul'),
      findsOneWidget,
    );
    expect(find.text('Faithful Reader'), findsOneWidget);
    expect(find.text('11 of 66'), findsOneWidget);
    expect(find.text('14 books'), findsOneWidget);
    expect(find.text('Language race'), findsOneWidget);
    // Rounds are counted from real voices: nothing is finished yet, so all three are in round 1.
    expect(find.text('0×'), findsNWidgets(3));
    expect(find.text('Round 1 is 27% voiced'), findsOneWidget);
    expect(find.text('Onnuri Church, Seoul'), findsOneWidget);
  });

  testWidgets('social buttons use the example account in mock mode', (
    tester,
  ) async {
    await startApp(tester, signedIn: false);
    expect(services.isMockMode, isTrue);
    await tester.tap(find.bySemanticsLabel('Continue with Google'));
    await settle(tester);
    expect(find.text('Today’s journey'), findsOneWidget);
    expect(services.session.isExample, isTrue);
  });

  testWidgets('social sign-in is unavailable in live mode without signing in', (
    tester,
  ) async {
    await startApp(tester, signedIn: false, using: Services.live());

    for (final label in [
      'Continue with Apple',
      'Continue with Google',
      'Continue with Facebook',
    ]) {
      await tester.tap(find.bySemanticsLabel(label));
      await settle(tester);
      expect(
        find.text(
          'Social sign-in is not available yet. Use your email and password.',
        ),
        findsOneWidget,
      );
      expect(services.session.signedIn, isFalse);
      expect(services.session.isExample, isFalse);
    }
  });

  testWidgets(
    '"Read a verse" on Home opens the first book you have not voiced yet',
    (tester) async {
      await startApp(tester);
      expect(
        find.text('Start with Genesis: pick any open verse.'),
        findsNothing,
      );
      expect(find.textContaining('Genesis is next for you'), findsOneWidget);

      await tapText(tester, 'Read a verse');

      expect(find.text('Genesis 1'), findsOneWidget);
      expect(find.text('Next in line. Tap to voice it.'), findsOneWidget);
    },
  );

  testWidgets('the bottom bar switches between the four tabs', (tester) async {
    await startApp(tester);

    await tapKey(tester, 'nav-bible');
    expect(find.text('The Bible, read by all of us'), findsOneWidget);

    await tapKey(tester, 'nav-prayers');
    expect(find.text('Someone needs your voice'), findsOneWidget);

    await goToRoute(tester, '/points');
    expect(find.text('Add points'), findsOneWidget);

    await tapKey(tester, 'nav-home');
    expect(find.text('Today’s journey'), findsOneWidget);
  });

  testWidgets('photo pills show their whole label when there is room', (
    tester,
  ) async {
    await startApp(tester);
    // The verse of the day is a compact bar with no pill of its own now, so this reads a
    // journey tile's pill instead.
    final label = tester.renderObject<RenderParagraph>(find.text('1 min'));
    expect(label.didExceedMaxLines, isFalse);
  });

  testWidgets('the "Prayers for you" tile on Home opens For me', (
    tester,
  ) async {
    await startApp(tester);
    await tapText(tester, 'Prayers for you');
    expect(find.text('Your prayer requests'), findsOneWidget);
    expect(find.text('Play 4 new prayers'), findsOneWidget);
  });
}
