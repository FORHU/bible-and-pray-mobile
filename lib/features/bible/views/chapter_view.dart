import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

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
import '../models/verse.dart';
import '../sheets/verse_sheet.dart';

/// A chapter, verse by verse, each with its one voice or open for the next reader.
/// Only Genesis 1 is in the mock data.
class ChapterView extends StatelessWidget {
  const ChapterView({super.key, required this.book, required this.chapter});

  final String book;
  final int chapter;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bg,
      child: StoreGate(
        stores: [services.bible],
        alsoListenTo: [services.player],
        builder: (context) {
          final bible = services.bible;
          final ch = bible.chapter;
          if (book.toLowerCase() != ch.book.toLowerCase() || chapter != ch.number) {
            return const Center(child: Text('This chapter is not in the mock data yet', style: AppText.muted));
          }
          return TabScreen(
            children: [
              _Hero(chapter: ch, edition: '${bible.language} · ${bible.edition.translation}'),
              Row(
                children: [
                  AppButton(label: 'Play chapter', icon: Icons.play_arrow_rounded, onPressed: () => _playChapter(ch)),
                  const Spacer(),
                  const TextSizeControl(),
                ],
              ),
              NextVerseCard(onRead: (verse) => showVerseSheet(context, verse)),
              FullBleed(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: gapped([for (final verse in ch.verses) _verseRow(context, verse)], 2),
                  ),
                ),
              ),
              const FinePrint('Genesis 1:1–14, NIV. © Biblica, shown for an internal prototype only.'),
            ],
          );
        },
      ),
    );
  }

  Widget _verseRow(BuildContext context, Verse verse) {
    final bible = services.bible;
    final reading = bible.readingOf(verse.number);
    final reader = reading == null ? null : Reader.of(reading.readerId);
    final firstInLine = verse.number == bible.nextOpenVerse && bible.canRead;
    return VerseRow(
      verse: verse,
      fontSize: bible.textSize.verse,
      voice: reading == null
          ? VerseVoice.open
          : reading.isMine
          ? VerseVoice.mine
          : VerseVoice.someone,
      tag: reader != null
          ? '${reader.name} · ${reader.city}'
          : firstInLine
          ? 'Next in line. Tap to read it.'
          : 'Open, waiting for a voice',
      playing: services.player.isPlaying(verseKey(verse)),
      onTap: () => showVerseSheet(context, verse.number),
    );
  }

  void _playChapter(Chapter ch) {
    final bible = services.bible;
    services.player.playQueue([
      for (final verse in ch.verses)
        if (bible.readingOf(verse.number) case final reading?)
          PlaybackItem(
            key: verseKey(verse),
            label: verse.reference,
            subtitle: 'Read by ${Reader.of(reading.readerId).name} · ${Reader.of(reading.readerId).city}',
            text: verse.text,
            voice: Reader.of(reading.readerId).voice,
          ),
    ]);
  }
}

/// Identifies a verse row for highlighting while it plays.
String verseKey(Verse verse) => '${verse.book}-${verse.chapter}-${verse.number}';

class _Hero extends StatelessWidget {
  const _Hero({required this.chapter, required this.edition});

  final Chapter chapter;

  /// "English · NIV".
  final String edition;

  @override
  Widget build(BuildContext context) {
    return PhotoCard(
      scene: chapter.artwork,
      seed: 3,
      height: 170,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleIconButton(
                icon: LucideIcons.chevronLeft,
                iconSize: 20,
                semanticLabel: 'Back to books',
                onPressed: () => context.go('/bible'),
              ),
              Pill(edition),
            ],
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${chapter.book} · Chapter ${chapter.number}',
                  style: TextStyle(fontSize: 13, color: AppColors.card.withValues(alpha: .85)),
                ),
                Text(chapter.title, style: AppText.h1.copyWith(fontSize: 28, color: AppColors.card)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
