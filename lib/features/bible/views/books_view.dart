import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../../library/models/offline_book.dart';
import '../components/book_row.dart';
import '../components/edition_panel.dart';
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
        final l10n = AppLocalizations.of(context);
        final bible = services.bible;
        if (bible.error != null) {
          final downloads = services.library.downloads;
          return bible.error is NetworkError && downloads.isNotEmpty
              ? _OfflineBooks(downloads: downloads)
              : _Failed(onRetry: () => bible.load(force: true));
        }
        if (!bible.isLoaded) {
          return const Center(
            child: CircularProgressIndicator(strokeWidth: 2.5),
          );
        }
        return TabScreen(
          children: [
            TopBar(title: l10n.navBible),
            TitleBlock(
              kicker: l10n.bibleScreenKicker,
              title: l10n.bibleScreenTitle,
            ),
            const EditionPanel(),
            ..._books(context),
          ],
        );
      },
    );
  }

  List<Widget> _books(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    if (bible.booksError != null) {
      return [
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
              label: l10n.loadFailedRetry,
              variant: AppButtonVariant.white,
              small: true,
              onPressed: bible.retryBooks,
            ),
          ],
        ),
      ];
    }
    final books = bible.booksLoading ? const <Book>[] : bible.books;
    if (books.isEmpty) {
      return const [
        Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      ];
    }
    return [
      _Testament(
        title: l10n.bibleOldTestament,
        books: books.where((b) => b.order <= 39).toList(),
      ),
      _Testament(
        title: l10n.bibleNewTestament,
        books: books.where((b) => b.order > 39).toList(),
      ),
      FinePrint(bible.edition.citation),
    ];
  }
}

class _Testament extends StatelessWidget {
  const _Testament({required this.title, required this.books});

  final String title;
  final List<Book> books;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        SectionHeader(
          title,
          trailing: LinkLabel(l10n.booksCountLabel(books.length)),
        ),
        for (final book in books)
          BookRow(
            key: Key('book-${book.id}'),
            book: book,
            detail: _detail(l10n, book),
            trailing: book.isRead
                ? StatusTag(l10n.tagRead, positive: true)
                : Text(
                    '${book.percentRead}%',
                    style: AppText.small.copyWith(
                      fontFeatures: AppText.tabular,
                    ),
                  ),
            onTap: () => context.go('/bible/${book.id}'),
          ),
      ], 10),
    );
  }

  /// The chapters you read; on a second line, the verse you voiced (a different thing).
  static String _detail(AppLocalizations l10n, Book book) {
    final read = l10n.bibleChaptersReadDetail(book.chaptersRead, book.chapters);
    return switch (book.myVerse) {
      final mine? => '$read\n${l10n.bibleYouVoiced(mine)}',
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
    final l10n = AppLocalizations.of(context);
    return TabScreen(
      children: [
        TopBar(title: l10n.navBible),
        TitleBlock(
          kicker: l10n.bibleOfflineKicker,
          title: l10n.bibleOfflineTitle,
        ),
        KeepNote(l10n.bibleOfflineKeepNote),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            for (final d in downloads)
              Material(
                key: Key('offline-${d.version}-${d.bookId}'),
                color: AppColors.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: AppColors.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: const Icon(
                    LucideIcons.bookOpen,
                    color: AppColors.ink,
                  ),
                  title: Text(d.bookName, style: AppText.h3),
                  subtitle: Text(
                    l10n.bibleOfflineSubtitle(d.translation, d.chapterCount),
                    style: AppText.small,
                  ),
                  trailing: StatusTag(l10n.tagDownloaded, positive: true),
                  onTap: () =>
                      context.go('/bible/${d.bookId}?version=${d.version}'),
                ),
              ),
          ], 10),
        ),
        AppButton(
          label: l10n.bibleTryToConnect,
          variant: AppButtonVariant.white,
          onPressed: () => services.bible.load(force: true),
        ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: gapped([
            Text(l10n.bibleLoadFailedTitle, style: AppText.h3),
            Text(
              l10n.loadFailedBody,
              style: AppText.muted,
              textAlign: TextAlign.center,
            ),
            AppButton(
              label: l10n.loadFailedRetry,
              variant: AppButtonVariant.white,
              onPressed: onRetry,
            ),
          ], 10),
        ),
      ),
    );
  }
}
