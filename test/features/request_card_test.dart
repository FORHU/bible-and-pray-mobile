import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/app/theme/app_colors.dart';
import 'package:biblenprayer/features/prayers/components/request_card.dart';
import 'package:biblenprayer/features/prayers/models/prayer_request.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:biblenprayer/shared/components/voice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  setUp(() {
    services = Services.mock(latency: Duration.zero);
  });

  testWidgets('the original recording stays primary; responses are warm-tan and secondary', (tester) async {
    const request = PrayerRequest(
      id: 'wall-1',
      title: 'Please pray for healing',
      author: 'Maria',
      place: 'Davao',
      hoursLeft: 18,
      prayedCount: 2,
      transcript: 'Please pray for healing.',
      voices: [
        VoicePrayer(personId: 'r1', seconds: 9, transcript: '', name: 'Joy', audioUrl: 'https://audio.example/r1.wav'),
        VoicePrayer(personId: 'r2', seconds: 7, transcript: '', name: 'Ben', audioUrl: 'https://audio.example/r2.wav'),
      ],
      requestSeconds: 12,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: RequestCard(request: request))),
      ),
    );

    final rows = tester.widgetList<VoiceRow>(find.byType(VoiceRow)).toList();
    expect(rows, hasLength(3), reason: 'the original recording, then two responses');

    final original = rows.first;
    expect(original.compact, isFalse, reason: 'the original recording stays prominent, not compact like a response');
    expect(original.backgroundColor, isNull, reason: 'no warm tan on the original recording');

    for (final response in rows.skip(1)) {
      expect(response.compact, isTrue);
      expect(response.backgroundColor, AppColors.warmSoft, reason: 'responses carry the warm-tan tint');
      expect(response.borderColor, Colors.transparent, reason: 'responses have no border, per the artifact');
    }

    final day = tester.widget<Text>(find.text('Day 1'));
    expect(day.style?.color, AppColors.card);
    expect(find.text('PRAYER'), findsOneWidget, reason: 'the category label is uppercase, with no pill background');
  });

  testWidgets('a request with no responses shows only the original recording', (tester) async {
    const request = PrayerRequest(
      id: 'wall-2',
      title: 'Please pray for my exam',
      author: 'Sam',
      place: 'Cebu',
      hoursLeft: 20,
      prayedCount: 0,
      transcript: 'Please pray for my exam.',
      voices: [],
      requestSeconds: 10,
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: RequestCard(request: request))),
      ),
    );

    expect(find.text('No one has prayed yet. Be the first voice.'), findsOneWidget);
    expect(find.byType(VoiceRow), findsOneWidget);
  });

  testWidgets('a long category label beside the day pill wraps instead of overflowing', (tester) async {
    const request = PrayerRequest(
      id: 'wall-3',
      title: 'healing for my mother',
      author: 'Bert',
      place: 'Davao',
      hoursLeft: 24,
      prayedCount: 0,
      round: 2,
      category: 'Health and well-being',
      transcript: 'healing for my mother',
      voices: [],
      requestSeconds: 8,
    );

    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: RequestCard(request: request))),
      ),
    );

    expect(tester.takeException(), isNull, reason: 'the category and day pill must reflow, never overflow');
    expect(find.text('HEALTH AND WELL-BEING'), findsOneWidget);
    expect(find.text('Day 2'), findsOneWidget);
  });
}
