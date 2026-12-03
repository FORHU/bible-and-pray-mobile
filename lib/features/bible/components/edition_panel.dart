import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';

/// The chosen translation on the Bible tab: its round, and how much of it has a voice.
class EditionPanel extends StatelessWidget {
  const EditionPanel({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final bible = services.bible;
    final edition = bible.edition;
    return Panel(
      children: [
        Row(
          children: [
            Expanded(
              child: Text('${edition.language} · ${edition.translation} · Round ${formatCount(edition.round)}', style: AppText.small),
            ),
            const SizedBox(width: 12),
            StatusTag('${edition.percentVoiced}% voiced', positive: true),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(formatCount(edition.voicedVerses), style: AppText.bigNumber),
            const SizedBox(width: 10),
            Flexible(child: Text('of ${formatCount(edition.totalVerses)} verses', style: AppText.muted)),
          ],
        ),
        ProgressBar(value: edition.totalVerses == 0 ? 0 : edition.voicedVerses / edition.totalVerses),
        Text(
          'First come, first served: each verse has one voice. You can voice one verse in each of the '
          '66 books, and anyone is welcome: kids, grandparents, every accent. '
          'You have voiced ${bible.booksVoiced} of 66.',
          style: AppText.small,
        ),
      ],
    );
  }
}
