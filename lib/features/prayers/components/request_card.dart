import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../models/prayer_request.dart';
import '../sheets/request_sheet.dart';
import 'prayer_voice_row.dart';
import 'request_body.dart';

/// A request on the wall: what they asked, the hours left, who prayed (out of 100, the first few
/// playable right here), and Pray.
class RequestCard extends StatelessWidget {
  const RequestCard({super.key, required this.request});

  static const shownVoices = 3;

  final PrayerRequest request;

  @override
  Widget build(BuildContext context) {
    final prayers = services.prayers;
    final prayed = prayers.hasPrayed(request.id);
    final full = request.isFull;
    final n = prayers.prayedCount(request);
    final shown = request.voices.take(shownVoices).toList();
    void open() => showRequestSheet(context, request.id);
    String dayLabel() {
      final day = request.day;
      if (day == null) return 'Today';
      const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${months[day.month - 1]} ${day.day}';
    }
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${dayLabel()} · ${request.category ?? 'Prayer'}', style: AppText.small.copyWith(color: AppColors.warmText, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 5),
                    InkWell(
                      onTap: open,
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(request.title, style: AppText.h3.copyWith(fontSize: 17)),
                          const SizedBox(height: 4),
                          Text(
                            '${request.author} · ${request.place}${request.round > 1 ? ' · round ${request.round}' : ''}',
                            style: AppText.small,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: request.saved ? 'Remove from saved' : 'Save request',
                onPressed: () async {
                  try {
                    await prayers.setSaved(request.id, !request.saved);
                  } catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not update saved requests. Try again.')));
                    }
                  }
                },
                icon: Icon(request.saved ? LucideIcons.star : LucideIcons.star, color: request.saved ? AppColors.star : AppColors.muted, size: 20),
              ),
              const SizedBox(width: 4),
              CountdownRing(hoursLeft: request.hoursLeft, totalHours: PrayerRequest.openHours),
            ],
          ),
          RequestBody(request: request),
          Row(
            children: [
              const Expanded(
                child: Text('Who prayed', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              CapChip('$n / ${PrayerRequest.maxPrayers}', full: full),
            ],
          ),
          if (shown.isEmpty)
            const Text('No one has prayed yet. Be the first voice.', style: AppText.small)
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                for (var k = 0; k < shown.length; k++)
                  PrayerVoiceRow(
                    voice: shown[k],
                    playKey: 'rp-${request.id}-$k',
                    requestTitle: request.title,
                    waveSeed: k + request.title.length,
                    bars: 12,
                    textWidth: 104,
                    compact: true,
                  ),
              ], 6),
            ),
          Row(
            children: [
              Expanded(
                child: n > shown.length
                    ? Align(
                        alignment: Alignment.centerLeft,
                        child: InkWell(
                          onTap: open,
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: LinkLabel('+ ${formatCount(n - shown.length)} more prayers', chevron: true),
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              if (prayed)
                const StatusTag('You prayed', positive: true)
              else if (full)
                AppButton(label: 'Full · listen', variant: AppButtonVariant.white, small: true, onPressed: open)
              else
                AppButton(label: 'Pray', icon: LucideIcons.mic, small: true, onPressed: open),
            ],
          ),
        ], 12),
      ),
    );
  }
}
