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

  testWidgets('downloading a book costs 10 points and marks it saved', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-points');

    await tapKey(tester, 'download-Exodus');

    expect(find.text('1,230'), findsOneWidget);
    expect(find.text('Exodus saved for offline listening'), findsOneWidget);
    expect(find.text('Downloaded Exodus'), findsOneWidget);
  });

  testWidgets('finished Bibles can be downloaded too', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-points');

    expect(find.textContaining('Finished Bibles can be downloaded too'), findsOneWidget);
  });
}
