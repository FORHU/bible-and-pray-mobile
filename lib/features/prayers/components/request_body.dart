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
    final hasAudio =
        (request.requestAudioUrl?.isNotEmpty ?? false) ||
        (request.requestAudioLocalPath?.isNotEmpty ?? false);
    if (!hasAudio && !services.prayers.simulatesMissingRequestAudio) {
      return Container(
        key: Key('request-audio-unavailable-${request.id}'),
        padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
        decoration: BoxDecoration(
          color: AppColors.bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.mic_off_outlined,
              size: 20,
              color: AppColors.muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Their request',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    'Request recording unavailable or expired',
                    style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return ListenableBuilder(
      listenable: services.player,
      builder: (context, _) {
        final loading = services.player.isLoading(key);
        final failed = services.player.hasError(key);
        final playing = services.player.isPlaying(key);
        return VoiceRow(
          title: request.isMine ? 'Your request' : 'Their request',
          subtitle: failed
              ? 'Could not play - tap to retry'
              : loading
              ? 'Loading recording...'
              : 'Voice · ${formatClock(request.requestSeconds)}',
          textWidth: 92,
          compact: !big,
          playLabel: failed
              ? 'Retry ${request.isMine ? 'your' : 'their'} request recording'
              : 'Play ${request.isMine ? 'your' : 'their'} request',
          stopLabel: 'Stop ${request.isMine ? 'your' : 'their'} request',
          showStop: playing,
          onStop: services.player.stop,
          onPlay: () => services.player.play(
            PlaybackItem(
              key: key,
              label: request.title,
              subtitle: '${request.author} · ${request.place}',
              text: request.transcript,
              voice: 5,
              url: request.requestAudioUrl,
              localPath: request.requestAudioLocalPath,
              requiresAuthentication:
                  request.requestAudioRequiresAuthentication,
            ),
          ),
          wave: WaveMini(
            seed: request.title.length,
            bars: big ? 20 : 14,
            active: playing,
          ),
        );
      },
    );
  }
}

/// A written request in the scripture face, tagged "Written request".
class WrittenRequest extends StatelessWidget {
  const WrittenRequest({
    super.key,
    required this.text,
    this.big = false,
    this.label = 'Written request',
  });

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
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: AppText.scripture.copyWith(
              fontSize: big ? 19 : 16,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
