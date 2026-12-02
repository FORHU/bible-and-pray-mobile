import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../models/prayer_request.dart';

/// What the player shows while [voice] plays: "Prayer from Maria Santos", then the request title.
PlaybackItem prayerPlayback(VoicePrayer voice, {required String key, required String requestTitle}) {
  final person = personById(voice.personId);
  return PlaybackItem(
    key: key,
    label: 'Prayer from ${person.name}',
    subtitle: requestTitle,
    text: voice.transcript,
    voice: mockPeople.indexOf(person),
  );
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
    this.onPlayed,
  });

  final VoicePrayer voice;
  final String playKey;
  final String requestTitle;
  final int waveSeed;
  final int bars;
  final double textWidth;
  final bool compact;
  final List<Widget> trailing;

  /// Called when you start it, e.g. to mark it heard.
  final VoidCallback? onPlayed;

  @override
  Widget build(BuildContext context) {
    final person = personById(voice.personId);
    return VoiceRow(
      title: person.name,
      subtitle: '${person.city} · ${formatClock(voice.seconds)}',
      textWidth: textWidth,
      compact: compact,
      playLabel: 'Play prayer from ${person.name}',
      onPlay: () {
        onPlayed?.call();
        services.player.play(prayerPlayback(voice, key: playKey, requestTitle: requestTitle));
      },
      wave: WaveMini(seed: waveSeed, bars: bars, active: services.player.isPlaying(playKey)),
      trailing: trailing,
    );
  }
}
