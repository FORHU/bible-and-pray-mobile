import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../bible/models/progress.dart';
import '../../../shared/components/layout.dart';

/// Your reader level, the five steps, books voiced (one verse per book) and how many to the next level.
class LevelPanel extends StatelessWidget {
  const LevelPanel({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  static String _localizedName(AppLocalizations l10n, int number) => switch (number) {
    1 => l10n.levelName1,
    2 => l10n.levelName2,
    3 => l10n.levelName3,
    4 => l10n.levelName4,
    5 => l10n.levelName5,
    _ => '',
  };

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    final level = bible.level;
    final toNext = bible.booksToNextLevel;
    return Panel(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            Text(l10n.levelNumber(level.number), style: AppText.kicker),
            Text(_localizedName(l10n, level.number), style: AppText.h2.copyWith(fontSize: 26)),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _Steps(current: level.number),
        ),
        Container(
          padding: const EdgeInsets.only(top: 12),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Stat(label: l10n.levelBooksVoiced, value: l10n.levelBooksOfTotal(bible.booksVoiced, Level.books)),
                ),
                const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 14),
                    child: _Stat(
                      label: l10n.levelToNext,
                      value: toNext == null ? l10n.levelTopLevel : l10n.levelBooksCount(toNext),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final l in Level.all) ...[
          if (l.number > 1)
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 28),
                child: Container(height: 1, color: AppColors.line),
              ),
            ),
          _Step(number: l.number, done: l.number < current, current: l.number == current),
        ],
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.done, required this.current});

  final int number;
  final bool done;
  final bool current;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: current ? AppColors.espresso : AppColors.card,
            border: Border.all(color: current ? AppColors.espresso : AppColors.line),
          ),
          child: Text(
            '$number',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: current ? AppColors.card : (done ? AppColors.ink : AppColors.muted),
            ),
          ),
        ),
        if (current)
          Positioned(
            top: -12,
            child: Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(color: AppColors.espresso, shape: BoxShape.circle),
            ),
          ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12.5, color: AppColors.muted)),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.ink,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}
