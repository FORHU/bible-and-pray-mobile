import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../../shared/people.dart';

/// The big photo card on Home. Tapping it plays the verse in its reader's voice.
class VerseOfTheDayCard extends StatelessWidget {
  const VerseOfTheDayCard({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final votd = services.bible.verseOfTheDay;
    final reader = personById(votd.readerId);
    final verse = votd.verse;

    void play() => services.player.play(
      PlaybackItem(
        key: 'votd',
        label: verse.reference,
        subtitle: 'Read by ${reader.name} · ${reader.city}',
        text: verse.text,
        voice: mockPeople.indexOf(reader),
      ),
    );

    return Semantics(
      button: true,
      label: 'Play the verse of the day',
      child: PhotoCard(
        scene: Scene.lake,
        seed: 7,
        height: 250,
        onTap: play,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const PillRow(
              left: Pill('Verse of the day'),
              right: Pill('Listen', icon: Icons.play_arrow_rounded, light: true),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  verse.text,
                  style: const TextStyle(
                    fontFamily: AppFonts.word,
                    fontSize: 24,
                    height: 1.15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.card,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${verse.reference} · Read by ${reader.name}, ${reader.city}',
                  style: TextStyle(fontSize: 12.5, color: AppColors.card.withValues(alpha: .85)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
