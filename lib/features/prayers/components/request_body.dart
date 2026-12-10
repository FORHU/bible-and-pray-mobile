import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/voice.dart';
import '../models/prayer_request.dart';
import 'prayer_voice_row.dart';

/// What a request says: their written words, their voice (play it), or both, shown as independent
/// blocks since [PrayerRequest.text] and [PrayerRequest.kind] are no longer mutually exclusive.
class RequestBody extends StatelessWidget {
  const RequestBody({super.key, required this.request, this.big = false, this.textLabel});

  final PrayerRequest request;

  /// The larger version at the top of the request sheet.
  final bool big;

  /// Overrides the written block's default "Written request" tag, e.g. for the owner's own view.
  final String? textLabel;

  @override
  Widget build(BuildContext context) {
    final text = request.text;
    if (request.kind != RequestKind.voice) {
      return WrittenRequest(text: text ?? request.transcript, big: big, label: textLabel);
    }
    final voice = _VoiceBody(request: request, big: big);
    if (text == null) return voice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WrittenRequest(text: text, big: big, label: textLabel),
        SizedBox(height: big ? 12 : 8),
        voice,
      ],
    );
  }
}

class _VoiceBody extends StatelessWidget {
  const _VoiceBody({required this.request, required this.big});

  final PrayerRequest request;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode = services.locale.language.code;
    final title = requesterLabelFor(l10n, localeCode, request);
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
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    l10n.requestRecordingUnavailable,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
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
          title: title,
          subtitle: failed
              ? l10n.bibleCouldNotPlayRetry
              : loading
              ? l10n.bibleLoadingRecording
              : l10n.requestVoiceDuration(formatClock(request.requestSeconds)),
          textWidth: 92,
          compact: !big,
          playLabel: failed
              ? (request.isMine ? l10n.requestRetryYourRequestRecording : l10n.requestRetryTheirRequestRecording)
              : (request.isMine ? l10n.requestPlayYourRequest : l10n.requestPlayTheirRequest),
          stopLabel: request.isMine ? l10n.requestStopYourRequest : l10n.requestStopTheirRequest,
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
    this.label,
  });

  final String text;
  final bool big;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final resolvedLabel = label ?? AppLocalizations.of(context).writtenRequestLabel;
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
                resolvedLabel,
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
