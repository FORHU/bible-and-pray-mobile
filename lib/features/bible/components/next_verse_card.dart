import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/action_card.dart';
import '../../../shared/components/layout.dart';
import '../stores/chapter_store.dart';

/// Above the verses: the next open verse to voice, or that you already voiced one in this book.
class NextVerseCard extends StatelessWidget {
  const NextVerseCard({super.key, required this.store, required this.onRead});

  final ChapterStore store;

  /// Opens the verse sheet for a verse.
  final ValueChanged<int> onRead;

  @override
  Widget build(BuildContext context) => Watch([store, services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    if (!store.canRead) {
      final next = bible.nextBookToRead;
      return ActionCard(
        calm: true,
        kicker: l10n.bibleOneVersePerBook,
        title: l10n.bibleYouVoiced(bible.myVerseIn(store.bookId) ?? l10n.bibleVerseInBookFallback(store.chapter.book)),
        subtitle: next == null ? l10n.bibleEveryBookVoiced : l10n.bibleNextBookIs(next.name),
        icon: next == null ? null : LucideIcons.chevronRight,
        onTap: next == null ? null : () => context.go('/bible/${next.id}'),
      );
    }
    final next = store.nextOpenVerse;
    if (next == null) {
      return ActionCard(calm: true, kicker: l10n.bibleThisChapterKicker, title: l10n.bibleEveryVerseVoiced);
    }
    return ActionCard(
      kicker: l10n.bibleNextOpenVerseKicker,
      title: l10n.bibleVoiceVerseLabel(store.chapter.book, store.chapter.number, next),
      icon: LucideIcons.mic,
      onTap: () => onRead(next),
    );
  }
}
