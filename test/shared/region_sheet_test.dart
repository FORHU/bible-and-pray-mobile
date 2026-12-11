import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/shared/locale/app_locale.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../flows/helpers.dart';

void main() {
  testWidgets(
    'the country field is collapsed, opens a searchable picker, and updates after choosing',
    (tester) async {
      await startApp(tester);
      await tapKey(tester, 'top-bar-region');

      expect(find.text('Philippines'), findsOneWidget);
      expect(
        find.byKey(const Key('region-JP')),
        findsNothing,
        reason: 'the full country list is not shown inline any more',
      );

      await tapKey(tester, 'region-country-field');
      expect(find.byKey(const Key('country-picker-search')), findsOneWidget);
      expect(
        find.byKey(const Key('region-JP')),
        findsNothing,
        reason: 'Japan is far down the unfiltered, lazily built list',
      );

      await enterField(tester, 'country-picker-search', 'Japan');
      expect(find.byKey(const Key('region-JP')), findsOneWidget);
      expect(find.byKey(const Key('region-PH')), findsNothing);

      await tapKey(tester, 'region-JP');
      expect(find.text('Philippines'), findsNothing);
      expect(find.text('Japan'), findsOneWidget);
    },
  );

  testWidgets('searching for a country that does not exist shows the empty message', (
    tester,
  ) async {
    await startApp(tester);
    await tapKey(tester, 'top-bar-region');
    await tapKey(tester, 'region-country-field');

    await enterField(tester, 'country-picker-search', 'Atlantis');

    expect(find.text('No countries match your search.'), findsOneWidget);
  });

  testWidgets(
    'the interface-language field is collapsed, opens a picker with all five languages, and updates after choosing',
    (tester) async {
      await startApp(tester);
      final bibleLanguageBefore = services.bible.language;
      await tapKey(tester, 'top-bar-region');

      expect(
        find.descendant(
          of: find.byKey(const Key('region-interface-language-field')),
          matching: find.text('English'),
        ),
        findsOneWidget,
        reason: 'the collapsed field shows the current interface language',
      );
      expect(
        find.byKey(const Key('interface-lang-ko')),
        findsNothing,
        reason: 'the full interface-language list is not shown inline any more',
      );

      await tapKey(tester, 'region-interface-language-field');
      for (final value in AppLocale.values) {
        expect(find.byKey(Key('interface-lang-${value.code}')), findsOneWidget);
      }

      await tapKey(tester, 'interface-lang-ko');
      await settle(tester);

      expect(services.locale.language, AppLocale.korean);
      expect(
        services.bible.language,
        bibleLanguageBefore,
        reason: 'choosing an interface language must never move the Bible reading language',
      );
    },
  );
}
