import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/action_card.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../library/components/book_offline_panel.dart';
import '../../library/models/offline_book.dart';
import '../models/book.dart';

/// A book: how far you have read it, your voiced verse in it (or the invitation to voice one), its
/// chapters (the ones you read marked), and buying or downloading it for offline reading. With
/// [version] (from the offline list) it opens the copy on this device even when the Bible could not
/// load.
class BookView extends StatelessWidget {
  const BookView({super.key, required this.bookId, this.version});

  final String bookId;
  final String? version;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bg,
      child: ListenableBuilder(
        listenable: Listenable.merge([services.bible, services.library, services.bible.reading]),
        builder: (context, _) {
          final bible = services.bible;
          if (bible.isLoaded && (version == null || version == bible.version)) {
            final book = bible.bookById(bookId);
            if (book != null) return _Online(book: book);
            if (bible.booksLoading) return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
            return const _Missing();
          }
          final download = _download();
          if (download != null) return _Offline(info: download);
          if (bible.error != null) return const _Missing();
          return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
        },
      ),
    );
  }

  OfflineBookInfo? _download() {
    for (final d in services.library.downloads) {
      if (d.bookId == bookId && (version == null || d.version == version)) return d;
    }
    return null;
  }
}

class _Online extends StatelessWidget {
  const _Online({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context) {
    final bible = services.bible;
    final next = bible.canRead(book.id) ? null : bible.nextBookToRead;
    return TabScreen(
      children: [
        _Hero(
          book: book.name,
          scene: book.artwork,
          seed: book.artworkSeed,
          pill: '${bible.edition.language} · ${bible.edition.translation}',
          line: '${book.chapters} ${book.chapters == 1 ? 'chapter' : 'chapters'} · ${book.percentRead}% read · ${book.percentVoiced}% voiced',
        ),
        if (book.myVerse case final mine?)
          ActionCard(
            calm: true,
            kicker: 'One verse per book',
            title: 'You voiced $mine',
            subtitle: next == null ? 'You have voiced a verse in every book.' : '${next.name} is your next book.',
            icon: next == null ? null : LucideIcons.chevronRight,
            onTap: next == null ? null : () => context.go('/bible/${next.id}'),
          )
        else
          ActionCard(
            kicker: 'One verse in ${book.name} is yours to voice',
            title: 'Choose a chapter, then an open verse',
            icon: LucideIcons.mic,
            onTap: () => context.go('/bible/${book.id}/1'),
          ),
        _ChapterGrid(bookId: book.id, chapters: book.chapters, read: bible.reading.chaptersIn(bible.version, book.id)),
        BookOfflinePanel(bookId: book.id, bookName: book.name),
      ],
    );
  }
}

class _Offline extends StatelessWidget {
  const _Offline({required this.info});

  final OfflineBookInfo info;

  @override
  Widget build(BuildContext context) {
    return TabScreen(
      children: [
        _Hero(book: info.bookName, scene: Scene.lake, seed: 4, pill: '${info.translation} · Downloaded', line: '${info.chapterCount} chapters · reads offline'),
        const KeepNote('You are reading the copy on this device. Voices and recording need a connection.'),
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

class _Hero extends StatelessWidget {
  const _Hero({required this.book, required this.scene, required this.seed, required this.pill, required this.line});

  final String book;
  final Scene scene;
  final int seed;
  final String pill;
  final String line;

  @override
  Widget build(BuildContext context) {
    return PhotoCard(
      scene: scene,
      seed: seed,
      height: 170,
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CircleIconButton(icon: LucideIcons.chevronLeft, iconSize: 20, semanticLabel: 'Back to books', onPressed: () => context.go('/bible')),
              Flexible(child: Pill(pill)),
            ],
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(line, style: TextStyle(fontSize: 13, color: AppColors.card.withValues(alpha: .85))),
                Text(book, style: AppText.h1.copyWith(fontSize: 28, color: AppColors.card)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The chapters, the ones you marked read in green with a check.
class _ChapterGrid extends StatelessWidget {
  const _ChapterGrid({required this.bookId, required this.chapters, required this.read, this.version});

  final String bookId;
  final int chapters;
  final Set<int> read;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final query = version == null ? '' : '?version=$version';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Chapters'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var c = 1; c <= chapters; c++) _tile(context, c, query, done: read.contains(c)),
          ],
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, int c, String query, {required bool done}) {
    return Semantics(
      button: true,
      label: done ? 'Chapter $c, read' : 'Chapter $c',
      excludeSemantics: true,
      child: Material(
        key: Key('chapter-$c'),
        color: done ? AppColors.good.withValues(alpha: .12) : AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: done ? AppColors.good.withValues(alpha: .45) : AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/bible/$bookId/$c$query'),
          child: SizedBox(
            width: 48,
            height: 44,
            child: Stack(
              children: [
                Center(
                  child: Text(
                    '$c',
                    style: TextStyle(fontWeight: FontWeight.w600, fontFeatures: AppText.tabular, color: done ? AppColors.good : null),
                  ),
                ),
                if (done) const Positioned(top: 4, right: 5, child: Icon(LucideIcons.check, size: 11, color: AppColors.good)),
              ],
            ),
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
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('This book is not available', style: AppText.h3),
            const SizedBox(height: 12),
            TextButton(onPressed: () => context.go('/bible'), child: const Text('Back to books')),
          ],
        ),
      ),
    );
  }
}
