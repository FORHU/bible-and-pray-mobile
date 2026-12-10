import 'dart:async';

import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/bible/api/mock_bible_repository.dart';
import 'package:biblenprayer/features/circles/api/mock_circle_repository.dart';
import 'package:biblenprayer/features/library/api/mock_library_repository.dart';
import 'package:biblenprayer/features/library/offline/offline_library.dart';
import 'package:biblenprayer/features/points/api/mock_points_repository.dart';
import 'package:biblenprayer/features/prayers/api/mock_prayer_repository.dart';
import 'package:biblenprayer/features/prayers/components/request_card.dart';
import 'package:biblenprayer/features/prayers/components/prayer_voice_row.dart';
import 'package:biblenprayer/features/prayers/components/request_body.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:biblenprayer/shared/audio/playback.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:biblenprayer/shared/components/app_button.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// Mock services where only two of your three example requests are open, so you can post one.
Services _withTwoOpenRequests() => Services(
  authRepository: MockAuthRepository(),
  tokenStore: MemoryTokenStore(),
  bibleRepository: MockBibleRepository(latency: Duration.zero),
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: MockPrayerRepository(
    latency: Duration.zero,
    myRequestCount: 2,
  ),
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

Services _withPrayerRepository(
  MockPrayerRepository prayers, {
  PlaybackEngine? playback,
}) => Services(
  authRepository: MockAuthRepository(),
  tokenStore: MemoryTokenStore(),
  bibleRepository: MockBibleRepository(latency: Duration.zero),
  libraryRepository: MockLibraryRepository(latency: Duration.zero),
  offlineLibrary: MemoryOfflineLibrary(),
  prayerRepository: prayers,
  circleRepository: MockCircleRepository(latency: Duration.zero),
  pointsRepository: MockPointsRepository(latency: Duration.zero),
  playback: playback ?? SimulatedPlaybackEngine(),
  newRecorder: SimulatedRecorder.new,
);

void main() {
  testWidgets(
    'the wall exposes all pages newest first without duplicate requests',
    (tester) async {
      final repository = _ManyPagedWallRepository();
      await startApp(tester, using: _withPrayerRepository(repository));
      await tapKey(tester, 'nav-prayers');

      expect(find.text('Request 124'), findsOneWidget);
      expect(find.byType(RequestCard), findsNWidgets(50));
      for (var page = 2; page <= 3; page++) {
        await tapText(tester, 'Load more requests');
        await settle(tester);
      }

      final requests = tester
          .widgetList<RequestCard>(find.byType(RequestCard))
          .map((card) => card.request)
          .toList();
      expect(requests, hasLength(125));
      expect(requests.map((request) => request.id).toSet(), hasLength(125));
      expect(requests.first.id, 'request-124');
      expect(requests.last.id, 'request-0');
      expect(repository.requestedPages, [1, 2, 3]);
    },
  );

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

  testWidgets('the Filters button highlights and shows a count once a category filter is chosen, and the wall list reflects it', (
    tester,
  ) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    expect(find.text('Healing for my 6-year-old daughter'), findsOneWidget, reason: 'Health');
    expect(find.text('Job interview on Friday'), findsOneWidget, reason: 'Work');

    AppButton filtersButton() => tester.widget<AppButton>(find.byKey(const Key('prayer-filters-button')));
    expect(filtersButton().variant, AppButtonVariant.white, reason: 'no filter is active yet');
    expect(filtersButton().label, 'Filters');

    await tapKey(tester, 'prayer-filters-button');
    await tapText(tester, 'Health');
    await tapText(tester, 'Show requests');

    expect(filtersButton().variant, AppButtonVariant.dark, reason: 'a category filter is now active');
    expect(filtersButton().label, 'Filters 1');
    expect(find.text('Healing for my 6-year-old daughter'), findsOneWidget, reason: 'Health, kept');
    expect(find.text('Job interview on Friday'), findsNothing, reason: 'Work, filtered out');

    await tapKey(tester, 'prayer-filters-button');
    await tapText(tester, 'Clear');
    expect(filtersButton().variant, AppButtonVariant.white, reason: 'clearing drops the filter again');
    expect(find.text('Job interview on Friday'), findsOneWidget);
  });

  testWidgets(
    'More Prayers displays every response currently loaded for the request',
    (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'Healing for my 6-year-old daughter');
      final rowsBefore = find.byType(PrayerVoiceRow).evaluate().length;

      await tapText(tester, '+ 19 more prayers');

      final rowsAfter = find.byType(PrayerVoiceRow).evaluate().length;
      expect(rowsAfter - rowsBefore, 7);
    },
  );

  testWidgets(
    'More Prayers displays all 100 available recordings from two response pages',
    (tester) async {
      final repository = _ManyPrayerResponsesRepository();
      await startApp(tester, using: _withPrayerRepository(repository));
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'A request with 100 responses');
      final rowsBefore = find.byType(PrayerVoiceRow).evaluate().length;

      await tapText(tester, '+ 96 more prayers');
      await settle(tester);

      final rowsAfter = find.byType(PrayerVoiceRow).evaluate().length;
      expect(rowsAfter - rowsBefore, 100);
      expect(find.text('Contributor 99'), findsOneWidget);
      expect(repository.responsePageCalls, 2);
    },
  );

  testWidgets(
    'More Prayers retries a failed page and then displays all recordings',
    (tester) async {
      final repository = _ManyPrayerResponsesRepository()
        ..failNextSecondPage = true;
      await startApp(tester, using: _withPrayerRepository(repository));
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'A request with 100 responses');
      final rowsBefore = find.byType(PrayerVoiceRow).evaluate().length;
      await tapText(tester, '+ 96 more prayers');

      expect(
        find.text(
          'Could not load every prayer. Check your connection and retry.',
        ),
        findsOneWidget,
      );
      await tapText(tester, 'Retry');

      expect(find.text('Contributor 99'), findsOneWidget);
      final rowsAfter = find.byType(PrayerVoiceRow).evaluate().length;
      expect(rowsAfter - rowsBefore, 100);
      expect(repository.requestedPages, [1, 2, 1, 2]);
    },
  );

  testWidgets(
    'Prayer rows can play a retained local recording when the repository does not simulate missing audio',
    (tester) async {
      await startApp(
        tester,
        using: _withPrayerRepository(_LocalPathPrayerRepository()),
      );
      const clipPath = '/recordings/retained-prayer.wav';
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: PrayerVoiceRow(
              voice: const VoicePrayer(
                personId: 'local-response',
                seconds: 8,
                transcript: '',
                name: 'Jordan Lee',
                localPath: clipPath,
              ),
              playKey: 'local-response',
              requestTitle: 'Please pray for my family',
              waveSeed: 1,
            ),
          ),
        ),
      );

      expect(
        find.byKey(const Key('prayer-audio-unavailable-local-response')),
        findsNothing,
      );
      await tester.tap(find.bySemanticsLabel('Play prayer from Jordan Lee'));
      await tester.pump();
      expect(services.player.current?.item.localPath, clipPath);
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('Your voice request playback uses its retained local recording', (
    tester,
  ) async {
    await startApp(
      tester,
      using: _withPrayerRepository(_LocalPathPrayerRepository()),
    );
    const clipPath = '/recordings/my-request.wav';
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RequestBody(
            request: PrayerRequest(
              id: 'my-local-request',
              title: 'Please pray for my family',
              author: 'Jordan Lee',
              place: 'Davao',
              hoursLeft: 18,
              prayedCount: 0,
              transcript: '',
              voices: const [],
              requestSeconds: 8,
              isMine: true,
              requestAudioLocalPath: clipPath,
            ),
          ),
        ),
      ),
    );

    expect(
      find.byKey(const Key('request-audio-unavailable-my-local-request')),
      findsNothing,
    );
    await tester.tap(find.bySemanticsLabel('Play your request'));
    await tester.pump();
    expect(services.player.current?.item.localPath, clipPath);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets(
    'prayer submission disables repeat taps while the request is in flight',
    (tester) async {
      final repository = _InFlightPrayerRepository();
      await startApp(tester, using: _withPrayerRepository(repository));
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'Healing for my 6-year-old daughter');
      await recordFor(tester, const Duration(seconds: 5));

      await tapText(tester, 'Send my prayer');
      await tester.pump();
      final sending = find.textContaining('Sending');
      expect(sending, findsOneWidget);
      await tester.ensureVisible(sending);
      await tester.pump();
      await tester.tap(sending);
      await tester.pump();
      expect(repository.submissionCount, 1);

      repository.submission.complete();
      await settle(tester);
      expect(find.text('Prayer sent'), findsOneWidget);
    },
  );

  for (final recordAgain in [false, true]) {
    testWidgets('rate-limited Send can retry with recordAgain=$recordAgain', (
      tester,
    ) async {
      final repository = _InFlightPrayerRepository();
      await startApp(tester, using: _withPrayerRepository(repository));
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'Healing for my 6-year-old daughter');
      await recordFor(tester, const Duration(seconds: 3));
      await tapText(tester, 'Send my prayer');
      repository.submission.completeError(
        RateLimited(
          'Try again later.',
          null,
          clock.now().add(const Duration(seconds: 30)),
        ),
      );
      await settle(tester);
      final firstClip = repository.sentClip;
      final retained = find.textContaining('Your recording is still here');
      expect(retained, findsOneWidget);
      expect(find.textContaining('Send in 0:'), findsOneWidget);
      if (recordAgain) {
        await tapText(tester, 'Record again');
        expect(retained, findsNothing);
        await recordFor(tester, const Duration(seconds: 2));
        expect(retained, findsNothing);
        expect(find.textContaining('Send in 0:'), findsOneWidget);
      }
      await tapText(
        tester,
        tester.widget<Text>(find.textContaining('Send in 0:')).data!,
      );
      expect(repository.submissionCount, 1);
      await tester.pump(const Duration(seconds: 31));
      expect(repository.submissionCount, 1);
      repository.submission = Completer<void>();
      await tapText(tester, 'Send my prayer');
      expect(repository.submissionCount, 2);
      expect(identical(repository.sentClip, firstClip), !recordAgain);
      repository.submission.complete();
      await settle(tester);
      expect(find.text('Prayer sent'), findsOneWidget);
    });
  }

  testWidgets('written requests show their text on the wall', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    expect(find.text('Written request'), findsNWidgets(2));
    expect(
      find.text(
        'I have a job interview this Friday. My family depends on it. Pray for calm and wisdom.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a full request closes recording but you can still listen', (
    tester,
  ) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Full · listen');

    expect(
      find.textContaining('This request is full.', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Pray for them'), findsNothing);
    expect(find.text('+ 96 more prayers'), findsOneWidget);
  });

  testWidgets('with 3 requests open, Ask for prayer explains the limit', (
    tester,
  ) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Ask for prayer');

    expect(find.text('You have 3 open requests'), findsOneWidget);
    expect(find.text('What can we pray for?'), findsNothing);
    await tapText(tester, 'OK');
    expect(find.text('You have 3 open requests'), findsNothing);
  });

  testWidgets('asking for prayer in writing posts it at the top of the wall', (
    tester,
  ) async {
    await startApp(tester, using: _withTwoOpenRequests());
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Ask for prayer');
    expect(find.text('What can we pray for?'), findsOneWidget);
    await enterField(tester, 'new-request-title', 'Healing for my mother');
    await enterField(tester, 'new-request-category', 'Health');
    await tester.pump(const Duration(milliseconds: 300));
    await enterField(tester, 'new-request-body', 'She has surgery on Monday.');
    await tester.pump();
    expect(find.text('26 / 400'), findsOneWidget);

    await tapText(tester, 'Post request');
    expect(find.text('Request posted'), findsOneWidget);

    await tapText(tester, 'Done');
    expect(find.text('Healing for my mother'), findsOneWidget);
    expect(find.text('She has surgery on Monday.'), findsOneWidget);
    expect(find.text('5 open requests'), findsOneWidget);
    expect(
      find.text('Your request'),
      findsOneWidget,
      reason: 'your own card shows a status tag instead of a Pray button',
    );
  });

  testWidgets('Health is pre-selected as the category, matching the artifact, and a request can post without changing it', (
    tester,
  ) async {
    await startApp(tester, using: _withTwoOpenRequests());
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Ask for prayer');
    expect(
      find.descendant(of: find.byKey(const Key('new-request-category')), matching: find.text('Health')),
      findsOneWidget,
      reason: 'Health, the first category, is selected by default',
    );
    await enterField(tester, 'new-request-title', 'Healing for my mother');
    await tester.pump(const Duration(milliseconds: 300));
    await enterField(tester, 'new-request-body', 'She has surgery on Monday.');
    await tester.pump();

    await tapText(tester, 'Post request');
    expect(find.text('Request posted'), findsOneWidget, reason: 'the default category is enough to post, with no category error ever shown');
  });

  testWidgets('tapping another category chip changes the selected category', (tester) async {
    await startApp(tester, using: _withTwoOpenRequests());
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Ask for prayer');
    await enterField(tester, 'new-request-title', 'Wisdom for a decision');
    await tester.pump(const Duration(milliseconds: 300));
    await enterField(tester, 'new-request-body', 'A big decision at work.');
    await tester.pump();

    await tapText(tester, 'Work');
    expect(
      find.descendant(of: find.byKey(const Key('new-request-category')), matching: find.text('Work')),
      findsOneWidget,
    );

    await tapText(tester, 'Post request');
    expect(find.text('Request posted'), findsOneWidget);
  });

  testWidgets('every category is offered when asking for prayer, even ones no open request currently uses', (
    tester,
  ) async {
    await startApp(tester, using: _withTwoOpenRequests());
    await tapKey(tester, 'nav-prayers');

    await tapText(tester, 'Ask for prayer');
    for (final category in kPrayerCategories) {
      expect(find.text(category), findsAtLeastNWidgets(1), reason: '$category should always be offered, not only categories already on the wall');
    }
  });

  testWidgets(
    'written text and voice are each optional, but Post is blocked until at least one is given',
    (tester) async {
      await startApp(tester, using: _withTwoOpenRequests());
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'Ask for prayer');

      await tapText(tester, 'Post request');
      expect(find.text('Request posted'), findsNothing);

      await enterField(tester, 'new-request-title', 'Wisdom for a decision');
      await tester.pump(const Duration(milliseconds: 300));
      await tapText(tester, 'Post request');
      expect(find.text('Write a request or record your voice.'), findsOneWidget);
      expect(find.text('Request posted'), findsNothing);

      await enterField(tester, 'new-request-body', 'A big decision at work.');
      await tester.pump();
      expect(find.text('Write a request or record your voice.'), findsNothing);

      await tapText(tester, 'Post request');
      expect(find.text('Request posted'), findsOneWidget);
    },
  );

  testWidgets(
    'a voice recording alone, with no written text, posts successfully',
    (tester) async {
      await startApp(tester, using: _withTwoOpenRequests());
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'Ask for prayer');

      await enterField(tester, 'new-request-title', 'Peace before a trial');
      await tester.pump(const Duration(milliseconds: 300));
      await recordFor(tester, const Duration(seconds: 3));

      await tapText(tester, 'Post request');
      expect(find.text('Write a request or record your voice.'), findsNothing);
      expect(find.text('Request posted'), findsOneWidget);
    },
  );

  testWidgets(
    'a written request and a voice recording together are both kept and both shown',
    (tester) async {
      await startApp(tester, using: _withTwoOpenRequests());
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'Ask for prayer');

      await enterField(tester, 'new-request-title', 'Healing for my mother');
      await tester.pump(const Duration(milliseconds: 300));
      await enterField(tester, 'new-request-body', 'She has surgery on Monday.');
      await tester.pump();
      await recordFor(tester, const Duration(seconds: 3));

      await tapText(tester, 'Post request');
      expect(find.text('Request posted'), findsOneWidget);

      await tapText(tester, 'Done');
      await tapText(tester, 'For me');
      await tapText(tester, 'Healing for my mother');
      expect(find.text('She has surgery on Monday.'), findsOneWidget);
    },
  );

  testWidgets('For me plays the new prayers across your requests', (
    tester,
  ) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    expect(find.text('3 of 3 open requests'), findsOneWidget);

    await tapText(tester, 'Play 4 new prayers');

    expect(services.prayers.newPrayerCount, 3);
    expect(find.textContaining('Prayer from'), findsWidgets);
    services.player.stop();
  });

  testWidgets('failed playback preserves the available prayer indication', (
    tester,
  ) async {
    await startApp(
      tester,
      using: _withPrayerRepository(
        MockPrayerRepository(latency: Duration.zero),
        playback: _FailingPlaybackEngine(),
      ),
    );
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');

    await tapText(tester, 'Play 4 new prayers');
    await settle(tester);

    expect(services.prayers.newPrayerCount, 4);
    expect(find.text('Play 4 new prayers'), findsOneWidget);
    services.player.stop();
  });

  testWidgets('opening a request does not clear available prayer indications', (
    tester,
  ) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    expect(services.prayers.newPrayerCount, 4);

    await tapText(tester, 'Healing for my 6-year-old daughter');

    expect(services.prayers.newPrayerCount, 4);
  });

  testWidgets('successful playback start clears only the prayer that started', (
    tester,
  ) async {
    await startApp(
      tester,
      using: _withPrayerRepository(
        MockPrayerRepository(latency: Duration.zero),
        playback: _StartedPlaybackEngine(),
      ),
    );
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');

    await tapText(tester, 'Play 4 new prayers');
    await tester.pump();

    expect(services.prayers.newPrayerCount, 3);
    expect(find.text('Play 3 new prayers'), findsOneWidget);
    services.player.stop();
  });

  testWidgets(
    'God answered, then a love gift split among everyone who prayed',
    (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'For me');

      await tapText(tester, 'Healing for my 6-year-old daughter');
      expect(find.text('Your request'), findsOneWidget);
      expect(find.text('people prayed for you'), findsOneWidget);

      await tapText(tester, 'God answered');
      expect(
        find.text('Request marked answered. Your replies are in History.'),
        findsOneWidget,
      );
      expect(find.text('Prayer history'), findsOneWidget);
      expect(find.text('Healing for my 6-year-old daughter'), findsOneWidget);
      final round = find.byKey(const Key('history-round-m1-1'));
      expect(tester.widget<ExpansionTile>(round).initiallyExpanded, isTrue);
      final loveGift = find.text('Love gift').first;
      await tester.ensureVisible(loveGift);
      await tester.pump();
      await tester.tap(loveGift);
      await settle(tester);
      await settle(tester);
      expect(find.text('Thank the 23 people who prayed'), findsOneWidget);
      expect(find.text('13 points'), findsOneWidget);

      await tapText(tester, 'Send 300 points');
      expect(find.text('Thank you sent'), findsOneWidget);
      expect(services.points.balance, 940);

      await tapText(tester, 'Done');
      expect(services.prayers.historyById('m1').gifted, isTrue);
      expect(find.text('Gift sent'), findsWidgets);
    },
  );

  testWidgets('For me reports when Mark as Answered fails', (tester) async {
    final repository = _AnsweredFailureRepository();
    await startApp(tester, using: _withPrayerRepository(repository));
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    await tapText(tester, 'Healing for my 6-year-old daughter');
    await tapText(tester, 'God answered');

    expect(
      find.text('Could not update this request. Try again.'),
      findsOneWidget,
    );
    expect(services.prayers.myRequestById('m1').answered, isFalse);
    expect(
      services.prayers.myRequests.map((request) => request.id),
      contains('m1'),
    );
    expect(services.prayers.canPost, isFalse);
    await tapText(tester, 'God answered');
    expect(repository.markAnsweredCount, 2);
  });

  testWidgets(
    'Cancel request opens a confirmation sheet that only cancels when confirmed',
    (tester) async {
      await startApp(tester);
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'For me');
      await tapText(tester, 'Healing for my 6-year-old daughter');
      expect(find.text('Your request'), findsOneWidget);

      await tapKey(tester, 'cancel-request-m1');
      expect(find.text('Cancel request?'), findsOneWidget);

      // Dismissing the sheet cancels nothing.
      await tapText(tester, 'Cancel');
      expect(find.text('Cancel request?'), findsNothing);
      expect(
        services.prayers.myRequests.map((request) => request.id),
        contains('m1'),
      );

      await tapKey(tester, 'cancel-request-m1');
      await tapKey(tester, 'confirm-cancel-request');

      expect(find.text('Request cancelled.'), findsOneWidget);
      expect(find.text('Prayer history'), findsOneWidget);
      expect(
        services.prayers.myRequests.map((request) => request.id),
        isNot(contains('m1')),
      );
      expect(
        services.prayers.historyById('m1').rounds.last.status,
        PrayerRoundStatus.cancelled,
      );
    },
  );

  testWidgets('For me reports when cancelling a request fails', (
    tester,
  ) async {
    final repository = _CancelFailureRepository();
    await startApp(tester, using: _withPrayerRepository(repository));
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'For me');
    await tapText(tester, 'Healing for my 6-year-old daughter');

    await tapKey(tester, 'cancel-request-m1');
    await tapKey(tester, 'confirm-cancel-request');

    expect(
      find.text('Could not update this request. Try again.'),
      findsOneWidget,
    );
    expect(
      services.prayers.myRequests.map((request) => request.id),
      contains('m1'),
    );
    expect(services.prayers.canPost, isFalse);

    await tapKey(tester, 'confirm-cancel-request');
    expect(repository.cancelRequestCount, 2);
  });

  testWidgets(
    'History disables Mark as Answered while the request is pending',
    (tester) async {
      final repository = _InFlightAnsweredRepository();
      await startApp(tester, using: _withPrayerRepository(repository));
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'History');

      final button = find.byKey(
        const Key('mark-answered-history-history-pending'),
      );
      await tester.tap(button);
      await tester.pump();
      expect(find.text('Marking'), findsOneWidget);
      await tester.tap(button);
      await tester.pump();
      expect(repository.markAnsweredCount, 1);

      repository.markAnsweredCompleter.complete();
      await settle(tester);
      expect(
        find.text('Praise God! You can now send a love gift.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'My Request disables Mark as Answered while the request is pending',
    (tester) async {
      final repository = _InFlightAnsweredRepository();
      await startApp(tester, using: _withPrayerRepository(repository));
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'For me');
      await tapText(tester, 'Healing for my 6-year-old daughter');

      final button = find.byKey(const Key('mark-answered-mine-m1'));
      await tester.tap(button);
      await tester.pump();
      expect(find.text('Marking'), findsOneWidget);
      await tester.tap(button);
      await tester.pump();
      expect(repository.markAnsweredCount, 1);

      repository.markAnsweredCompleter.complete();
      await settle(tester);
      expect(
        find.text('Request marked answered. Your replies are in History.'),
        findsOneWidget,
      );
      expect(find.text('Marking'), findsNothing);
    },
  );

  testWidgets('Pray again reposts a past request as its next round', (
    tester,
  ) async {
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
    expect(find.text('You · Davao, Philippines'), findsOneWidget);
    expect(find.text('Day 4'), findsOneWidget);
  });

  testWidgets('History shows retry and then an empty state', (tester) async {
    final repository = _HistoryRetryRepository()..fail = true;
    await startApp(tester, using: _withPrayerRepository(repository));
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'History');

    expect(
      find.textContaining('Could not load prayer history'),
      findsOneWidget,
    );
    repository.fail = false;
    await tapText(tester, 'Retry');
    expect(find.text('No past requests yet'), findsOneWidget);
  });

  testWidgets('History loads the next API page on demand', (tester) async {
    await startApp(
      tester,
      using: _withPrayerRepository(_PagedFlowHistoryRepository()),
    );
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'History');

    expect(find.text('First history request'), findsOneWidget);
    expect(find.text('Second history request'), findsNothing);
    await tapText(tester, 'Load more history');
    expect(find.text('Second history request'), findsOneWidget);
    expect(find.text('Load more history'), findsNothing);
  });

  testWidgets(
    'expired History rounds show names without playable audio controls',
    (tester) async {
      await startApp(
        tester,
        using: _withPrayerRepository(_ExpiredHistoryRepository()),
      );
      expect(services.prayers.history, hasLength(1));
      expect(services.prayers.history.single.rounds, hasLength(1));
      expect(
        services.prayers.history.single.rounds.single.status,
        PrayerRoundStatus.expired,
      );
      await tapKey(tester, 'nav-prayers');
      await tapText(tester, 'History');
      expect(find.text('Pray for our family'), findsOneWidget);
      final round = find.byKey(const Key('history-round-history-expired-1'));
      expect(round, findsOneWidget);
      await tester.ensureVisible(round);
      await tester.pump();
      await tester.tap(round);
      await settle(tester);

      expect(find.text('Mia'), findsOneWidget);
      expect(find.textContaining('Recording expired'), findsOneWidget);
      expect(find.text('Play prayer from Mia'), findsNothing);
    },
  );

  testWidgets(
    'a love gift for an answered past request thanks everyone who prayed',
    (tester) async {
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
    },
  );

  testWidgets('a custom love gift amount can be typed in, and a preset overwrites it back', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'History');
    await tapText(tester, 'Love gift');

    await enterField(tester, 'gift-custom-amount', '250');
    expect(find.text('Send 250 points'), findsOneWidget);
    expect(find.text('6 points'), findsOneWidget, reason: '250 ~/ 38 people');

    await tapKey(tester, 'gift-100');
    expect(find.text('Send 100 points'), findsOneWidget);
    final field = tester.widget<TextField>(find.byKey(const Key('gift-custom-amount')));
    expect(field.controller!.text, '100', reason: 'a preset overwrites whatever was typed');
  });

  testWidgets('a love gift amount of zero, or left empty, is rejected with a message and disables Send', (
    tester,
  ) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'History');
    await tapText(tester, 'Love gift');

    await enterField(tester, 'gift-custom-amount', '0');
    expect(find.text('Enter an amount greater than zero.'), findsOneWidget);
    expect(tester.widget<AppButton>(find.byKey(const Key('gift-send'))).onPressed, isNull);

    await enterField(tester, 'gift-custom-amount', '');
    expect(find.text('Enter an amount.'), findsOneWidget);
  });

  testWidgets('a love gift amount over the current balance is rejected with its own message', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'History');
    await tapText(tester, 'Love gift');

    await enterField(tester, 'gift-custom-amount', '${services.points.balance + 500}');
    expect(find.text('That is more than your balance. Choose a smaller amount.'), findsOneWidget);
    expect(find.byKey(const Key('gift-amount-error')), findsOneWidget);
  });

  testWidgets('sending a custom love gift amount uses the existing supported gift flow', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, 'History');
    await tapText(tester, 'Love gift');

    await enterField(tester, 'gift-custom-amount', '190');
    await tapText(tester, 'Send 190 points');
    expect(find.text('Thank you sent'), findsOneWidget);
    expect(services.prayers.historyById('h2').gifted, isTrue);
  });
}

class _HistoryRetryRepository extends MockPrayerRepository {
  _HistoryRetryRepository() : super(latency: Duration.zero);

  bool fail = false;

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async {
    if (fail) throw StateError('History request failed');
    return PrayerHistoryPage(
      items: const [],
      total: 0,
      page: page,
      pageSize: pageSize,
    );
  }
}

class _InFlightPrayerRepository extends MockPrayerRepository {
  _InFlightPrayerRepository() : super(latency: Duration.zero);

  var submission = Completer<void>();
  RecordedClip? sentClip;
  int submissionCount = 0;

  @override
  Future<void> sendPrayer(
    String requestId,
    Duration length, {
    String? roundId,
    RecordedClip? clip,
    String? responderId,
    String? responderName,
  }) {
    sentClip = clip;
    submissionCount++;
    return submission.future;
  }
}

class _InFlightAnsweredRepository extends MockPrayerRepository {
  _InFlightAnsweredRepository() : super(latency: Duration.zero);

  final markAnsweredCompleter = Completer<void>();
  int markAnsweredCount = 0;

  @override
  Future<void> markAnswered(String requestId) {
    markAnsweredCount++;
    return markAnsweredCompleter.future;
  }

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async => PrayerHistoryPage(
    items: const [
      HistoryEntry(
        id: 'history-pending',
        title: 'Pending history request',
        answered: false,
        round: 1,
        people: 0,
        since: 'Dec 3',
        lastPosted: 'Dec 3',
        prayerIds: [],
      ),
    ],
    total: 1,
    page: page,
    pageSize: pageSize,
  );
}

class _AnsweredFailureRepository extends MockPrayerRepository {
  _AnsweredFailureRepository() : super(latency: Duration.zero);

  int markAnsweredCount = 0;

  @override
  Future<void> markAnswered(String requestId) async {
    markAnsweredCount++;
    throw StateError('Could not mark request answered');
  }
}

class _CancelFailureRepository extends MockPrayerRepository {
  _CancelFailureRepository() : super(latency: Duration.zero);

  int cancelRequestCount = 0;

  @override
  Future<void> cancelRequest(String requestId) async {
    cancelRequestCount++;
    throw StateError('Could not cancel request');
  }
}

class _FailingPlaybackEngine implements PlaybackEngine {
  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) async {
    throw StateError('Audio unavailable');
  }

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  void stop() {}
}

class _StartedPlaybackEngine implements PlaybackEngine {
  Completer<void>? _activePlayback;

  @override
  Future<void> play(PlaybackItem item, {void Function()? onStarted}) {
    onStarted?.call();
    final completion = Completer<void>();
    _activePlayback = completion;
    return completion.future;
  }

  @override
  void pause() {}

  @override
  void resume() {}

  @override
  void stop() {
    final activePlayback = _activePlayback;
    _activePlayback = null;
    if (activePlayback != null && !activePlayback.isCompleted) {
      activePlayback.complete();
    }
  }
}

class _PagedFlowHistoryRepository extends MockPrayerRepository {
  _PagedFlowHistoryRepository() : super(latency: Duration.zero);

  static const _entries = [
    HistoryEntry(
      id: 'flow-history-1',
      title: 'First history request',
      answered: false,
      round: 1,
      people: 2,
      since: 'Dec 1',
      lastPosted: 'Dec 2',
      prayerIds: [],
    ),
    HistoryEntry(
      id: 'flow-history-2',
      title: 'Second history request',
      answered: false,
      round: 1,
      people: 3,
      since: 'Dec 2',
      lastPosted: 'Dec 3',
      prayerIds: [],
    ),
  ];

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async => PrayerHistoryPage(
    items: [_entries[page - 1]],
    total: _entries.length,
    page: page,
    pageSize: 1,
  );
}

class _ExpiredHistoryRepository extends MockPrayerRepository {
  _ExpiredHistoryRepository() : super(latency: Duration.zero);

  @override
  Future<PrayerHistoryPage> fetchHistoryPage({
    required int page,
    int pageSize = 20,
  }) async {
    final now = DateTime.now();
    return PrayerHistoryPage(
      items: [
        HistoryEntry(
          id: 'history-expired',
          title: 'Pray for our family',
          answered: false,
          round: 1,
          people: 1,
          since: 'Dec 2',
          lastPosted: 'Dec 2',
          prayerIds: const ['responder-1'],
          rounds: [
            HistoryRound(
              id: 'round-expired',
              roundNumber: 1,
              startedAt: now.subtract(const Duration(days: 2)),
              expiresAt: now.subtract(const Duration(days: 1)),
              prayerCount: 1,
              answeredAt: null,
              status: PrayerRoundStatus.expired,
              prayers: const [
                VoicePrayer(
                  personId: 'response-1',
                  name: 'Mia',
                  city: 'Cebu',
                  seconds: 9,
                  transcript: '',
                  audioUrl: 'https://example.test/expired-audio',
                ),
              ],
            ),
          ],
        ),
      ],
      total: 1,
      page: page,
      pageSize: pageSize,
    );
  }
}

class _LocalPathPrayerRepository extends MockPrayerRepository {
  _LocalPathPrayerRepository() : super(latency: Duration.zero);

  @override
  bool get simulatesMissingRequestAudio => false;
}

class _ManyPrayerResponsesRepository extends MockPrayerRepository {
  _ManyPrayerResponsesRepository() : super(latency: Duration.zero);

  int responsePageCalls = 0;
  bool failNextSecondPage = false;
  final requestedPages = <int>[];
  final _voices = [
    for (var i = 0; i < 100; i++)
      VoicePrayer(
        personId: 'response-$i',
        seconds: 10,
        transcript: '',
        name: 'Contributor $i',
        audioUrl: 'https://audio.example/response-$i.wav',
        requiresAuthentication: false,
      ),
  ];

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async =>
      PrayerWallPage(
        items: [
          PrayerRequest(
            id: 'request-125',
            title: 'A request with 100 responses',
            author: 'Requester',
            place: 'Davao',
            hoursLeft: 18,
            prayedCount: 100,
            transcript: 'Please pray.',
            voices: _voices.take(8).toList(),
            requestSeconds: 0,
            createdAt: DateTime.utc(2026, 12, 6),
            roundId: 'round-12',
          ),
        ],
        categories: const [],
        total: 1,
        page: filters.page,
        pageSize: 50,
      );

  @override
  Future<PrayerVoicePage> fetchPrayerResponses({
    required String requestId,
    required String roundId,
    required int page,
    int pageSize = 50,
  }) async {
    responsePageCalls++;
    requestedPages.add(page);
    if (page == 2 && failNextSecondPage) {
      failNextSecondPage = false;
      throw StateError('Temporary response page failure');
    }
    final start = (page - 1) * pageSize;
    return PrayerVoicePage(
      items: _voices.skip(start).take(pageSize).toList(),
      total: _voices.length,
      page: page,
      pageSize: pageSize,
    );
  }
}

class _ManyPagedWallRepository extends MockPrayerRepository {
  _ManyPagedWallRepository() : super(latency: Duration.zero);

  final requestedPages = <int>[];
  static final _requests = [
    for (var i = 124; i >= 0; i--)
      PrayerRequest(
        id: 'request-$i',
        title: 'Request $i',
        author: 'Requester',
        place: 'Davao',
        hoursLeft: 18,
        prayedCount: 0,
        transcript: 'Please pray.',
        voices: const [],
        requestSeconds: 0,
        kind: RequestKind.text,
        createdAt: DateTime.utc(2026, 12, 1).add(Duration(minutes: i)),
      ),
  ];

  @override
  Future<PrayerWallPage> fetchWall(PrayerWallFilters filters) async {
    requestedPages.add(filters.page);
    final start = (filters.page - 1) * 50;
    return PrayerWallPage(
      items: _requests.skip(start).take(50).toList(),
      categories: const [],
      total: _requests.length,
      page: filters.page,
      pageSize: 50,
    );
  }
}
