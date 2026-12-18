import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../bible/components/reader.dart';
import '../../bible/views/chapter_view.dart';

/// The big photo card on Home. Tapping it plays the verse in its reader's voice, or opens the verse
/// while it is still waiting for one.
class VerseOfTheDayCard extends StatelessWidget {
  const VerseOfTheDayCard({super.key});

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

    void play() {
      if (reading == null) {
        context.push('/bible/${verse.bookId}/${verse.chapter}');
        return;
      }
      services.player.play(verseItem(verse, reading));
    }

    return Semantics(
      button: true,
      label: reading == null
          ? l10n.homeOpenVerseOfTheDay
          : l10n.homePlayVerseOfTheDay,
      child: PhotoCard(
        scene: Scene.lake,
        seed: 7,
        height: 250,
        onTap: play,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            PillRow(
              left: Pill(l10n.votdPill),
              right: reading == null
                  ? Pill(l10n.votdOpenForVoice, light: true)
                  : Pill(
                      l10n.votdListen,
                      icon: Icons.play_arrow_rounded,
                      light: true,
                    ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    verse.text,
                    textDirection: services.bible.edition.textDirection,
                    style: const TextStyle(
                      fontFamily: AppFonts.word,
                      fontSize: 24,
                      height: 1.15,
                      fontWeight: FontWeight.w500,
                      color: AppColors.card,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  reader == null
                      ? l10n.votdReferenceWaiting(verse.reference)
                      : l10n.votdReferenceReadBy(verse.reference, reader.label),
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.card.withValues(alpha: .85),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
