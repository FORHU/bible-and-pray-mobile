import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../bible/models/edition.dart';
import '../../bible/models/progress.dart';

/// Languages racing by Bibles finished. Your language is marked "You".
class LanguageRacePanel extends StatelessWidget {
  const LanguageRacePanel({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    final editions = bible.editions;
    return Panel(
      children: [
        SectionHeader(l10n.languageRaceTitle, trailing: Text(l10n.languageRaceBiblesFinished, style: AppText.small)),
        Column(
          children: [
            for (var i = 0; i < editions.length; i++)
              _LanguageRow(
                rank: i + 1,
                edition: editions[i],
                isMine: editions[i].language == bible.language,
                last: i == editions.length - 1,
              ),
          ],
        ),
        Text(l10n.languageRaceNote, style: AppText.small),
      ],
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.rank, required this.edition, required this.isMine, required this.last});

  final int rank;
  final Edition edition;
  final bool isMine;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '$rank',
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
                fontFeatures: AppText.tabular,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        edition.language,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (isMine) ...[const SizedBox(width: 4), const YouChip()],
                  ],
                ),
                Text(
                  AppLocalizations.of(
                    context,
                  ).languageRaceRound(formatCount(edition.round), edition.percentVoiced),
                  style: const TextStyle(fontSize: 11.5, color: AppColors.muted, fontFeatures: AppText.tabular),
                ),
                const SizedBox(height: 6),
                ProgressBar(value: edition.percentVoiced / 100),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${formatCount(edition.finished)}×',
            style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: AppText.tabular),
          ),
        ],
      ),
    );
  }
}

/// Churches competing to voice the most verses this month. Your church is marked "You".
class ChurchRacePanel extends StatelessWidget {
  const ChurchRacePanel({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final race = services.bible.churchRace;
    // Empty means the API has no church race to give (see ApiBibleRepository.fetchChurchRace).
    // Leave the panel out rather than draw a titled, empty board that reads like a loading bug.
    // Mock mode still supplies standings, so the race keeps appearing there.
    if (race.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Panel(
      children: [
        SectionHeader(l10n.churchRaceTitle, trailing: Text(l10n.churchRaceThisMonth, style: AppText.small)),
        Column(
          children: [
            for (var i = 0; i < race.length; i++) _RaceRow(rank: i + 1, standing: race[i], last: i == race.length - 1),
          ],
        ),
      ],
    );
  }
}

class _RaceRow extends StatelessWidget {
  const _RaceRow({required this.rank, required this.standing, required this.last});

  final int rank;
  final ChurchStanding standing;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '$rank',
              style: TextStyle(fontWeight: FontWeight.w600, color: standing.isMine ? AppColors.ink : AppColors.muted),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Row(
              children: [
                Flexible(child: Text(standing.label, overflow: TextOverflow.ellipsis)),
                if (standing.isMine) ...[const SizedBox(width: 4), const YouChip()],
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatCount(standing.verses),
            style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: AppText.tabular),
          ),
        ],
      ),
    );
  }
}
