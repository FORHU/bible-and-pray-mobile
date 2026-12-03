import 'package:biblenprayer/app/app.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/bible/models/reading.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

String _id(String reference) => services.bible.reportQueue.firstWhere((r) => r.reference == reference).id;

void main() {
  testWidgets('Home opens the moderation queue: flagged voice-overs with their reasons and notes', (tester) async {
    await startApp(tester);

    await tapText(tester, 'Admin: report queue');

    expect(find.text('Report queue'), findsOneWidget);
    expect(find.text('to review'), findsOneWidget);
    expect(find.text('Genesis 1:7'), findsOneWidget);
    expect(find.text('Incorrect verse reading ×2'), findsOneWidget);
    expect(find.text('“Music plays over the reading”'), findsOneWidget);
    expect(find.text('Flagged for review'), findsWidgets);
  });

  testWidgets('removing a voice-over reopens its verse', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Admin: report queue');
    final id = _id('Genesis 1:7');

    await tester.ensureVisible(find.byKey(Key('report-$id')));
    await tester.tap(find.descendant(of: find.byKey(Key('report-$id')), matching: find.text('Remove, reopen verse')));
    await settle(tester);

    expect(find.text('Genesis 1:7 removed. The verse is open again.'), findsOneWidget);
    expect(find.text('Removed · verse reopened'), findsOneWidget);
    expect(services.bible.openReports, 2);

    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');
    await tapKey(tester, 'chapter-1');
    expect(find.text('Voice Genesis 1:7'), findsOneWidget);
  });

  testWidgets('keeping a voice-over closes its review and it stays up', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Admin: report queue');
    final id = _id('Genesis 1:7');

    await tester.ensureVisible(find.byKey(Key('report-$id')));
    await tester.tap(find.descendant(of: find.byKey(Key('report-$id')), matching: find.text('Keep')));
    await settle(tester);

    expect(find.text('Genesis 1:7 kept'), findsOneWidget);
    expect(find.text('Kept'), findsOneWidget);
    expect(services.bible.reportById(id).status, VoiceOverStatus.approved);
  });

  testWidgets('a moderator can start a review first', (tester) async {
    await startApp(tester);
    await tapText(tester, 'Admin: report queue');
    final id = _id('Genesis 1:7');

    await tester.ensureVisible(find.byKey(Key('report-$id')));
    await tester.tap(find.descendant(of: find.byKey(Key('report-$id')), matching: find.text('Start review')));
    await settle(tester);

    expect(services.bible.reportById(id).status, VoiceOverStatus.underReview);
  });

  testWidgets('a reader without a staff role does not see the queue', (tester) async {
    final auth = MockAuthRepository()..seed(email: 'ruth@example.com', password: 'password1');
    services = Services.mock(latency: Duration.zero, auth: auth);
    await services.session.signIn(email: 'ruth@example.com', password: 'password1');
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BibleNPrayerApp());
    await settle(tester);

    expect(find.text('Admin: report queue'), findsNothing);
    expect(services.bible.reportQueue, isEmpty);
  });
}
