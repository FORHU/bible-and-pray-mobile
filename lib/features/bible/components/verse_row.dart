import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../models/verse.dart';

/// Whose voice a verse has: someone's, yours, or none yet.
enum VerseVoice { someone, mine, open }

/// A verse in the chapter: number, text, and who voiced it (or that it is open).
/// While it plays it turns white with an espresso bar at its start (the left, or the right for a
/// right-to-left text).
class VerseRow extends StatelessWidget {
  const VerseRow({
    super.key,
    required this.verse,
    required this.tag,
    required this.voice,
    required this.playing,
    required this.onTap,
    this.fontSize = 19,
    this.textDirection = TextDirection.ltr,
  });

  final Verse verse;
  final String tag;
  final VerseVoice voice;
  final bool playing;
  final VoidCallback onTap;
  final double fontSize;

  /// Which way the scripture runs. Right to left mirrors the row: the number goes on the right.
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    final (dot, tagColor, tagWeight) = switch (voice) {
      VerseVoice.someone => (AppColors.good, AppColors.muted, FontWeight.w400),
      VerseVoice.mine => (AppColors.espresso, AppColors.ink, FontWeight.w600),
      VerseVoice.open => (AppColors.warm, AppColors.warm, FontWeight.w600),
    };
    return Directionality(
      textDirection: textDirection,
      child: Material(
        key: Key('verse-${verse.number}'),
        color: playing ? AppColors.card : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: playing
                ? const BoxDecoration(
                    border: BorderDirectional(start: BorderSide(color: AppColors.espresso, width: 3)),
                  )
                : null,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 24,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${verse.number}',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.muted),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(verse.text, style: AppText.scripture.copyWith(fontSize: fontSize)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              tag,
                              // The tag is English copy: its punctuation stays where English puts it.
                              textDirection: TextDirection.ltr,
                              style: TextStyle(fontSize: 12, color: tagColor, fontWeight: tagWeight),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
