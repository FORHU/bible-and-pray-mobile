import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/voice.dart';
import '../models/prayer_request.dart';

/// What a request says: the asker's voice (play it), or their written words.
class RequestBody extends StatelessWidget {
  const RequestBody({super.key, required this.request, this.big = false});

  final PrayerRequest request;

  /// The larger version at the top of the request sheet.
  final bool big;

  @override
  Widget build(BuildContext context) {
    if (request.kind == RequestKind.text) {
      return WrittenRequest(text: request.transcript, big: big);
    }
    final key = 'req-${request.id}';
    return VoiceRow(
      title: 'Their request',
      subtitle: 'Voice · ${formatClock(request.requestSeconds)}',
      textWidth: 92,
      compact: !big,
      playLabel: 'Play their request',
      onPlay: () => services.player.play(
        PlaybackItem(
          key: key,
          label: request.title,
          subtitle: '${request.author} · ${request.place}',
          text: request.transcript,
          voice: 5,
        ),
      ),
      wave: WaveMini(seed: request.title.length, bars: big ? 20 : 14, active: services.player.isPlaying(key)),
    );
  }
}

/// A written request in the scripture face, tagged "Written request".
class WrittenRequest extends StatelessWidget {
  const WrittenRequest({super.key, required this.text, this.big = false, this.label = 'Written request'});

  final String text;
  final bool big;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: big ? AppColors.card : AppColors.bg,
        borderRadius: BorderRadius.circular(16),
        border: big ? Border.all(color: AppColors.line) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.pencil, size: 12, color: AppColors.muted),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(text, style: AppText.scripture.copyWith(fontSize: big ? 19 : 16, height: 1.4)),
        ],
      ),
    );
  }
}
