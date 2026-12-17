import 'dart:convert';
import 'dart:typed_data';

import 'package:biblenprayer/app/api/api_client.dart';
import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/bible/api/api_bible_repository.dart';
import 'package:biblenprayer/features/bible/models/reading.dart';
import 'package:biblenprayer/features/bible/models/report.dart';
import 'package:biblenprayer/features/bible/models/verse.dart';
import 'package:biblenprayer/shared/audio/recorder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class StaticTokens implements TokenAccess {
  @override
  String? get accessToken => 'access-1';

  @override
  Future<bool> refreshTokens() async => false;
}

const versions = [
  {
    'id': 'en-asv',
    'name': 'American Standard Version (1901)',
    'abbreviation': 'ASV',
    'language': 'English',
    'languageCode': 'en',
    'attribution': 'Public domain.',
  },
  {
    'id': 'de-tkw',
    'name': 'Textbibel von Kautzsch und Weizsäcker',
    'abbreviation': 'TKW',
    'language': 'Deutsch',
    'languageCode': 'de',
    'attribution': 'Public domain.',
  },
];

Map<String, Object?> progress(String version, int voiced) => {
  'version': version,
  'totalVerses': 31102,
  'voicedVerses': voiced,
  'books': [
    {'id': 'genesis', 'verses': 1533, 'voiced': voiced},
    {'id': 'exodus', 'verses': 1213, 'voiced': 0},
  ],
};

Map<String, Object?> voiceOver(
  int verse, {
  bool mine = false,
  String status = 'active',
}) => {
  'id': 'vo-$verse',
  'version': 'en-asv',
  'book': 'genesis',
  'chapter': 1,
  'verse': verse,
  'status': status,
  'durationMs': 4400,
  'createdAt': '2026-12-03T00:00:00.000Z',
  'audioUrl': '/v1/voice-overs/vo-$verse/audio',
  'contributor': {'id': 'u-$verse', 'name': 'Reader $verse'},
  'mine': mine,
  'reportedByMe': false,
};

void main() {
  late List<http.Request> sent;
  late ApiBibleRepository repo;

  /// Scripture routes answer with bare JSON, like the real API; the others wrap it in {message}.
  final bare = RegExp(
    r'^/v1/bible/(versions|[^/]+/books(/[^/]+/chapters/\d+)?)$',
  );

  /// Answers each request from [routes] ("GET /path" → body), else 404.
  void serve(Map<String, Object? Function(http.Request)> routes) {
    final client = ApiClient(
      MockClient((request) async {
        sent.add(request);
        final path = request.url.path.replaceFirst('/api', '');
        final route = routes['${request.method} $path'];
        if (route == null) {
          return http.Response(jsonEncode({'message': 'Not found.'}), 404);
        }
        final result = route(request);
        if (result is http.Response) return result;
        final body = bare.hasMatch(path) ? result : {'message': result};
        return http.Response.bytes(
          utf8.encode(jsonEncode(body)),
          request.method == 'POST' ? 201 : 200,
        );
      }),
      baseUrl: 'http://api.test/api',
    )..tokens = StaticTokens();
    repo = ApiBibleRepository(client);
  }

  final books = [
    {
      'id': 'genesis',
      'name': 'Genesis',
      'order': 1,
      'chapters': 50,
      'verses': 1533,
    },
    {
      'id': 'exodus',
      'name': 'Exodus',
      'order': 2,
      'chapters': 40,
      'verses': 1213,
    },
  ];

  setUp(() => sent = []);

  test('editions are the API translations with their voiced verses', () async {
    serve({
      'GET /v1/bible/versions': (_) => versions,
      'GET /v1/bible/en-asv/progress': (_) => progress('en-asv', 120),
      'GET /v1/bible/de-tkw/progress': (_) => progress('de-tkw', 7),
    });

    final editions = await repo.fetchEditions();

    expect(
      editions.map((e) => [e.id, e.language, e.translation, e.voicedVerses]),
      [
        ['en-asv', 'English', 'ASV', 120],
        ['de-tkw', 'Deutsch', 'TKW', 7],
      ],
    );
  });

  test('the KRV edition uses the API catalogue ID, Korean metadata, and exact attribution', () async {
    const attribution =
        'Korean Revised Version (개역한글판), Korean Bible Society, 1961.';
    serve({
      'GET /v1/bible/versions': (_) => [
        {
          'id': 'kor-korean',
          'name': 'Korean Revised Version (개역한글판)',
          'abbreviation': 'KRV',
          'language': '한국어',
          'languageCode': 'ko',
          'textDirection': 'ltr',
          'attribution': attribution,
          'voicedVerses': 0,
          'totalVerses': 31102,
        },
      ],
    });

    final edition = (await repo.fetchEditions()).single;

    expect(edition.id, 'kor-korean');
    expect(edition.language, '한국어');
    expect(edition.languageCode, 'ko');
    expect(edition.translation, 'KRV');
    expect(edition.attribution, attribution);
    expect(edition.citation.endsWith(attribution), isTrue);
  });

  test('one catalogue request supplies progress for every edition', () async {
    serve({
      'GET /v1/bible/versions': (req) {
        expect(req.url.queryParameters['includeProgress'], 'true');
        return [
          for (final row in versions)
            {...row, 'voicedVerses': 7, 'totalVerses': 31102},
        ];
      },
    });
    final editions = await repo.fetchEditions();
    expect(editions.map((e) => e.voicedVerses), [7, 7]);
    expect(sent, hasLength(1));
  });

  test('books carry their translation names and voiced counts', () async {
    serve({
      'GET /v1/bible/de-tkw/books': (_) => [
        {
          'id': 'genesis',
          'name': '1. Mose',
          'order': 1,
          'chapters': 50,
          'verses': 1533,
        },
        {
          'id': 'exodus',
          'name': '2. Mose',
          'order': 2,
          'chapters': 40,
          'verses': 1213,
        },
      ],
      'GET /v1/bible/de-tkw/progress': (_) => progress('de-tkw', 3),
    });

    final result = await repo.fetchBooks('de-tkw');

    expect(result.map((b) => [b.id, b.name, b.chapters, b.voicedVerses]), [
      ['genesis', '1. Mose', 50, 3],
      ['exodus', '2. Mose', 40, 0],
    ]);
  });

  test(
    'a chapter has its verses under the book name of its translation',
    () async {
      serve({
        'GET /v1/bible/en-asv/books': (_) => books,
        'GET /v1/bible/en-asv/progress': (_) => progress('en-asv', 0),
        'GET /v1/bible/en-asv/books/genesis/chapters/1': (_) => {
          'version': 'en-asv',
          'book': 'genesis',
          'chapter': 1,
          'verses': [
            {
              'verse': 1,
              'text': 'In the beginning God created the heavens and the earth.',
            },
            {'verse': 2, 'text': 'And the earth was waste and void.'},
          ],
        },
      });

      final chapter = await repo.fetchChapter('en-asv', 'genesis', 1);

      expect(chapter.book, 'Genesis');
      expect(chapter.verses.map((v) => v.reference), [
        'Genesis 1:1',
        'Genesis 1:2',
      ]);
    },
  );

  test('Korean chapters preserve the API source row order, numbers, and exact text', () async {
    const firstText = '  한글 테스트 문장 — 본문이 아닌 데이터 보존 검사  ';
    const secondText = '한국어 유니코드 표시 확인 · 원문을 변환하지 않음';
    serve({
      'GET /v1/bible/kor-korean/books': (_) => [
        {
          'id': 'genesis',
          'name': '창세기',
          'order': 1,
          'chapters': 50,
          'verses': 1533,
          'sourceVerses': 1532,
        },
      ],
      'GET /v1/bible/kor-korean/progress': (_) => progress('kor-korean', 0),
      'GET /v1/bible/kor-korean/books/genesis/chapters/1': (_) => {
        'version': 'kor-korean',
        'book': 'genesis',
        'chapter': 1,
        'referenceSystem': 'source',
        'sourceRevision': '68b2745a4373',
        'absenceNotes': <Object?>[],
        'verses': [
          {'verse': 2, 'text': firstText},
          {'verse': 1, 'text': secondText},
        ],
      },
    });

    final book = (await repo.fetchBooks('kor-korean')).single;
    final chapter = await repo.fetchChapter('kor-korean', 'genesis', 1);

    expect(book.name, '창세기');
    expect(
      book.totalVerses,
      1533,
      reason: 'the existing verses field remains canonical',
    );
    expect(chapter.book, '창세기');
    expect(
      chapter.verses.map((verse) => [verse.number, verse.text]),
      [
        [2, firstText],
        [1, secondText],
      ],
      reason: 'source order and text are used without sorting, trimming, or rewriting',
    );
  });

  test('voice-overs are keyed by verse, with absolute audio URLs, asked as the signed-in reader', () async {
    serve({
      'GET /v1/bible/en-asv/books/genesis/chapters/1/voice-overs': (_) => [
        voiceOver(1),
        voiceOver(3, mine: true, status: 'flagged'),
      ],
    });

    final readings = await repo.fetchReadings('en-asv', 'genesis', 1);

    expect(readings.keys, [1, 3]);
    expect(
      readings[1]!.audioUrl,
      'http://api.test/api/v1/voice-overs/vo-1/audio',
    );
    expect(readings[1]!.requiresAuthentication, isTrue);
    expect(readings[1]!.readerName, 'Reader 1');
    expect(readings[1]!.seconds, 4);
    expect(readings[3]!.mine, isTrue);
    expect(readings[3]!.status, VoiceOverStatus.flagged);
    expect(sent.single.headers['authorization'], 'Bearer access-1');
  });

  test(
    'signed audio URLs stay intact and do not use API authentication',
    () async {
      serve({
        'GET /v1/bible/en-asv/books/genesis/chapters/1/voice-overs': (_) => [
          {
            ...voiceOver(1),
            'audioUrl': 'https://storage.test/take.wav?signature=signed',
          },
        ],
      });

      final reading = (await repo.fetchReadings(
        'en-asv',
        'genesis',
        1,
      )).values.single;

      expect(
        reading.audioUrl,
        'https://storage.test/take.wav?signature=signed',
      );
      expect(reading.requiresAuthentication, isFalse);
    },
  );

  test('uploads the recording bytes as audio to the verse', () async {
    const path =
        '/v1/bible/en-asv/books/genesis/chapters/1/verses/12/voice-over';
    serve({
      'POST $path/prepare': (_) => {'method': 'api'},
      'POST $path': (_) => voiceOver(12, mine: true),
    });
    const verse = Verse(
      book: 'Genesis',
      bookId: 'genesis',
      chapter: 1,
      number: 12,
      text: '…',
    );

    final reading = await repo.uploadReading(
      version: 'en-asv',
      verse: verse,
      clip: RecordedClip(
        length: const Duration(seconds: 4),
        read: () async => Uint8List.fromList([82, 73, 70, 70]),
      ),
    );

    expect(reading.mine, isTrue);
    expect(sent.last.headers['content-type'], 'audio/wav');
    expect(sent.last.bodyBytes, [82, 73, 70, 70]);
  });

  test('falls back to the single-step upload when the server has no /prepare route at all', () async {
    const path =
        '/v1/bible/en-asv/books/genesis/chapters/1/verses/12/voice-over';
    // No 'POST $path/prepare' entry: serve() answers it with its generic, code-less 404, just like
    // an older deployed server that predates the presigned-upload flow and never registered that
    // route. Only the single existing upload route is served.
    serve({'POST $path': (_) => voiceOver(12, mine: true)});
    const verse = Verse(
      book: 'Genesis',
      bookId: 'genesis',
      chapter: 1,
      number: 12,
      text: '…',
    );

    final reading = await repo.uploadReading(
      version: 'en-asv',
      verse: verse,
      clip: RecordedClip(
        length: const Duration(seconds: 4),
        read: () async => Uint8List.fromList([82, 73, 70, 70]),
      ),
    );

    expect(reading.mine, isTrue);
    expect(sent.map((r) => '${r.method} ${r.url.path}'), [
      'POST /api$path/prepare',
      'POST /api$path',
    ]);
    expect(sent.last.headers['content-type'], 'audio/wav');
    expect(sent.last.bodyBytes, [82, 73, 70, 70]);
  });

  test(
    'a verse-specific 404 from /prepare is not mistaken for a missing route',
    () async {
      const path =
          '/v1/bible/en-asv/books/genesis/chapters/1/verses/1/voice-over';
      serve({
        'POST $path/prepare': (_) => http.Response(
          jsonEncode({
            'message': 'Verse not found.',
            'code': 'verse_not_found',
          }),
          404,
        ),
        // If the fallback wrongly triggered, this would be called and the test would see it succeed.
        'POST $path': (_) => voiceOver(1, mine: true),
      });
      const verse = Verse(
        book: 'Genesis',
        bookId: 'genesis',
        chapter: 1,
        number: 1,
        text: '…',
      );

      await expectLater(
        repo.uploadReading(
          version: 'en-asv',
          verse: verse,
          clip: RecordedClip(
            length: const Duration(seconds: 3),
            read: () async => Uint8List(4),
          ),
        ),
        throwsA(
          isA<NotFound>().having((e) => e.code, 'code', 'verse_not_found'),
        ),
      );
      expect(
        sent,
        hasLength(1),
        reason: 'a real 404 must not trigger the single-step fallback',
      );
    },
  );

  test('posts the signed form directly to S3 and confirms with the authenticated API', () async {
    const path =
        '/v1/bible/en-asv/books/genesis/chapters/1/verses/12/voice-over';
    serve({
      'POST $path/prepare': (_) => {
        'method': 's3-post',
        'url': 'https://bucket.test/',
        'fields': {'policy': 'signed'},
        'uploadId': 'take',
      },
      'POST /': (req) {
        expect(req.url.host, 'bucket.test');
        expect(req.headers['authorization'], isNull);
        expect(req.body, contains('signed'));
        expect(req.body, contains('RIFF'));
        return http.Response('', 204);
      },
      'POST $path/complete': (req) {
        expect(req.headers['authorization'], 'Bearer access-1');
        expect(jsonDecode(req.body), {'uploadId': 'take'});
        return voiceOver(12, mine: true);
      },
    });
    final result = await repo.uploadReading(
      version: 'en-asv',
      verse: const Verse(
        book: 'Genesis',
        bookId: 'genesis',
        chapter: 1,
        number: 12,
        text: '',
      ),
      clip: RecordedClip(
        length: const Duration(seconds: 4),
        read: () async => Uint8List.fromList('RIFF'.codeUnits),
      ),
    );
    expect(result.mine, isTrue);
    expect(sent.length, 3);
  });

  test('passes on why an upload was refused', () async {
    serve({
      'POST /v1/bible/en-asv/books/genesis/chapters/1/verses/1/voice-over/prepare':
          (_) => http.Response(
            jsonEncode({
              'message': 'This verse already has a voice-over contributed by another user.',
              'code': 'verse_taken',
            }),
            409,
          ),
    });
    const verse = Verse(
      book: 'Genesis',
      bookId: 'genesis',
      chapter: 1,
      number: 1,
      text: '…',
    );

    await expectLater(
      repo.uploadReading(
        version: 'en-asv',
        verse: verse,
        clip: RecordedClip(
          length: const Duration(seconds: 3),
          read: () async => Uint8List(4),
        ),
      ),
      throwsA(isA<Conflict>().having((e) => e.code, 'code', 'verse_taken')),
    );
  });

  test('a simulated take cannot be uploaded', () async {
    serve({});
    const verse = Verse(
      book: 'Genesis',
      bookId: 'genesis',
      chapter: 1,
      number: 1,
      text: '…',
    );
    await expectLater(
      repo.uploadReading(
        version: 'en-asv',
        verse: verse,
        clip: const RecordedClip(length: Duration(seconds: 3)),
      ),
      throwsA(isA<BadRequest>()),
    );
    expect(sent, isEmpty);
  });

  test('reports send the reason, and an explanation only with Other', () async {
    serve({
      'POST /v1/voice-overs/vo-1/reports': (_) => {
        'reportCount': 6,
        'status': 'flagged',
      },
    });
    final reading = Reading.fromJson(voiceOver(1));

    final outcome = await repo.reportRecording(
      reading,
      ReportReason.other,
      description: 'Music over it',
    );
    await repo.reportRecording(
      reading,
      ReportReason.profanity,
      description: 'ignored',
    );

    expect([outcome.reportCount, outcome.status], [6, VoiceOverStatus.flagged]);
    expect(jsonDecode(sent[0].body), {
      'reason': 'other',
      'description': 'Music over it',
    });
    expect(jsonDecode(sent[1].body), {'reason': 'profanity'});
  });

  test('your voice-overs come from /voice-overs/mine', () async {
    serve({
      'GET /v1/voice-overs/mine': (_) => {
        'limit': 66,
        'used': 1,
        'items': [
          voiceOver(4, mine: true),
          {...voiceOver(5, mine: true), 'book': 'exodus', 'status': 'removed'},
        ],
      },
    });

    final mine = await repo.fetchMyVoiceOvers();

    expect(mine.map((m) => [m.bookId, m.verse, m.isLive]), [
      ['genesis', 4, true],
      ['exodus', 5, false],
    ]);
  });

  test('the moderation queue and decisions', () async {
    serve({
      'GET /v1/admin/voice-overs': (_) => {
        'stats': {'awaitingReview': 1, 'totalReports': 7, 'removedThisWeek': 2},
        'items': [
          {
            ...voiceOver(7, status: 'flagged'),
            'reference': 'Genesis 1:7',
            'reportCount': 7,
            'reasons': {'unclear': 4, 'other': 3},
            'notes': ['Music over it'],
          },
        ],
      },
      'POST /v1/admin/voice-overs/vo-7/decision': (r) => {
        'status': jsonDecode(r.body)['action'] == 'remove'
            ? 'removed'
            : 'approved',
      },
    });

    final queue = await repo.fetchReportQueue();
    final status = await repo.moderate('vo-7', ModerationAction.remove);

    expect(
      [queue.awaitingReview, queue.totalReports, queue.removedThisWeek],
      [1, 7, 2],
    );
    final item = queue.items.single;
    expect(
      [item.reference, item.readerName, item.reports, item.status],
      ['Genesis 1:7', 'Reader 7', 7, VoiceOverStatus.flagged],
    );
    expect(item.reasons, {ReportReason.unclear: 4, ReportReason.other: 3});
    expect(item.notes, ['Music over it']);
    expect(status, VoiceOverStatus.removed);
    expect(jsonDecode(sent.last.body), {'action': 'remove'});
  });

  test(
    'your reading comes from /reading: the chapters you marked read, by book',
    () async {
      serve({
        'GET /v1/bible/en-asv/reading': (_) => {
          'version': 'en-asv',
          'books': [
            {
              'id': 'genesis',
              'chapters': [1, 2],
            },
            {
              'id': 'ruth',
              'chapters': [4],
            },
          ],
        },
      });

      final read = await repo.fetchReadChapters('en-asv');

      expect(read, {
        'genesis': {1, 2},
        'ruth': {4},
      });
      expect(sent.single.headers['authorization'], 'Bearer access-1');
    },
  );

  test("marks a chapter read with PUT and unmarks it with DELETE, answering the book's chapters", () async {
    serve({
      'PUT /v1/bible/en-asv/books/genesis/chapters/3/read': (_) => {
        'id': 'genesis',
        'chapters': [1, 3],
      },
      'DELETE /v1/bible/en-asv/books/genesis/chapters/3/read': (_) => {
        'id': 'genesis',
        'chapters': [1],
      },
    });

    expect(await repo.setChapterRead('en-asv', 'genesis', 3, read: true), {
      1,
      3,
    });
    expect(await repo.setChapterRead('en-asv', 'genesis', 3, read: false), {1});
    expect(sent.map((r) => r.method), ['PUT', 'DELETE']);
    expect(
      sent.map((r) => r.headers['authorization']),
      everyElement('Bearer access-1'),
    );
  });

  test(
    'the verse of the day is Psalm 23:1 with its voice when it has one',
    () async {
      serve({
        'GET /v1/bible/en-asv/books': (_) => [
          ...books,
          {
            'id': 'psalms',
            'name': 'Psalms',
            'order': 19,
            'chapters': 150,
            'verses': 2461,
          },
        ],
        'GET /v1/bible/en-asv/progress': (_) => progress('en-asv', 0),
        'GET /v1/bible/en-asv/books/psalms/chapters/23': (_) => {
          'verses': [
            {'verse': 1, 'text': 'Jehovah is my shepherd; I shall not want.'},
          ],
        },
        'GET /v1/bible/en-asv/books/psalms/chapters/23/voice-overs': (_) => [
          voiceOver(1),
        ],
      });

      final votd = await repo.fetchVerseOfTheDay('en-asv');

      expect(votd.verse.reference, 'Psalms 23:1');
      expect(votd.reading!.readerName, 'Reader 1');
    },
  );

  test(
    'the church race reports nothing rather than invented standings',
    () async {
      // There is no church-race route on the backend. This used to answer with
      // MockBibleData.churchRace, so Home drew example congregations and verse counts as though the
      // server had sent them. Empty means unavailable, and ChurchRacePanel then leaves itself out.
      serve({});

      expect(await repo.fetchChurchRace(), isEmpty);
      // And it invents no request either: nothing was asked of the API.
      expect(sent, isEmpty);
    },
  );
}
