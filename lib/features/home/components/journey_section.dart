import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../prayers/stores/prayer_store.dart';

/// "Today's journey": three swipeable steps — voice a verse, pray for someone, hear your prayers.
class JourneySection extends StatelessWidget {
  const JourneySection({super.key});

  @override
  Widget build(BuildContext context) =>
      Watch([services.bible, services.prayers], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    final prayers = services.prayers;
    final nextBook = bible.nextBookToRead;
    final newVoices = prayers.newPrayerCount;
    final myCount = prayers.myRequests.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: SectionHeader(
            l10n.journeyTitle,
            trailing: LinkLabel(l10n.journeyStepsCount),
          ),
        ),
        const SizedBox(height: 12),
        // A minimum, not a fixed height. The picture in each tile is a fixed size but the two
        // lines of text under it grow with the display size, and a larger display size (what a
        // folded cover screen usually runs) pushed them past a pinned height and clipped them.
        // At the ordinary text size the row is still exactly 178px, the redesign's own height,
        // so nothing looks different until the text genuinely needs more room.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 178),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              // Tiles keep their own height and line up at the top, so one long tile does not
              // stretch the others.
              crossAxisAlignment: CrossAxisAlignment.start,
              children: gapped(
                [
                  _JourneyTile(
                    scene: Scene.dawn,
                    seed: 3,
                    pill: const Pill('1 min', icon: LucideIcons.mic, light: true),
                    title: l10n.journeyVoiceTitle,
                    body: nextBook == null
                        ? l10n.journeyVoiceAllDone
                        : bible.booksVoiced == 0
                        ? l10n.journeyVoiceStart(nextBook.name)
                        : l10n.journeyVoiceProgress(
                            nextBook.name,
                            bible.booksVoiced,
                          ),
                    // The Bible tab itself is a tab switch; a chapter opens over Home so
                    // swiping back returns here.
                    onTap: () => nextBook == null
                        ? context.go('/bible')
                        : context.push('/bible/${nextBook.id}/1'),
                  ),
                  _JourneyTile(
                    scene: Scene.meadow,
                    seed: 5,
                    pill: Pill(
                      l10n.journeyPrayOpenCount(prayers.prayableCount),
                      light: true,
                    ),
                    title: l10n.journeyPrayTitle,
                    body: l10n.journeyPrayBody,
                    onTap: () {
                      prayers.showTab(PrayerTab.wall);
                      context.go('/prayers');
                    },
                  ),
                  _JourneyTile(
                    scene: Scene.dusk,
                    seed: 9,
                    pill: Pill(
                      l10n.journeyNewCount(newVoices),
                      icon: Icons.favorite_rounded,
                      light: true,
                    ),
                    title: l10n.journeyForYouTitle,
                    body: newVoices > 0
                        ? l10n.journeyNewVoices(newVoices, myCount)
                        : l10n.journeyListenToRequests(myCount),
                    onTap: () {
                      prayers.showTab(PrayerTab.mine);
                      context.go('/prayers');
                    },
                  ),
                ],
                12,
                axis: Axis.horizontal,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _JourneyTile extends StatelessWidget {
  const _JourneyTile({
    required this.scene,
    required this.seed,
    required this.pill,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final Scene scene;
  final int seed;
  final Widget pill;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 128,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhotoCard(
                scene: scene,
                seed: seed,
                height: 104,
                radius: 18,
                shade: false,
                padding: const EdgeInsets.all(8),
                child: Align(alignment: Alignment.topRight, child: pill),
              ),
              const SizedBox(height: 7),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.h3.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  height: 1.3,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
