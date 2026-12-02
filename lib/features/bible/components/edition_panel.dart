import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../models/edition.dart';

/// The chosen edition on the Bible tab: translation and round, Bibles finished, and how much of
/// this round has a voice.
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
              child: Text(
                '${edition.language} · ${edition.translation} · Round ${formatCount(edition.round)}',
                style: AppText.small,
              ),
            ),
            const SizedBox(width: 12),
            StatusTag('Finished ${formatCount(edition.finished)}×', positive: true),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(formatCount(bible.editionVoiced), style: AppText.bigNumber),
            const SizedBox(width: 10),
            Flexible(child: Text('of ${formatCount(Edition.totalVerses)} verses', style: AppText.muted)),
          ],
        ),
        ProgressBar(value: edition.percentVoiced / 100),
        const Text(
          'First come, first served. You can read one verse in each of the 66 books, and anyone is '
          'welcome: kids, grandparents, every accent.',
          style: AppText.small,
        ),
      ],
    );
  }
}
