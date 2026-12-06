import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../models/prayer_request.dart';

/// What the player shows while [voice] plays: "Prayer from Maria Santos", then the request title.
PlaybackItem prayerPlayback(
  VoicePrayer voice, {
  required String key,
  required String requestTitle,
  void Function()? onStarted,
}) {
  final person = _mockPerson(voice.personId);
  final name = voice.name ?? person?.name ?? 'Prayer partner';
  final audioUrl = _usablePrayerAudioUrl(voice.audioUrl);
  return PlaybackItem(
    key: key,
    label: 'Prayer from $name',
    subtitle: requestTitle,
    text: voice.transcript,
    voice: person == null ? 0 : mockPeople.indexOf(person),
    url: audioUrl,
    // Example prayers have no URL; the bundled clip is what makes one of them audible. A real
    // recording still wins in audioSourceOf, so this cannot shadow audio from the API.
    assetPath: voice.audioAsset,
    requiresAuthentication: audioUrl != null,
    onStarted: onStarted,
  );
}

String? _usablePrayerAudioUrl(String? value) {
  final url = value?.trim();
  if (url == null || url.isEmpty) return null;
  final uri = Uri.tryParse(url);
  if (uri == null ||
      (uri.scheme != 'http' && uri.scheme != 'https') ||
      uri.host.isEmpty) {
    return null;
  }
  return url;
}

Person? _mockPerson(String id) {
  for (final person in mockPeople) {
    if (person.id == id) return person;
  }
  return null;
}

/// One voice prayer in a list: play button, who, where and how long, and a waveform that turns
/// dark while it plays.
class PrayerVoiceRow extends StatelessWidget {
  const PrayerVoiceRow({
    super.key,
    required this.voice,
    required this.playKey,
    required this.requestTitle,
    required this.waveSeed,
    this.bars = 14,
    this.textWidth = 110,
    this.compact = false,
    this.trailing = const [],
    this.onStarted,
  });

  final VoicePrayer voice;
  final String playKey;
  final String requestTitle;
  final int waveSeed;
  final int bars;
  final double textWidth;
  final bool compact;
  final List<Widget> trailing;

  /// Called only after the playback engine confirms that the voice has started.
  final VoidCallback? onStarted;

  @override
  Widget build(BuildContext context) {
    final person = _mockPerson(voice.personId);
    final name = voice.name ?? person?.name ?? 'Prayer partner';
    final audioUrl = _usablePrayerAudioUrl(voice.audioUrl);
    // Playable means a URL or a bundled clip. Without either, a repository that does not simulate
    // missing audio says so plainly rather than offering a play button that would do nothing.
    final playable = audioUrl != null || voice.audioAsset != null;
    if (!playable && !services.prayers.simulatesMissingRequestAudio) {
      return Container(
        key: Key('prayer-audio-unavailable-$playKey'),
        padding: compact
            ? const EdgeInsets.fromLTRB(6, 6, 10, 6)
            : const EdgeInsets.fromLTRB(8, 8, 12, 8),
        decoration: BoxDecoration(
          color: compact ? AppColors.bg : AppColors.card,
          borderRadius: BorderRadius.circular(compact ? 16 : 18),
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
                    'Prayer from $name',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  const Text(
                    'Prayer recording unavailable or expired',
                    style: TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final location = voice.city ?? person?.city ?? 'Location not shared';
    final loading = services.player.isLoading(playKey);
    final failed = services.player.hasError(playKey);
    return VoiceRow(
      title: name,
      subtitle: failed
          ? 'Could not play - tap to retry'
          : loading
          ? 'Loading recording...'
          : '$location · ${formatClock(voice.seconds)}',
      textWidth: textWidth,
      compact: compact,
      playLabel: failed ? 'Retry prayer from $name' : 'Play prayer from $name',
      onPlay: () {
        services.player.play(
          prayerPlayback(
            voice,
            key: playKey,
            requestTitle: requestTitle,
            onStarted: onStarted,
          ),
        );
      },
      wave: WaveMini(
        seed: waveSeed,
        bars: bars,
        active: services.player.isPlaying(playKey),
      ),
      trailing: trailing,
    );
  }
}
