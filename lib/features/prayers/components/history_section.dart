import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../models/prayer_request.dart';
import '../sheets/love_gift_sheet.dart';
import '../sheets/pray_again_sheet.dart';

/// Your past requests: the text, God answered or still praying, and everyone who prayed.
class HistorySection extends StatelessWidget {
  const HistorySection({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.prayers], builder: _build);

  Widget _build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        const KeepNote(
          'Voice prayers are deleted after 24 hours. What stays here is the text, its status, and the names of '
          'everyone who prayed, across every round.',
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([for (final h in services.prayers.history) _HistoryCard(entry: h)], 10),
        ),
      ], 24),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final h = entry;
    Future<void> answered() async {
      await services.prayers.markAnswered(h.id);
      services.toasts.show('Praise God! You can now send a love gift.');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(h.title, style: AppText.h3)),
              const SizedBox(width: 12),
              StatusPill(h.answered ? 'God answered' : 'Still praying', positive: h.answered),
            ],
          ),
          Row(
            children: [
              FaceStack(people: [for (final id in h.prayerIds) personById(id)]),
              const SizedBox(width: 10),
              Flexible(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatCount(h.people),
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
                      ),
                      const TextSpan(text: ' people prayed'),
                    ],
                  ),
                  style: AppText.small.copyWith(fontFeatures: AppText.tabular),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: 10,
            runSpacing: 4,
            children: [
              Text('Round ${h.round}', style: AppText.small),
              Text('Since ${h.since}', style: AppText.small),
              Text(h.postedToday ? 'On the wall now' : 'Last posted ${h.lastPosted}', style: AppText.small),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: h.answered
                ? [
                    AppButton(
                      label: h.gifted ? 'Gift sent' : 'Love gift',
                      icon: LucideIcons.gift,
                      small: true,
                      variant: h.gifted ? AppButtonVariant.white : AppButtonVariant.dark,
                      onPressed: h.gifted ? null : () => showLoveGiftSheet(context, h.id),
                    ),
                  ]
                : [
                    AppButton(
                      key: Key('pray-again-${h.id}'),
                      label: h.postedToday ? 'Posted today' : 'Pray again',
                      icon: LucideIcons.refreshCw,
                      small: true,
                      onPressed: h.postedToday ? null : () => showPrayAgainSheet(context, h.id),
                    ),
                    AppButton(label: 'God answered', small: true, variant: AppButtonVariant.white, onPressed: answered),
                  ],
          ),
        ], 10),
      ),
    );
  }
}
