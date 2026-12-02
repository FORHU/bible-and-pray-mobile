import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../bible/components/next_verse_card.dart';
import '../../bible/sheets/verse_sheet.dart';
import '../../prayers/stores/prayer_store.dart';

/// "Today's journey": three swipeable steps — read a verse, pray for someone, hear your prayers.
class JourneySection extends StatelessWidget {
  const JourneySection({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible, services.prayers], builder: _build);

  Widget _build(BuildContext context) {
    final bible = services.bible;
    final prayers = services.prayers;
    final nextVerse = bible.nextOpenVerse;
    final newVoices = prayers.newPrayerCount;
    final myCount = prayers.myRequests.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: SectionHeader('Today’s journey', trailing: LinkLabel('3 steps')),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 244,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            children: gapped(
              [
                _JourneyTile(
                  scene: Scene.dawn,
                  seed: 3,
                  pill: const Pill('1 min', icon: LucideIcons.mic, light: true),
                  title: 'Read a verse',
                  body: !bible.canRead
                      ? 'You read Genesis. Exodus is next for you.'
                      : nextVerse != null
                      ? 'Genesis 1:$nextVerse is next in line for a voice.'
                      : 'Every verse in Genesis 1 has a voice.',
                  onTap: () => readNextVerse(context),
                ),
                _JourneyTile(
                  scene: Scene.meadow,
                  seed: 5,
                  pill: Pill('${prayers.prayableCount} open', light: true),
                  title: 'Pray for someone',
                  body: 'Send a 20-second voice prayer to a stranger.',
                  onTap: () {
                    prayers.showTab(PrayerTab.wall);
                    context.go('/prayers');
                  },
                ),
                _JourneyTile(
                  scene: Scene.dusk,
                  seed: 9,
                  pill: Pill('$newVoices new', icon: Icons.favorite_rounded, light: true),
                  title: 'Prayers for you',
                  body: newVoices > 0
                      ? '$newVoices new voices across your $myCount requests.'
                      : 'Listen to everyone praying for your $myCount requests.',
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
      ],
    );
  }
}

/// Opens Genesis 1 and, if you may still read there, the next open verse.
void readNextVerse(BuildContext context) {
  final bible = services.bible;
  final root = Navigator.of(context, rootNavigator: true);
  context.go('/bible/genesis/1');
  if (!bible.canRead) {
    services.toasts.show(NextVerseCard.nextBookToast);
    return;
  }
  final next = bible.nextOpenVerse;
  if (next == null) return;
  // After the chapter is on screen, so the sheet opens over it.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (root.mounted) showVerseSheet(root.context, next);
  });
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
      width: 150,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhotoCard(
                scene: scene,
                seed: seed,
                height: 150,
                radius: 20,
                shade: false,
                padding: const EdgeInsets.all(10),
                child: Align(alignment: Alignment.topRight, child: pill),
              ),
              const SizedBox(height: 8),
              Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.h3.copyWith(fontSize: 14.5)),
              const SizedBox(height: 6),
              Text(
                body,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12, height: 1.35, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
