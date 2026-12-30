import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../bible/components/reader.dart';
import '../../bible/views/chapter_view.dart';

/// The compact Verse of the Day bar on Home: a reference kicker, one truncated line of the verse,
/// and a play/open action. Tapping the text opens the full verse; the trailing button plays it in
/// its reader's voice, or opens the verse while it is still waiting for one.
class VerseOfTheDayCard extends StatelessWidget {
  const VerseOfTheDayCard({super.key});

  /// The action circle on the espresso ground: rgba(255, 255, 255, .16).
  static final _onEspresso = AppColors.card.withValues(alpha: .16);

  @override
  Widget build(BuildContext context) =>
      Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final votd = services.bible.verseOfTheDay;
    if (votd == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final verse = votd.verse;
    final reading = votd.reading;
    final reader = reading == null ? null : Reader.of(reading);

    // push, not go: the chapter opens over Home, so the back button, the iOS edge swipe and
    // Android's back gesture all return here. Home is a tab root, so openOnTop would fall back
    // to go and leave nothing underneath.
    void openVerse() => context.push('/bible/${verse.bookId}/${verse.chapter}');

    // The prototype's slim bar: espresso ground, white type, no border, and a translucent
    // white circle for the action (.votd-slim / .pl in the design).
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: AppColors.espresso,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              button: true,
              label: l10n.homeOpenVerseOfTheDay,
              child: InkWell(
                key: const Key('votd-open-text'),
                onTap: openVerse,
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      reader == null
                          ? l10n.votdReferenceWaiting(verse.reference)
                          : l10n.votdReferenceReadBy(
                              verse.reference,
                              reader.label,
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: .5,
                        color: AppColors.card.withValues(alpha: .7),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      verse.text,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: services.bible.edition.textDirection,
                      style: const TextStyle(
                        fontFamily: AppFonts.word,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppColors.card,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          if (reading != null)
            CircleIconButton(
              key: const Key('votd-play'),
              icon: Icons.play_arrow_rounded,
              onPressed: () =>
                  services.player.play(verseItem(verse, reading)),
              semanticLabel: l10n.homePlayVerseOfTheDay,
              size: 36,
              iconSize: 20,
              color: _onEspresso,
              iconColor: AppColors.card,
              bordered: false,
            )
          else
            CircleIconButton(
              key: const Key('votd-open-button'),
              icon: Icons.chevron_right_rounded,
              onPressed: openVerse,
              semanticLabel: l10n.homeOpenVerseOfTheDay,
              size: 36,
              iconSize: 20,
              color: _onEspresso,
              iconColor: AppColors.card,
              bordered: false,
            ),
        ],
      ),
    );
  }
}
