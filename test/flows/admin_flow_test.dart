import 'package:biblenprayer/app/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('Home opens the admin report queue, most reports first', (tester) async {
    await startApp(tester);

    await tapText(tester, 'Admin: report queue');

    expect(find.text('Report queue'), findsOneWidget);
    expect(find.text('to review'), findsOneWidget);
    expect(find.text('Genesis 1:7'), findsOneWidget);
    expect(find.text('Not the Bible verse ×3'), findsOneWidget);
    expect(find.text('Read by Grace Lim · Bethesda Chapel'), findsOneWidget);
  });

  testWidgets('removing a recording reopens its verse', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Admin: report queue');

    await tapText(tester, 'Remove, reopen verse');

    expect(find.text('Genesis 1:7 removed. The verse is open again.'), findsOneWidget);
    expect(find.text('Removed · verse reopened'), findsOneWidget);
    expect(services.bible.openReports, 3);
    expect(services.bible.readingOf(7), isNull);

    await tapKey(tester, 'nav-bible');
    await tapText(tester, 'Genesis');
    expect(find.text('Read Genesis 1:7'), findsOneWidget);
  });

  testWidgets('keeping a recording closes its report', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Admin: report queue');

    await tapText(tester, 'Keep');

    expect(find.text('Genesis 1:7 kept'), findsOneWidget);
    expect(find.text('Kept'), findsOneWidget);
    expect(services.bible.readingOf(7), isNotNull);
  });
}
