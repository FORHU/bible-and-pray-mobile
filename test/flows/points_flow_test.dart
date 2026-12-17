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

  testWidgets('with nothing downloaded, your offline books say where to download', (tester) async {
    await startApp(tester);
    await goToRoute(tester, '/points');
    await tester.ensureVisible(find.text('Your offline books'));

    expect(find.text('0 downloaded'), findsOneWidget);
    expect(find.text("Download a book's voices from its page in the Bible tab to listen without internet."), findsOneWidget);
  });

  testWidgets('your offline books are the ones saved on this device', (tester) async {
    await startApp(tester);
    await services.library.download('ruth', 'en-asv');
    await goToRoute(tester, '/points');
    await tester.ensureVisible(find.text('Your offline books'));

    expect(find.byKey(const Key('offline-ruth')), findsOneWidget);
    expect(find.text('1 downloaded'), findsOneWidget);
    await tapKey(tester, 'offline-ruth');
    expect(find.text('Ruth'), findsWidgets);
    expect(find.byKey(const Key('remove-download')), findsOneWidget);
  });
}
