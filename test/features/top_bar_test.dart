import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/shared/locale/app_locale.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../flows/helpers.dart';

void main() {
  setUp(() {
    services = Services.mock(latency: Duration.zero);
  });

  testWidgets('the region button badge sits outside the circular flag clip', (tester) async {
    await startApp(tester);

    final badge = find.descendant(of: find.byKey(const Key('top-bar-region')), matching: find.text('EN'));
    expect(badge, findsOneWidget, reason: 'the language badge must still be present, not clipped away');

    final outerStack = tester.widget<Stack>(find.ancestor(of: badge, matching: find.byType(Stack)).first);
    expect(
      outerStack.clipBehavior,
      Clip.none,
      reason: 'the badge sits partly outside the circular flag background; its Stack must not clip',
    );
  });

  testWidgets('the badge tracks the interface language, and changes immediately when it changes', (tester) async {
    await startApp(tester);
    expect(find.descendant(of: find.byKey(const Key('top-bar-region')), matching: find.text('EN')), findsOneWidget);

    await services.locale.setLanguage(AppLocale.korean);
    await settle(tester);

    expect(
      find.descendant(of: find.byKey(const Key('top-bar-region')), matching: find.text('KO')),
      findsOneWidget,
      reason: 'the badge must update as soon as the interface language changes, not stay stuck on the old code',
    );
    expect(find.descendant(of: find.byKey(const Key('top-bar-region')), matching: find.text('EN')), findsNothing);
  });

  testWidgets('the badge is independent of the Bible language: changing one never moves the other', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');

    await tapKey(tester, 'top-bar-region');
    await tapKey(tester, 'region-bible-language-field');
    await tapKey(tester, 'edition-de-tkw');
    await tapText(tester, 'Done');
    await settle(tester);

    expect(
      find.descendant(of: find.byKey(const Key('top-bar-region')), matching: find.text('EN')),
      findsOneWidget,
      reason: 'the interface language badge must not change just because the Bible reading language did',
    );
    expect(services.bible.language, 'Deutsch');
  });
}
