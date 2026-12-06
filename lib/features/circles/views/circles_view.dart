import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../../shared/components/top_bar.dart';
import '../api/sample_circles.dart';

/// The Circles tab, following the V3 prototype's "Your circles" screen: the title block, the line
/// about who a circle is for, Create / Find public / Code, then one card per circle, then the note
/// about member counts.
///
/// A circle is never described by how many people are in it — that is the prototype's own rule, and
/// the note at the foot of the screen states it. Circles are compared only by how many times they
/// have finished the Bible.
///
/// There is no circles endpoint, so the cards are example data and the controls say so when tapped
/// rather than appearing to work.
class CirclesView extends StatelessWidget {
  const CirclesView({super.key});

  static const _unavailable = 'Circles are a preview in this demo.';

  @override
  Widget build(BuildContext context) {
    return TabScreen(
      children: [
        const TopBar(title: 'Circles'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: gapped([
            const TitleBlock(kicker: 'Churches, fellowships, friends', title: 'Your circles'),
            const Text(
              'Any group can make a circle: a church, a Bible study or a group of friends. Each '
              'reads its own Bible and prays together, with no limits inside.',
              style: AppText.muted,
            ),
          ], 6),
        ),
        Row(
          children: gapped([
            Expanded(
              child: AppButton(
                key: const Key('circle-create'),
                label: 'Create',
                icon: LucideIcons.plus,
                onPressed: () => services.toasts.show('Creating a circle is not built yet.'),
              ),
            ),
            Expanded(
              child: AppButton(
                key: const Key('circle-find'),
                label: 'Find public',
                variant: AppButtonVariant.white,
                onPressed: () => services.toasts.show('$_unavailable Public circles are not listed yet.'),
              ),
            ),
            Expanded(
              child: AppButton(
                key: const Key('circle-code'),
                label: 'Code',
                variant: AppButtonVariant.white,
                onPressed: () => services.toasts.show('$_unavailable Invite codes are not built yet.'),
              ),
            ),
          ], 10, axis: Axis.horizontal),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            for (var i = 0; i < sampleCircles.length; i++)
              _CircleCard(circle: sampleCircles[i], seed: i + 4),
          ], 10),
        ),
        const KeepNote(
          'Member counts are never shown, so a big church and a small group are equal. Circles are '
          'compared by how many times they have finished the Bible.',
        ),
        const FinePrint(
          'These circles are example data for the demo. Nothing here is saved or shared.',
          center: false,
        ),
      ],
    );
  }
}

/// One circle: artwork, visibility and kind, its name, how far through the Bible it is, and either
/// an unread badge or the percentage. Laid out like [BookRow], the prototype's card of the same shape.
class _CircleCard extends StatelessWidget {
  const _CircleCard({required this.circle, required this.seed});

  final Circle circle;
  final int seed;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: Key('circle-${circle.id}'),
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // The prototype opens the circle's own page here. That page is not built, so rather than
        // look broken or look finished, it says what it is.
        onTap: () => services.toasts.show('${circle.name} is example data in this demo.'),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PhotoCard(
                scene: circle.scene,
                seed: seed,
                width: 64,
                height: 64,
                radius: 16,
                shade: false,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _VisibilityPill(circle.visibility),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      circle.kind.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        height: 1.2,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: .5,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                circle.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.h3,
                              ),
                              Text(
                                circle.progressLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.small.copyWith(fontFeatures: AppText.tabular),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        if (circle.newCount > 0)
                          CountBadge('${circle.newCount}')
                        else
                          Text(
                            '${circle.percent}%',
                            style: AppText.small.copyWith(fontFeatures: AppText.tabular),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ProgressBar(value: circle.percent / 100),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Public" in green, "Private" in the quiet soft grey, as the prototype's `.vis` chip.
class _VisibilityPill extends StatelessWidget {
  const _VisibilityPill(this.visibility);

  final CircleVisibility visibility;

  @override
  Widget build(BuildContext context) {
    final isPublic = visibility == CircleVisibility.public;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isPublic ? AppColors.good.withValues(alpha: .14) : AppColors.soft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(
          visibility.label,
          style: TextStyle(
            fontSize: 10.5,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: isPublic ? AppColors.good : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
