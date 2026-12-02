import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../components/book_row.dart';
import '../components/edition_panel.dart';
import '../components/language_chips.dart';
import '../models/book.dart';

/// The Bible tab: languages, the chosen edition's round, and the books.
class BooksView extends StatelessWidget {
  const BooksView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.bible],
      builder: (context) {
        final bible = services.bible;
        return TabScreen(
          children: [
            const TopBar(title: 'Bible'),
            const TitleBlock(kicker: 'One verse, one voice', title: 'The Bible, read by all of us'),
            const FullBleed(child: LanguageChips()),
            const EditionPanel(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                const SectionHeader('Books', trailing: LinkLabel('All 66', chevron: true)),
                for (final book in bible.books)
                  BookRow(
                    book: book,
                    detail: _detail(book),
                    trailing: book.myVerse != null
                        ? const StatusTag('Done', positive: true)
                        : Text('${book.percentVoiced}%', style: AppText.small.copyWith(fontFeatures: AppText.tabular)),
                    onTap: () {
                      if (book.name == 'Genesis') {
                        context.go('/bible/genesis/1');
                      } else {
                        services.toasts.show('Prototype: open Genesis to try reading');
                      }
                    },
                  ),
              ], 10),
            ),
          ],
        );
      },
    );
  }

  static String _detail(Book book) {
    if (book.myVerse case final mine?) return 'You read $mine';
    return '${formatCount(book.voicedVerses)} / ${formatCount(book.totalVerses)} verses'
        '${book.isFinished ? ' · finished' : ''}';
  }
}
