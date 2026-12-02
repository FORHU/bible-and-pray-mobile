import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../shared/components/action_card.dart';
import '../../../shared/components/layout.dart';

/// Above the verses: the next open verse to read, or that you already read one in this book.
class NextVerseCard extends StatelessWidget {
  const NextVerseCard({super.key, required this.onRead});

  /// Opens the verse sheet for a verse.
  final ValueChanged<int> onRead;

  /// One verse per book; only Genesis has text in the prototype.
  static const nextBookToast = 'One verse per book: Exodus is next (prototype shows Genesis only)';

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final bible = services.bible;
    if (bible.myVerse case final mine?) {
      return ActionCard(
        calm: true,
        kicker: 'One verse per book',
        title: 'You read Genesis 1:$mine',
        subtitle: 'Exodus is your next book.',
        icon: LucideIcons.chevronRight,
        onTap: () => services.toasts.show(nextBookToast),
      );
    }
    final next = bible.nextOpenVerse;
    if (next == null) {
      return const ActionCard(calm: true, kicker: 'This chapter', title: 'Every verse has a voice');
    }
    return ActionCard(
      kicker: 'Next open verse',
      title: 'Read Genesis 1:$next',
      icon: LucideIcons.mic,
      onTap: () => onRead(next),
    );
  }
}
