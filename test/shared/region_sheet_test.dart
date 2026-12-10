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
}
