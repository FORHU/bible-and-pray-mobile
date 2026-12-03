import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../../library/models/offline_book.dart';
import '../components/book_row.dart';
import '../components/edition_panel.dart';
import '../components/language_chips.dart';
import '../models/book.dart';

/// The Bible tab: languages (English by default), the chosen translation's round, and its 66 books.
/// Offline, it lists the books downloaded on this device, which still read.
class BooksView extends StatelessWidget {
  const BooksView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([services.bible, services.library]),
      builder: (context, _) {
        final bible = services.bible;
        if (bible.error != null) {
          final downloads = services.library.downloads;
          return bible.error is NetworkError && downloads.isNotEmpty ? _OfflineBooks(downloads: downloads) : _Failed(onRetry: () => bible.load(force: true));
        }
        if (!bible.isLoaded) return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
        return TabScreen(
          children: [
            const TopBar(title: 'Bible'),
            const TitleBlock(kicker: 'One verse, one voice', title: 'The Bible, read by all of us'),
            const FullBleed(child: LanguageChips()),
            const EditionPanel(),
            ..._books(context),
          ],
        );
      },
    );
  }

  List<Widget> _books(BuildContext context) {
    final bible = services.bible;
    if (bible.booksError != null) {
      return [
        Panel(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('The ${bible.language} books could not load', style: AppText.h3, textAlign: TextAlign.center),
            const Text('Check your connection and try again.', style: AppText.muted, textAlign: TextAlign.center),
            AppButton(label: 'Try again', variant: AppButtonVariant.white, small: true, onPressed: bible.retryBooks),
          ],
        ),
      ];
    }
    if (bible.booksLoading || bible.books.isEmpty) {
      return const [Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator(strokeWidth: 2.5)))];
    }
    final books = bible.books;
    return [
      _Testament(title: 'Old Testament', books: books.where((b) => b.order <= 39).toList()),
      _Testament(title: 'New Testament', books: books.where((b) => b.order > 39).toList()),
      FinePrint('${bible.edition.name}. ${bible.edition.attribution}'),
    ];
  }
}

class _Testament extends StatelessWidget {
  const _Testament({required this.title, required this.books});

  final String title;
  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        SectionHeader(title, trailing: LinkLabel('${books.length} books')),
        for (final book in books)
          BookRow(
            key: Key('book-${book.id}'),
            book: book,
            detail: _detail(book),
            trailing: book.isRead
                ? const StatusTag('Read', positive: true)
                : Text('${book.percentRead}%', style: AppText.small.copyWith(fontFeatures: AppText.tabular)),
            onTap: () => context.go('/bible/${book.id}'),
          ),
      ], 10),
    );
  }

  /// The chapters you read; on a second line, the verse you voiced (a different thing).
  static String _detail(Book book) {
    final read = '${book.chaptersRead} / ${book.chapters} ${book.chapters == 1 ? 'chapter' : 'chapters'} read';
    return switch (book.myVerse) {
      final mine? => '$read\nYou voiced $mine',
      null => read,
    };
  }
}

/// No connection: the books on this device still open and read.
class _OfflineBooks extends StatelessWidget {
  const _OfflineBooks({required this.downloads});

  final List<OfflineBookInfo> downloads;

  @override
  Widget build(BuildContext context) {
    return TabScreen(
      children: [
        const TopBar(title: 'Bible'),
        const TitleBlock(kicker: 'You are offline', title: 'Your downloaded books'),
        const KeepNote('These read without internet. Voices, recording and the other books come back when you are connected.'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            for (final d in downloads)
              Material(
                key: Key('offline-${d.version}-${d.bookId}'),
                color: AppColors.card,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: AppColors.line)),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(LucideIcons.bookOpen, color: AppColors.ink),
                  title: Text(d.bookName, style: AppText.h3),
                  subtitle: Text('${d.translation} · ${d.chapterCount} chapters', style: AppText.small),
                  trailing: const StatusTag('Downloaded', positive: true),
                  onTap: () => context.go('/bible/${d.bookId}?version=${d.version}'),
                ),
              ),
          ], 10),
        ),
        AppButton(label: 'Try to connect again', variant: AppButtonVariant.white, onPressed: () => services.bible.load(force: true)),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: gapped([
            const Text('The Bible could not load', style: AppText.h3),
            const Text('Check your connection and try again.', style: AppText.muted, textAlign: TextAlign.center),
            AppButton(label: 'Try again', variant: AppButtonVariant.white, onPressed: onRetry),
          ], 10),
        ),
      ),
    );
  }
}
