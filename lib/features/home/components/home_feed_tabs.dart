import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Which slice of the Home feed is showing: everything, or one kind of card only.
enum HomeFeedTab { all, forYou, prayerRequests, voices, milestones }

/// "All / For you / Prayer requests / Voices / Milestones": a horizontally scrolling row of
/// filter pills, matching the prototype's segmented control at the top of the Home feed.
class HomeFeedTabs extends StatelessWidget {
  const HomeFeedTabs({super.key, required this.tab, required this.onChanged});

  final HomeFeedTab tab;
  final ValueChanged<HomeFeedTab> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = {
      HomeFeedTab.all: l10n.homeFeedTabAll,
      HomeFeedTab.forYou: l10n.homeFeedTabForYou,
      HomeFeedTab.prayerRequests: l10n.homeFeedTabPrayerRequests,
      HomeFeedTab.voices: l10n.homeFeedTabVoices,
      HomeFeedTab.milestones: l10n.homeFeedTabMilestones,
    };
    return SizedBox(
      height: 36,
      // A Row, not a ListView: a lazy list leaves the pills past the right edge unbuilt, so the
      // last filter could not be reached (or found) until the row had been scrolled. There are
      // only five short pills, so building them all costs nothing.
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(
          children: [
            for (final entry in labels.entries) ...[
              if (entry.key != HomeFeedTab.all) const SizedBox(width: 8),
              _TabPill(
                key: Key('home-feed-tab-${entry.key.name}'),
                label: entry.value,
                selected: tab == entry.key,
                onTap: () => onChanged(entry.key),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TabPill extends StatelessWidget {
  const _TabPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.espresso : AppColors.card,
            borderRadius: BorderRadius.circular(999),
            border: selected ? null : Border.all(color: AppColors.line),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.card : AppColors.ink,
            ),
          ),
        ),
      ),
    );
  }
}
