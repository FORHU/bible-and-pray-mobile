import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/sheet.dart';
import '../../../shared/components/voice.dart';
import '../../../shared/people.dart';
import '../models/prayer_request.dart';

/// Opens every prayer voice for a request, not just the first few shown in a card or sheet.
Future<void> showAllPrayerVoicesSheet(
  BuildContext context, {
  required String title,
  required String requestId,
  required String roundId,
  required List<VoicePrayer> voices,
  required int total,
  required String keyPrefix,
}) => showAppSheet<void>(
  context,
  (_) => _AllPrayerVoicesSheet(
    title: title,
    requestId: requestId,
    roundId: roundId,
    voices: voices,
    total: total,
    keyPrefix: keyPrefix,
  ),
);

class _AllPrayerVoicesSheet extends StatefulWidget {
  const _AllPrayerVoicesSheet({
    required this.title,
    required this.requestId,
    required this.roundId,
    required this.voices,
    required this.total,
    required this.keyPrefix,
  });

  final String title;
  final String requestId;
  final String roundId;
  final List<VoicePrayer> voices;
  final int total;
  final String keyPrefix;

  @override
  State<_AllPrayerVoicesSheet> createState() => _AllPrayerVoicesSheetState();
}

class _AllPrayerVoicesSheetState extends State<_AllPrayerVoicesSheet> {
  late List<VoicePrayer> _voices = widget.voices;
  String? _error;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (_voices.length < widget.total) unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await services.prayers.fetchAllPrayerResponses(
        requestId: widget.requestId,
        roundId: widget.roundId,
        expectedTotal: widget.total,
      );
      if (!mounted) return;
      setState(() => _voices = page.items);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'Could not load every prayer. Check your connection and retry.',
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: services.player,
      builder: (context, _) => SheetBody(
        children: [
          SheetHeader(kicker: 'Prayer Wall', title: widget.title),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Row(
              children: [
                Expanded(child: Text(_error!, style: AppText.small)),
                TextButton(onPressed: _load, child: const Text('Retry')),
              ],
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              for (var i = 0; i < _voices.length; i++)
                PrayerVoiceRow(
                  voice: _voices[i],
                  playKey: '${widget.keyPrefix}-$i',
                  requestTitle: widget.title,
                  waveSeed: i + widget.title.length,
                ),
              if (!_loading && _error == null && _voices.isEmpty)
                Text(
                  'No prayer recordings are available for this request.',
                  style: AppText.small,
                ),
            ], 8),
          ),
        ],
      ),
    );
  }
}

/// What the player shows while [voice] plays: "Prayer from Maria Santos", then the request title.
PlaybackItem prayerPlayback(
  VoicePrayer voice, {
  required String key,
  required String requestTitle,
  void Function()? onStarted,
}) {
  final person = _mockPerson(voice);
  final name = voice.displayName ?? person?.name ?? 'Prayer partner';
  final audioUrl = _usablePrayerAudioUrl(voice.audioUrl);
  return PlaybackItem(
    key: key,
    label: 'Prayer from $name',
    subtitle: requestTitle,
    text: voice.transcript,
    voice: person == null ? 0 : mockPeople.indexOf(person),
    url: audioUrl,
    localPath: voice.localPath,
    // Example prayers have no URL; the bundled clip is what makes one of them audible. A real
    // recording still wins in audioSourceOf, so this cannot shadow audio from the API.
    assetPath: voice.audioAsset,
    requiresAuthentication: voice.requiresAuthentication,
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

Person? _mockPerson(VoicePrayer voice) {
  if (!voice.isExamplePerson) return null;
  for (final person in mockPeople) {
    if (person.id == voice.personId) return person;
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
    final person = _mockPerson(voice);
    final name = voice.displayName ?? person?.name ?? 'Prayer partner';
    final audioUrl = _usablePrayerAudioUrl(voice.audioUrl);
    // Playable means a URL or a bundled clip. Without either, a repository that does not simulate
    // missing audio says so plainly rather than offering a play button that would do nothing.
    final playable =
        audioUrl != null ||
        (voice.localPath?.isNotEmpty ?? false) ||
        voice.audioAsset != null;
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
    return ListenableBuilder(
      listenable: services.player,
      builder: (context, _) {
        final loading = services.player.isLoading(playKey);
        final failed = services.player.hasError(playKey);
        final playing = services.player.isPlaying(playKey);
        return VoiceRow(
          title: name,
          subtitle: failed
              ? 'Could not play - tap to retry'
              : loading
              ? 'Loading recording...'
              : '$location · ${formatClock(voice.seconds)}',
          textWidth: textWidth,
          compact: compact,
          playLabel: failed
              ? 'Retry prayer from $name'
              : 'Play prayer from $name',
          stopLabel: 'Stop prayer from $name',
          showStop: playing,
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
          onStop: services.player.stop,
          wave: WaveMini(seed: waveSeed, bars: bars, active: playing),
          trailing: trailing,
        );
      },
    );
  }
}
