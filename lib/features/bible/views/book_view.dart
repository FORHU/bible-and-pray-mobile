import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/stack_navigation.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/action_card.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../library/components/book_offline_panel.dart';
import '../../library/models/offline_book.dart';
import '../components/edition_selector.dart';
import '../models/book.dart';

const _selectorKey = Key('book-edition-selector');

/// A book: how far you have read it, your voiced verse in it (or the invitation to voice one), its
/// chapters (the ones you read marked), and downloading its voices for offline listening. With
/// [version] (from the offline list) it opens the copy on this device even when the Bible could not
/// load. The translation can be changed here: the same book then shows in the new one.
class BookView extends StatelessWidget {
  const BookView({super.key, required this.bookId, this.version});

  final String bookId;
  final String? version;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bg,
      child: ListenableBuilder(
        listenable: Listenable.merge([
          services.bible,
          services.library,
          services.bible.reading,
        ]),
        builder: (context, _) {
          final bible = services.bible;
          if (bible.isLoaded && (version == null || version == bible.version)) {
            final book = bible.bookById(bookId);
            final selector = EditionSelector(
              key: _selectorKey,
              label: bible.edition.label(AppLocalizations.of(context)),
              onPressed: () => _chooseEdition(context, bible.version),
            );
            return book != null
                ? _Online(book: book, selector: selector)
                : _Unavailable(selector: selector);
          }
          final download = _download();
          if (download != null) {
            return _Offline(
              info: download,
              // Without a connection there is nothing to choose from: only this copy.
              onChooseEdition: bible.isLoaded
                  ? () => _chooseEdition(context, download.version)
                  : null,
            );
          }
          if (bible.error != null) return const _Missing();
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2.5),
          );
        },
      ),
    );
  }

  Future<void> _chooseEdition(BuildContext context, String current) =>
      chooseEdition(
        context,
        current: current,
        reopenAt: version == null ? null : (_) => '/bible/$bookId',
      );

  OfflineBookInfo? _download() {
    for (final d in services.library.downloads) {
      if (d.bookId == bookId && (version == null || d.version == version)) {
        return d;
      }
    }
    return null;
  }
}

class _Online extends StatelessWidget {
  const _Online({required this.book, required this.selector});

  final Book book;
  final Widget selector;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    final next = bible.canRead(book.id) ? null : bible.nextBookToRead;
    return TabScreen(
      children: [
        _Hero(
          book: book.name,
          scene: book.artwork,
          seed: book.artworkSeed,
          trailing: selector,
          line: l10n.bibleChapterHeroLine(
            book.chapters,
            book.percentRead,
            book.percentVoiced,
          ),
        ),
        if (book.myVerse case final mine?)
          ActionCard(
            calm: true,
            kicker: l10n.bibleOneVersePerBook,
            title: l10n.bibleYouVoiced(mine),
            subtitle: next == null
                ? l10n.bibleEveryBookVoiced
                : l10n.bibleNextBookIs(next.name),
            icon: next == null ? null : LucideIcons.chevronRight,
            onTap: next == null ? null : () => context.go('/bible/${next.id}'),
          )
        else
          ActionCard(
            kicker: l10n.bibleOneVerseYoursToVoice(book.name),
            title: l10n.bibleChooseChapter,
            icon: LucideIcons.mic,
            onTap: () => context.openOnTop('/bible/${book.id}/1'),
          ),
        _ChapterGrid(
          bookId: book.id,
          chapters: book.chapters,
          read: bible.reading.chaptersIn(bible.version, book.id),
          voicedChapter: bible.myVoicedChapterIn(book.id),
        ),
        BookOfflinePanel(bookId: book.id, bookName: book.name),
      ],
    );
  }
}

class _Offline extends StatelessWidget {
  const _Offline({required this.info, this.onChooseEdition});

  final OfflineBookInfo info;
  final VoidCallback? onChooseEdition;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = info.downloadedLabel(l10n);
    return TabScreen(
      children: [
        _Hero(
          book: info.bookName,
          scene: Scene.lake,
          seed: 4,
          trailing: switch (onChooseEdition) {
            final choose? => EditionSelector(
              key: _selectorKey,
              label: label,
              onPressed: choose,
            ),
            null => Pill(label),
          },
          line: l10n.bibleOfflineHeroLine(info.chapterCount),
        ),
        KeepNote(l10n.bibleOfflineReadingNote),
        _ChapterGrid(
          bookId: info.bookId,
          chapters: info.chapterCount,
          version: info.version,
          read: services.bible.reading.chaptersIn(info.version, info.bookId),
        ),
      ],
    );
  }
}

/// The chosen translation does not have this book on screen: its books are loading, could not
/// load, or do not include this one. The selector stays, so another translation is one tap away.
class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.selector});

  final Widget selector;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    return TabScreen(
      children: [
        _Hero(scene: Scene.lake, seed: 4, trailing: selector),
        if (bible.booksLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          )
        else if (bible.booksError != null)
          Panel(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                l10n.bibleBooksLoadFailed(bible.language),
                style: AppText.h3,
                textAlign: TextAlign.center,
              ),
              Text(
                l10n.loadFailedBody,
                style: AppText.muted,
                textAlign: TextAlign.center,
              ),
              AppButton(
                key: const Key('book-retry'),
                label: l10n.loadFailedRetry,
                variant: AppButtonVariant.white,
                small: true,
                onPressed: bible.retryBooks,
              ),
            ],
          )
        else
          const _Missing(),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({
    this.book = '',
    required this.scene,
    required this.seed,
    required this.trailing,
    this.line = '',
  });

  final String book;
  final Scene scene;
  final int seed;

  /// The translation, top right: a selector, or a plain pill when there is no choice.
  final Widget trailing;
  final String line;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PhotoCard(
      scene: scene,
      seed: seed,
      height: 170,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleIconButton(
                icon: LucideIcons.chevronLeft,
                iconSize: 20,
                key: const Key('book-back'),
                // A book opened from Points goes back there, like swiping back does.
                semanticLabel: context.isOpenedOver
                    ? l10n.genericBack
                    : l10n.bibleBackToBooks,
                onPressed: () =>
                    context.canPop() ? context.pop() : context.go('/bible'),
              ),
              const SizedBox(width: 8),
              Flexible(child: trailing),
            ],
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.card.withValues(alpha: .85),
                  ),
                ),
                Text(
                  book,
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

/// The chapters: green with a check once read, voiced, or both — reading and voicing are
/// different completion states, so either is enough, but neither implies the other.
class _ChapterGrid extends StatelessWidget {
  const _ChapterGrid({
    required this.bookId,
    required this.chapters,
    required this.read,
    this.voicedChapter,
    this.version,
  });

  final String bookId;
  final int chapters;
  final Set<int> read;

  /// The one chapter (if any) holding the verse you voiced in this book.
  final int? voicedChapter;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final query = version == null ? '' : '?version=$version';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.bibleChaptersHeader),
        const SizedBox(height: 12),
        // A GridView, not a Wrap: a Wrap sizes each tile to its own fixed width and only packs
        // full rows to the left, leaving a ragged, visually off-center margin on the right of
        // every row once the available width doesn't divide evenly by that fixed width. A grid
        // with a fixed column count instead stretches every tile to fill its share of the row, so
        // the digit inside (already centered within its own tile) ends up centered in the row too.
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 5,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            mainAxisExtent: 44,
          ),
          itemCount: chapters,
          itemBuilder: (context, index) {
            final c = index + 1;
            return _tile(
              context,
              c,
              query,
              read: read.contains(c),
              voiced: c == voicedChapter,
            );
          },
        ),
      ],
    );
  }

  Widget _tile(
    BuildContext context,
    int c,
    String query, {
    required bool read,
    required bool voiced,
  }) {
    final l10n = AppLocalizations.of(context);
    final done = read || voiced;
    final label = switch ((read, voiced)) {
      (true, true) => l10n.bibleChapterLabelReadVoiced(c),
      (true, false) => l10n.bibleChapterLabelRead(c),
      (false, true) => l10n.bibleChapterLabelVoiced(c),
      (false, false) => l10n.bibleChapterLabelPlain(c),
    };
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        key: Key('chapter-$c'),
        color: done ? AppColors.good.withValues(alpha: .12) : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: done
                ? AppColors.good.withValues(alpha: .45)
                : AppColors.line,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.openOnTop('/bible/$bookId/$c$query'),
          // No inner SizedBox: the enclosing GridView cell already gives this Stack a fixed,
          // evenly-shared width and height (see the grid delegate above), so the tile fills
          // exactly its share of the row instead of a hardcoded size that left a gap at the edge.
          child: Stack(
            children: [
              Center(
                child: Text(
                  '$c',
                  textAlign: TextAlign.center,
                  // A tight line height, not the inherited paragraph one: otherwise the extra
                  // leading above and below the digit throws off the visual centering. Tabular
                  // figures are deliberately not used here: unlike a column of right-aligned
                  // numbers, each one centers alone in its own tile, and this font's tabular
                  // glyphs carry uneven side bearings that visibly pull the digit off-center.
                  style: TextStyle(
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: done ? AppColors.good : null,
                  ),
                ),
              ),
              if (done)
                const Positioned(
                  top: 4,
                  right: 5,
                  child: Icon(
                    LucideIcons.check,
                    size: 11,
                    color: AppColors.good,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Missing extends StatelessWidget {
  const _Missing();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.bibleBookNotAvailable, style: AppText.h3),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/bible'),
              child: Text(l10n.bibleBackToBooks),
            ),
          ],
        ),
      ),
    );
  }
}
