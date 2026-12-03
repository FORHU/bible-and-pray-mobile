import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('buying a pack adds points (demo, no charge)', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-points');
    expect(find.text('1,240'), findsOneWidget);

    await tapKey(tester, 'pack-500');

    expect(find.text('1,740'), findsOneWidget);
    expect(find.text('+500 points (demo)'), findsOneWidget);
    expect(find.text('Bought 500 points'), findsOneWidget);
  });

  testWidgets('your offline books are listed with whether they are on this device', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-points');

    await tester.ensureVisible(find.text('Your offline books'));
    expect(find.text('Your offline books'), findsOneWidget);
    expect(find.byKey(const Key('owned-matthew')), findsOneWidget);

    await tapKey(tester, 'owned-matthew');
    expect(find.text('Matthew'), findsWidgets);
    expect(find.byKey(const Key('download-book')), findsOneWidget);
  });
}
