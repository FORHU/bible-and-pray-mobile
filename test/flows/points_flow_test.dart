import 'package:biblenprayer/app/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('buying a pack adds points (demo, no charge)', (tester) async {
    await startApp(tester);
    await goToRoute(tester, '/points');
    expect(find.text('1,240'), findsOneWidget);

    await tapKey(tester, 'pack-500');

    expect(find.text('1,740'), findsOneWidget);
    expect(find.text('+500 points (demo)'), findsOneWidget);
    expect(find.text('Bought 500 points'), findsOneWidget);
  });

  testWidgets('your offline books are the ones saved on this device', (tester) async {
    await startApp(tester);
    await goToRoute(tester, '/points');
    await tester.ensureVisible(find.text('Your offline books'));
    expect(find.text("Download a book's voices from its page in the Bible tab to listen without internet."), findsOneWidget);

    await services.library.download('matthew', 'en-asv');
    await settle(tester);

    expect(find.byKey(const Key('offline-matthew')), findsOneWidget);
    expect(find.text('1 downloaded'), findsOneWidget);
    await tapKey(tester, 'offline-matthew');
    expect(find.text('Matthew'), findsWidgets);
    expect(find.byKey(const Key('remove-download')), findsOneWidget);
  });
}
