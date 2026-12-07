import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../components/next_verse_card.dart';
import '../components/reader.dart';
import '../components/text_size_control.dart';
import '../components/verse_row.dart';
import '../models/reading.dart';
import '../models/verse.dart';
import '../sheets/verse_sheet.dart';
import '../stores/chapter_store.dart';

/// A chapter, verse by verse, each with its one voice or open for the next reader, and "Mark as
/// read" at the end. [version] comes from the offline list; otherwise the chosen translation is
/// used.
class ChapterView extends StatelessWidget {
  const ChapterView({
    super.key,
    required this.book,
    required this.chapter,
    this.version,
  });

  final String book;
  final int chapter;
  final String? version;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bg,
      child: ListenableBuilder(
        listenable: services.bible,
        builder: (context, _) {
          final bible = services.bible;
          // Offline from the downloads list, the Bible may not have loaded: read the copy anyway.
          if (!bible.isLoaded && (version == null || bible.error == null)) {
            if (bible.error != null) {
              return const Center(
                child: Text(
                  'Connect to the internet to read this chapter.',
                  style: AppText.muted,
                ),
              );
            }
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2.5),
            );
          }
          final v = version ?? bible.version;
          return _ChapterScreen(
            key: ValueKey('$v/$book/$chapter'),
            version: v,
            bookId: book,
            number: chapter,
          );
        },
      ),
    );
  }
}

class _ChapterScreen extends StatefulWidget {
  const _ChapterScreen({
    super.key,
    required this.version,
    required this.bookId,
    required this.number,
  });

  final String version;
  final String bookId;
  final int number;

  @override
  State<_ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<_ChapterScreen> {
  late final store = ChapterStore(
    repository: services.bible.repository,
    bible: services.bible,
    offline: services.library.offline,
    version: widget.version,
    bookId: widget.bookId,
    number: widget.number,
  );

  @override
  void initState() {
    super.initState();
    // After this frame: loading notifies listeners, which must not happen mid-build.
    scheduleMicrotask(store.load);
  }

  @override
  void dispose() {
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [store],
      alsoListenTo: [services.player, services.bible],
      builder: (context) {
        final ch = store.chapter;
        final bible = services.bible;
        final book = bible.isLoaded && widget.version == bible.version
            ? bible.bookById(widget.bookId)
            : null;
        final chapters = book?.chapters;
        final edition = bible.isLoaded
            ? bible.editions.where((e) => e.id == widget.version).firstOrNull
            : null;
        final label = edition == null
            ? 'Downloaded'
            : '${edition.language} · ${edition.translation}';
        final query = bible.isLoaded && widget.version == bible.version
            ? ''
            : '?version=${widget.version}';
        return TabScreen(
          children: [
            _Hero(
              chapter: ch,
              edition: label,
              of: chapters,
              back: '/bible/${widget.bookId}$query',
            ),
            Row(
              children: [
                AppButton(
                  label: 'Play chapter',
                  icon: Icons.play_arrow_rounded,
                  onPressed: store.voicesUnavailable
                      ? null
                      : () => _playChapter(ch),
                ),
                const Spacer(),
                const TextSizeControl(),
              ],
            ),
            if (store.isFromDownload)
              const KeepNote(
                'Downloaded: this chapter reads without internet.',
              ),
            if (store.voicesUnavailable)
              const KeepNote(
                'You are offline. Voices and recording come back when you are connected.',
              )
            else
              NextVerseCard(
                store: store,
                onRead: (verse) => showVerseSheet(context, store, verse),
              ),
            FullBleed(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: gapped([
                    for (final verse in ch.verses) _verseRow(context, verse),
                  ], 2),
                ),
              ),
            ),
            _MarkAsRead(
              version: widget.version,
              bookId: widget.bookId,
              chapter: widget.number,
            ),
            _Pager(
              bookId: widget.bookId,
              number: widget.number,
              chapters: chapters ?? store.downloadedChapterCount,
              query: query,
            ),
            if (edition != null)
              FinePrint('${edition.name}. ${edition.attribution}'),
          ],
        );
      },
    );
  }

  Widget _verseRow(BuildContext context, Verse verse) {
    final reading = store.readingOf(verse.number);
    final reader = reading == null ? null : Reader.of(reading);
    final firstInLine = verse.number == store.nextOpenVerse && store.canRead;
    final review = reading != null && reading.status.awaitingReview
        ? ' · under review'
        : '';
    return VerseRow(
      verse: verse,
      fontSize: services.bible.textSize.verse,
      textDirection: store.textDirection,
      voice: reading == null
          ? VerseVoice.open
          : reading.isMine
          ? VerseVoice.mine
          : VerseVoice.someone,
      tag: reader != null
          ? '${reader.label}$review'
          : store.voicesUnavailable
          ? 'Voices are unavailable offline'
          : firstInLine
          ? 'Next in line. Tap to voice it.'
          : 'Open, waiting for a voice',
      playing: services.player.isPlaying(verseKey(verse)),
      onTap: () => showVerseSheet(context, store, verse.number),
    );
  }

  void _playChapter(Chapter ch) {
    final items = [
      for (final verse in ch.verses)
        if (store.readingOf(verse.number) case final reading?)
          verseItem(verse, reading),
    ];
    if (items.isEmpty) {
      services.toasts.show('No verse in this chapter has a voice yet');
      return;
    }
    services.player.playQueue(items);
  }
}

/// What plays for a verse's voice-over: its recording, or the example's stand-in voice.
PlaybackItem verseItem(Verse verse, Reading reading) {
  final reader = Reader.of(reading);
  return PlaybackItem(
    key: verseKey(verse),
    label: verse.reference,
    subtitle: 'Read by ${reader.label}',
    text: verse.text,
    voice: reader.voice,
    url: reading.audioUrl,
    requiresAuthentication: reading.requiresAuthentication,
  );
}

/// Identifies a verse row for highlighting while it plays.
String verseKey(Verse verse) =>
    '${verse.bookId}-${verse.chapter}-${verse.number}';

class _Hero extends StatelessWidget {
  const _Hero({
    required this.chapter,
    required this.edition,
    required this.of,
    required this.back,
  });

  final Chapter chapter;

  /// "English · ASV".
  final String edition;
  final int? of;
  final String back;

  @override
  Widget build(BuildContext context) {
    return PhotoCard(
      scene: chapter.artwork,
      seed: 3 + chapter.number,
      height: 170,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleIconButton(
                icon: LucideIcons.chevronLeft,
                iconSize: 20,
                semanticLabel: 'Back to ${chapter.book}',
                onPressed: () => context.go(back),
              ),
              Flexible(child: Pill(edition)),
            ],
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  of == null
                      ? 'Chapter ${chapter.number}'
                      : 'Chapter ${chapter.number} of $of',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.card.withValues(alpha: .85),
                  ),
                ),
                Text(
                  '${chapter.book} ${chapter.number}',
                  style: AppText.h1.copyWith(
                    fontSize: 28,
                    color: AppColors.card,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// After the verses: marks the chapter as read (your reading progress, not a voice-over), or unmarks
/// it. Offline the mark waits on this device.
class _MarkAsRead extends StatelessWidget {
  const _MarkAsRead({
    required this.version,
    required this.bookId,
    required this.chapter,
  });

  final String version;
  final String bookId;
  final int chapter;

  @override
  Widget build(BuildContext context) {
    final reading = services.bible.reading;
    return ListenableBuilder(
      listenable: reading,
      builder: (context, _) {
        final read = reading.isRead(version, bookId, chapter);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              key: const Key('mark-read'),
              label: read ? 'Marked as read' : 'Mark as read',
              icon: read ? LucideIcons.check : null,
              variant: read ? AppButtonVariant.white : AppButtonVariant.dark,
              expand: true,
              onPressed: () => _toggle(!read),
            ),
            if (read) ...[
              const SizedBox(height: 6),
              const Text(
                'Tap again to unmark it.',
                textAlign: TextAlign.center,
                style: AppText.small,
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _toggle(bool read) async {
    try {
      final sent = await services.bible.reading.setRead(
        version,
        bookId,
        chapter,
        read: read,
      );
      if (!sent) {
        services.toasts.show(
          'Saved on this device. It reaches your account when you are back online.',
        );
      }
    } on Unauthorized {
      services.toasts.show(
        'Sign in with your email account to track your reading.',
      );
    } on ApiException catch (e) {
      services.toasts.show(e.message);
    }
  }
}

/// Previous and next chapter.
class _Pager extends StatelessWidget {
  const _Pager({
    required this.bookId,
    required this.number,
    required this.chapters,
    required this.query,
  });

  final String bookId;
  final int number;
  final int? chapters;
  final String query;

  @override
  Widget build(BuildContext context) {
    final hasNext = chapters == null || number < chapters!;
    return Row(
      children: [
        if (number > 1)
          AppButton(
            key: const Key('previous-chapter'),
            label: 'Chapter ${number - 1}',
            icon: LucideIcons.chevronLeft,
            small: true,
            variant: AppButtonVariant.white,
            onPressed: () => context.go('/bible/$bookId/${number - 1}$query'),
          ),
        const Spacer(),
        if (hasNext)
          AppButton(
            key: const Key('next-chapter'),
            label: 'Chapter ${number + 1}',
            small: true,
            variant: AppButtonVariant.white,
            onPressed: () => context.go('/bible/$bookId/${number + 1}$query'),
          ),
      ],
    );
  }
}
