import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/router/stack_navigation.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../notifications/sheets/reminder_offer_sheet.dart';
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
              return Center(
                child: Text(
                  AppLocalizations.of(context).bibleConnectToRead,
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
  /// The verse whose detail sheet is currently open, for [VerseRow]'s selected outline.
  int? _selectedVerse;

  late final store = ChapterStore(
    repository: services.bible.repository,
    bible: services.bible,
    offline: services.library.offline,
    voices: services.voices,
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
        final l10n = AppLocalizations.of(context);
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
            ? l10n.tagDownloaded
            : '${edition.language} · ${edition.translation}';
        final query = bible.isLoaded && widget.version == bible.version
            ? ''
            : '?version=${widget.version}';
        // Paging through a circle's reading stays in that reading, so the back button and
        // swiping back still return to the circle.
        final fromCircle =
            GoRouter.maybeOf(context) != null &&
            GoRouterState.of(context).uri.queryParameters['from'] == 'circle';
        final pagerQuery = fromCircle
            ? '?${Uri(queryParameters: {'version': widget.version, 'from': 'circle'}).query}'
            : query;
        return TabScreen(
          children: [
            _Hero(
              chapter: ch,
              edition: label,
              of: chapters,
              back: '/bible/${widget.bookId}$query',
            ),
            Row(
              // spaceBetween, not a Spacer: it still pins TextSizeControl to the far edge with
              // the button at its natural width, but (unlike Spacer, which claims a fixed share
              // of the row regardless) it leaves the Flexible button free to use all the space
              // TextSizeControl doesn't need, so it only ellipsizes once truly out of room.
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Flexible, not a bare child: in Spanish and Tagalog this label is long enough
                // that, alongside the fixed-width TextSizeControl, it overflowed the row at
                // narrow widths. AppButton already ellipsizes its label once given a bound.
                Flexible(
                  child: AppButton(
                    label: l10n.biblePlayChapter,
                    icon: Icons.play_arrow_rounded,
                    onPressed: store.voiceUnavailable
                        ? null
                        : () => _playChapter(ch),
                  ),
                ),
                const TextSizeControl(),
              ],
            ),
            if (store.isFromDownload) KeepNote(l10n.bibleDownloadedChapterNote),
            if (store.voicesUnavailable)
              KeepNote(l10n.bibleOfflineVoicesNote)
            else if (store.voicesFromDownload)
              KeepNote(l10n.bibleVoicesFromDownloadNote)
            else if (store.voiceServiceUnavailable)
              KeepNote(l10n.bibleVoiceServiceUnavailable)
            else
              NextVerseCard(
                store: store,
                onRead: (verse) => _openVerse(context, verse),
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
              query: pagerQuery,
            ),
            if (edition != null)
              FinePrint(edition.citation)
            else if (store.downloadCitation case final citation?)
              FinePrint(citation),
          ],
        );
      },
    );
  }

  Widget _verseRow(BuildContext context, Verse verse) {
    final l10n = AppLocalizations.of(context);
    final reading = store.readingOf(verse.number);
    final reader = reading == null ? null : Reader.of(reading);
    final firstInLine = verse.number == store.nextOpenVerse && store.canRead;
    final review = reading != null && reading.status.awaitingReview
        ? l10n.bibleUnderReviewSuffix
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
          ? l10n.bibleVoicesUnavailableOffline
          : store.voiceServiceUnavailable
          ? l10n.bibleVoiceServiceUnavailable
          : firstInLine
          ? l10n.bibleNextInLine
          : l10n.bibleOpenWaitingForVoice,
      playing: services.player.isPlaying(verseKey(verse)),
      selected: verse.number == _selectedVerse,
      onTap: () => _openVerse(context, verse.number),
    );
  }

  Future<void> _openVerse(BuildContext context, int number) async {
    setState(() => _selectedVerse = number);
    await showVerseSheet(context, store, number);
    if (mounted) setState(() => _selectedVerse = null);
  }

  void _playChapter(Chapter ch) {
    final items = [
      for (final verse in ch.verses)
        if (store.readingOf(verse.number) case final reading?)
          verseItem(verse, reading),
    ];
    if (items.isEmpty) {
      services.toasts.show(AppLocalizations.of(context).bibleNoVoiceYet);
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
    subtitle: readByName(reader.label),
    text: verse.text,
    voice: reader.voice,
    // A saved copy (a downloaded voice pack) plays from the device, online or not.
    url: reading.localPath == null ? reading.audioUrl : null,
    localPath: reading.localPath,
    requiresAuthentication: reading.localPath == null && reading.requiresAuthentication,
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
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.maybeOf(context);
    final returnToCircle =
        router != null &&
        GoRouterState.of(context).uri.queryParameters['from'] == 'circle' &&
        context.canPop();
    // Opened over another screen (Home's verse of the day, the Journey card), so the
    // back button returns there, just like swiping back does.
    final pushed = context.isOpenedOver;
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
                key: const Key('chapter-back'),
                semanticLabel: returnToCircle || pushed
                    ? l10n.genericBack
                    : l10n.bibleBackToBook(chapter.book),
                // Pop whenever there is a page under this one, so the button goes where
                // swiping back goes: the book when read from the Bible tab, or the screen
                // the chapter was opened from. A chapter opened straight from a link has
                // nothing under it, so it goes to its book.
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go(back),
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
                      ? l10n.bibleChapterLabelPlain(chapter.number)
                      : l10n.bibleChapterOf(chapter.number, of!),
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
        final l10n = AppLocalizations.of(context);
        final read = reading.isRead(version, bookId, chapter);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              key: const Key('mark-read'),
              label: read ? l10n.bibleMarkedAsRead : l10n.bibleMarkAsRead,
              icon: read ? LucideIcons.check : null,
              variant: read ? AppButtonVariant.white : AppButtonVariant.dark,
              expand: true,
              onPressed: () => _toggle(context, !read),
            ),
            if (read) ...[
              const SizedBox(height: 6),
              Text(
                l10n.bibleTapToUnmark,
                textAlign: TextAlign.center,
                style: AppText.small,
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _toggle(BuildContext context, bool read) async {
    final l10n = AppLocalizations.of(context);
    try {
      final sent = await services.bible.reading.setRead(
        version,
        bookId,
        chapter,
        read: read,
      );
      if (!sent) {
        services.toasts.show(l10n.bibleSavedOnDevice);
      }
      if (read && context.mounted) await offerReadingReminders(context);
    } on Unauthorized {
      services.toasts.show(l10n.bibleSignInToTrackReading);
    } on NetworkError {
      services.toasts.show(l10n.offlineConnectRetry);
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
    final l10n = AppLocalizations.of(context);
    final hasNext = chapters == null || number < chapters!;
    return Row(
      children: [
        if (number > 1)
          AppButton(
            key: const Key('previous-chapter'),
            label: l10n.bibleChapterLabelPlain(number - 1),
            icon: LucideIcons.chevronLeft,
            small: true,
            variant: AppButtonVariant.white,
            onPressed: () =>
                context.swapTop('/bible/$bookId/${number - 1}$query'),
          ),
        const Spacer(),
        if (hasNext)
          AppButton(
            key: const Key('next-chapter'),
            label: l10n.bibleChapterLabelPlain(number + 1),
            small: true,
            variant: AppButtonVariant.white,
            onPressed: () =>
                context.swapTop('/bible/$bookId/${number + 1}$query'),
          ),
      ],
    );
  }
}
