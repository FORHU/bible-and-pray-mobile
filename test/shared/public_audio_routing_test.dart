import 'package:audioplayers/audioplayers.dart';
import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/admin/components/report_card.dart';
import 'package:biblenprayer/features/bible/models/reading.dart';
import 'package:biblenprayer/features/bible/models/report.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:biblenprayer/features/bible/views/chapter_view.dart';
import 'package:biblenprayer/features/prayers/components/prayer_voice_row.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:biblenprayer/shared/audio/device_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test(
    'Bible voice-over recordings stream directly from their public URL',
    () async {
      final item = verseItem(
        const Verse(
          book: 'Genesis',
          bookId: 'genesis',
          chapter: 1,
          number: 1,
          text: 'In the beginning.',
        ),
        const Reading(
          id: 'reading-1',
          readerName: 'Reader',
          seconds: 8,
          audioUrl: 'https://audio.example/public/genesis-1-1.wav',
        ),
      );
      var requested = false;
      final client = ApiClient(
        MockClient((_) async {
          requested = true;
          return http.Response('', 500);
        }),
        baseUrl: 'https://audio.example/api',
      );

      expect(item.requiresAuthentication, isFalse);
      final source = await audioSourceForUrl(
        item.url!,
        requiresAuthentication: item.requiresAuthentication,
        apiClient: client,
      );

      expect(source, isA<UrlSource>());
      expect((source as UrlSource).url, item.url);
      expect(requested, isFalse);
    },
  );

  test(
    'Bible API recordings carry authenticated retrieval through to playback',
    () {
      final item = verseItem(
        const Verse(
          book: 'Genesis',
          bookId: 'genesis',
          chapter: 1,
          number: 1,
          text: 'In the beginning.',
        ),
        const Reading(
          id: 'reading-1',
          readerName: 'Reader',
          seconds: 8,
          audioUrl: 'https://audio.example/api/v1/voice-overs/reading-1/audio',
          requiresAuthentication: true,
        ),
      );

      expect(item.requiresAuthentication, isTrue);
    },
  );

  testWidgets('admin recordings stream directly from their public URL', (
    tester,
  ) async {
    services = Services.mock(latency: Duration.zero);
    addTearDown(() => services.player.stop());
    const item = ReportedRecording(
      id: 'report-1',
      reference: 'Genesis 1:7',
      readerName: 'Reader',
      reasons: {ReportReason.other: 1},
      status: VoiceOverStatus.flagged,
      audioUrl: 'https://audio.example/public/genesis-1-7.wav',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ReportCard(item: item)),
      ),
    );
    await tester.tap(find.bySemanticsLabel('Play reported recording'));
    await tester.pump();

    final playback = services.player.current!.item;
    var requested = false;
    final client = ApiClient(
      MockClient((_) async {
        requested = true;
        return http.Response('', 500);
      }),
      baseUrl: 'https://audio.example/api',
    );

    expect(playback.requiresAuthentication, isFalse);
    final source = await audioSourceForUrl(
      playback.url!,
      requiresAuthentication: playback.requiresAuthentication,
      apiClient: client,
    );
    expect(source, isA<UrlSource>());
    expect(requested, isFalse);
  });

  test('Prayer recordings keep authenticated binary playback', () async {
    final playback = prayerPlayback(
      const VoicePrayer(
        personId: 'p0',
        seconds: 8,
        transcript: 'A prayer.',
        audioUrl:
            'https://audio.example/api/v1/prayers/responses/response-1/audio',
      ),
      key: 'response-1',
      requestTitle: 'Healing',
    );
    late http.Request sent;
    final client = ApiClient(
      MockClient((request) async {
        sent = request;
        return http.Response.bytes(
          [1, 2, 3],
          200,
          headers: {'content-type': 'audio/wav'},
        );
      }),
      baseUrl: 'https://audio.example/api',
    )..tokens = _TestTokens();

    expect(playback.requiresAuthentication, isTrue);
    final source = await audioSourceForUrl(
      playback.url!,
      requiresAuthentication: playback.requiresAuthentication,
      apiClient: client,
    );

    expect(sent.headers['authorization'], 'Bearer prayer-token');
    expect(source, isA<BytesSource>());
    expect((source as BytesSource).bytes, [1, 2, 3]);
  });
}

class _TestTokens implements TokenAccess {
  @override
  String? accessToken = 'prayer-token';

  @override
  Future<bool> refreshTokens() async => false;
}
