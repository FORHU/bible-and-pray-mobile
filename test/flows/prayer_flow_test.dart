import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// Mock services where only two of your three example requests are open, so you can post one.
Services _withTwoOpenRequests() => Services(
  authRepository: MockAuthRepository(),
  tokenStore: MemoryTokenStore(),
  bibleRepository: MockBibleRepository(latency: Duration.zero),
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: MockPrayerRepository(latency: Duration.zero, myRequestCount: 2),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

void main() {
  testWidgets('praying for someone on the prayer wall', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    expect(find.text('4 open requests'), findsOneWidget);
    expect(find.text('23 / 100'), findsOneWidget);

    await tapText(tester, 'Healing for my 6-year-old daughter');
    expect(find.text('Voice prayers'), findsOneWidget);
    expect(find.text('Pray for them'), findsOneWidget);

    await recordFor(tester, const Duration(seconds: 5));
    await tapText(tester, 'Send my prayer');
    expect(find.text('Prayer sent'), findsOneWidget);

    await tapText(tester, 'Done');
    expect(find.text('You prayed'), findsOneWidget);
    expect(find.text('24 / 100'), findsOneWidget);
  });

  testWidgets('written requests show their text on the wall', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    expect(find.text('Written request'), findsNWidgets(2));
    expect(
      find.text('I have a job interview this Friday. My family depends on it. Pray for calm and wisdom.'),
      findsOneWidget,
    );
  });

  testWidgets('a full request closes recording but you can still listen', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Full · listen');

    expect(find.textContaining('This request is full.', findRichText: true), findsOneWidget);
    expect(find.text('Pray for them'), findsNothing);
    expect(find.text('+ 96 more prayers'), findsOneWidget);
  });

  testWidgets('with 3 requests open, Ask for prayer explains the limit', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Ask for prayer');

    expect(find.text('You have 3 open requests'), findsOneWidget);
    expect(find.text('What can we pray for?'), findsNothing);
    await tapText(tester, 'OK');
    expect(find.text('You have 3 open requests'), findsNothing);
  });

  testWidgets('asking for prayer in writing posts it at the top of the wall', (tester) async {
    await startApp(tester, using: _withTwoOpenRequests());
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Ask for prayer');
    expect(find.text('What can we pray for?'), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'Healing for my mother');
    await tapText(tester, 'Text');
    await tester.enterText(find.byType(EditableText).last, 'She has surgery on Monday.');
    await tester.pump();
    expect(find.text('26 / 400'), findsOneWidget);

    await tapText(tester, 'Post request');
    expect(find.text('Request posted'), findsOneWidget);

    await tapText(tester, 'Done');
    expect(find.text('Healing for my mother'), findsOneWidget);
    expect(find.text('She has surgery on Monday.'), findsOneWidget);
    expect(find.text('5 open requests'), findsOneWidget);
  });

  testWidgets('a voice request needs a title and a recording before it can be posted', (tester) async {
    await startApp(tester, using: _withTwoOpenRequests());
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'Ask for prayer');

    await recordFor(tester, const Duration(seconds: 3));
    await tapText(tester, 'Post request');

    expect(find.text('Request posted'), findsNothing);
  });

  testWidgets('For me plays the new prayers across your requests', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    expect(find.text('3 of 3 open requests'), findsOneWidget);

    await tapText(tester, 'Play 4 new prayers');

    expect(services.prayers.newPrayerCount, 0);
    expect(find.textContaining('Prayer from'), findsWidgets);
    services.player.stop();
  });

  testWidgets('God answered, then a love gift split among everyone who prayed', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');

    await tapText(tester, 'Healing for my 6-year-old daughter');
    expect(find.text('Your request'), findsOneWidget);
    expect(find.text('people prayed for you'), findsOneWidget);

    await tapText(tester, 'God answered');
    expect(find.text('Praise God! You can now send a love gift.'), findsOneWidget);

    await tapText(tester, 'Love gift');
    expect(find.text('Thank the 23 people who prayed'), findsOneWidget);
    expect(find.text('13 points'), findsOneWidget);

    await tapText(tester, 'Send 300 points');
    expect(find.text('Thank you sent'), findsOneWidget);
    expect(services.points.balance, 940);

    await tapText(tester, 'Done');
    expect(find.text('Gift sent'), findsOneWidget);
  });

  testWidgets('Pray again reposts a past request as its next round', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'History');
    expect(find.text('Prayer history'), findsOneWidget);
    expect(find.text('Still praying'), findsOneWidget);

    await tapKey(tester, 'pray-again-h1');
    expect(find.text('Post it for another 24 hours'), findsOneWidget);
    expect(find.text('Pray again · round 4'), findsOneWidget);

    await tapText(tester, 'Post again');
    expect(find.text('Round 4 is on the wall'), findsOneWidget);

    await tapText(tester, 'Done');
    expect(find.text('Posted today'), findsOneWidget);
    expect(find.text('On the wall now'), findsOneWidget);

    await tapText(tester, 'Wall');
    expect(find.text('You · Davao, Philippines · round 4'), findsOneWidget);
  });

  testWidgets('a love gift for an answered past request thanks everyone who prayed', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'History');

    await tapText(tester, 'Love gift');

    expect(find.text('Love gift · Lose weight this year'), findsOneWidget);
    expect(find.text('Thank the 38 people who prayed'), findsOneWidget);
    expect(find.text('7 points'), findsOneWidget);

    await tapKey(tester, 'gift-1000');
    expect(find.text('26 points'), findsOneWidget);
    expect(find.text('Send 1000 points'), findsOneWidget);
  });
}
