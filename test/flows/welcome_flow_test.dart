import 'package:biblenprayer/app/services.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('creating an account on the welcome screen opens Home', (tester) async {
    await startApp(tester, signedIn: false);
    expect(find.text('Read the Word together'), findsOneWidget);

    await tapText(tester, 'Create new account');
    await enterField(tester, 'auth-name', 'Ruth Martin');
    await enterField(tester, 'auth-email', 'ruth@example.com');
    await enterField(tester, 'auth-password', 'password1');
    await tapKey(tester, 'auth-submit');

    expect(find.text('RM'), findsWidgets);
    expect(find.text('Today’s journey'), findsOneWidget);
    expect(find.text('The Lord is my shepherd, I lack nothing.'), findsOneWidget);
    expect(find.text('Psalm 23:1 · Read by Kim Ji-hoon, Seoul'), findsOneWidget);
    expect(find.text('Faithful Reader'), findsOneWidget);
    expect(find.text('11 of 66'), findsOneWidget);
    expect(find.text('14 books'), findsOneWidget);
    expect(find.text('Language race'), findsOneWidget);
    expect(find.text('2,565×'), findsOneWidget);
    expect(find.text('Round 201 is 27% voiced'), findsOneWidget);
    expect(find.text('Onnuri Church, Seoul'), findsOneWidget);
  });

  testWidgets('the social buttons sign in as the example account', (tester) async {
    await startApp(tester, signedIn: false);
    await tester.tap(find.bySemanticsLabel('Continue with Google'));
    await settle(tester);
    expect(find.text('Today’s journey'), findsOneWidget);
    expect(services.session.isExample, isTrue);
  });

  testWidgets('"Read a verse" on Home opens the next open verse in Genesis 1', (tester) async {
    await startApp(tester);

    await tapText(tester, 'Read a verse');

    expect(find.text('Genesis 1:12 · English · NIV'), findsOneWidget);
    expect(find.text('This verse is yours to read.'), findsOneWidget);
  });

  testWidgets('the bottom bar switches between the four tabs', (tester) async {
    await startApp(tester);

    await tapKey(tester, 'nav-bible');
    expect(find.text('The Bible, read by all of us'), findsOneWidget);

    await tapKey(tester, 'nav-prayers');
    expect(find.text('Someone needs your voice'), findsOneWidget);

    await tapKey(tester, 'nav-points');
    expect(find.text('Add points'), findsOneWidget);

    await tapKey(tester, 'nav-home');
    expect(find.text('Today’s journey'), findsOneWidget);
  });

  testWidgets('photo pills show their whole label when there is room', (tester) async {
    await startApp(tester);
    final label = tester.renderObject<RenderParagraph>(find.text('Verse of the day'));
    expect(label.didExceedMaxLines, isFalse);
  });

  testWidgets('the "Prayers for you" tile on Home opens For me', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Prayers for you');
    expect(find.text('Your prayer requests'), findsOneWidget);
    expect(find.text('Play 4 new prayers'), findsOneWidget);
  });
}
