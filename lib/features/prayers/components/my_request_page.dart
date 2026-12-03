import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../models/prayer_request.dart';
import '../sheets/love_gift_sheet.dart';
import 'my_requests_section.dart';
import 'prayer_voice_row.dart';
import 'request_body.dart';

/// One of your requests on its own page: everyone who prayed, Play all, and God answered (then a
/// love gift).
class MyRequestPage extends StatelessWidget {
  const MyRequestPage({super.key, required this.request});

  final MyRequest request;

  @override
  Widget build(BuildContext context) {
    final prayers = services.prayers;
    final m = request;
    final voices = m.voices;

    Future<void> answered() async {
      await prayers.markAnswered(m.id);
      services.toasts.show('Praise God! You can now send a love gift.');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        Row(
          children: [
            CircleIconButton(
              icon: LucideIcons.chevronLeft,
              iconSize: 20,
              semanticLabel: 'Back to your requests',
              onPressed: prayers.closeMyRequest,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Your request',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink),
              ),
            ),
            CapChip('${m.hoursLeft}h left'),
          ],
        ),
        PhotoCard(
          scene: m.artwork,
          seed: 11,
          height: 190,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PillRow(
                left: Pill(m.anonymous ? 'Posted anonymously' : 'Posted with your name'),
                right: Pill(
                  m.answered ? 'God answered' : '${m.prayedCount} / ${PrayerRequest.maxPrayers} prayers',
                  light: true,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(m.title, style: AppText.h2.copyWith(color: AppColors.card)),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('${m.prayedCount}', style: AppText.bigNumber.copyWith(color: AppColors.card)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'people prayed for you',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: AppColors.card.withValues(alpha: .85)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
        if (m.kind == RequestKind.text && m.text != null)
          WrittenRequest(text: m.text!, big: true, label: 'Your written request'),
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Play all',
                icon: Icons.play_arrow_rounded,
                expand: true,
                onPressed: voices.isEmpty
                    ? null
                    : () {
                        final queue = myPrayerQueue(m, onlyNew: false);
                        prayers.heardAll(m.id);
                        services.player.playQueue(queue);
                      },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: m.answered
                  ? AppButton(
                      label: m.gifted ? 'Gift sent' : 'Love gift',
                      icon: LucideIcons.gift,
                      variant: AppButtonVariant.white,
                      expand: true,
                      onPressed: m.gifted ? null : () => showLoveGiftSheet(context, m.id),
                    )
                  : AppButton(
                      label: 'God answered',
                      variant: AppButtonVariant.white,
                      expand: true,
                      onPressed: answered,
                    ),
            ),
          ],
        ),
        KeepNote(
          'The voices are kept for ${m.hoursLeft} more hours, then deleted to save storage. Your request text '
          'and the names of everyone who prayed stay in History, so you can pray again or thank them later.',
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            if (voices.isEmpty) const FinePrint('No prayers yet. Your request is on the wall now.'),
            for (var i = 0; i < voices.length; i++)
              PrayerVoiceRow(
                voice: voices[i],
                playKey: 'mine-${m.id}-$i',
                requestTitle: m.title,
                waveSeed: i + 3,
                bars: 18,
                textWidth: 116,
                trailing: [if (m.isNew(i)) const CountBadge('new')],
                onPlayed: () => prayers.heardPrayer(m.id, i),
              ),
            if (m.prayedCount > voices.length)
              FinePrint('+ ${formatCount(m.prayedCount - voices.length)} more prayers'),
          ], 8),
        ),
      ], 24),
    );
  }
}
