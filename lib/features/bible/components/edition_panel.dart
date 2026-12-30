import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';

/// The chosen translation on the Bible tab: its round, and how much of it has a voice.
class EditionPanel extends StatelessWidget {
  const EditionPanel({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    final edition = bible.edition;
    return Panel(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.editionSummary(edition.language, edition.shortName(l10n), formatCount(edition.round)),
                style: AppText.small,
              ),
            ),
            const SizedBox(width: 12),
            StatusTag(l10n.editionPercentVoiced(edition.percentVoiced), positive: true),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(formatCount(edition.voicedVerses), style: AppText.bigNumber),
            const SizedBox(width: 10),
            Flexible(child: Text(l10n.editionOfVerses(formatCount(edition.totalVerses)), style: AppText.muted)),
          ],
        ),
        ProgressBar(value: edition.totalVerses == 0 ? 0 : edition.voicedVerses / edition.totalVerses),
        Text(l10n.editionIntro(bible.booksVoiced), style: AppText.small),
      ],
    );
  }
}
