import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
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
          () => _error = AppLocalizations.of(context).voicesLoadAllFailed,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: services.player,
      builder: (context, _) => SheetBody(
        children: [
          SheetHeader(kicker: l10n.prayerWallKicker, title: widget.title),
          if (_loading) const LinearProgressIndicator(),
          if (_error != null)
            Row(
              children: [
                Expanded(child: Text(_error!, style: AppText.small)),
                TextButton(onPressed: _load, child: Text(l10n.bibleActionRetry)),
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
                  l10n.voicesNoneForRequest,
                  style: AppText.small,
                ),
            ], 8),
          ),
        ],
      ),
    );
  }
}

/// "Prayer partner", for a [PlaybackItem] built with no [BuildContext] (a pure prayer-voice
/// construction, reachable from outside any widget), kept in step with the ARB catalogs by hand
/// instead, for the same reason as [Reader._you].
String prayerPartnerFallbackName(String localeCode) => switch (localeCode) {
  'ko' => '기도 동반자',
  'es' => 'Compañero de oración',
  'tl' => 'Kasamang nananalangin',
  'ja' => '祈りの仲間',
  _ => 'Prayer partner',
};

/// "Prayer from {name}", for the same reason as [prayerPartnerFallbackName].
String prayerFromNameLabel(String localeCode, String name) => switch (localeCode) {
  'ko' => '$name의 기도',
  'es' => 'Oración de $name',
  'tl' => 'Panalangin mula kay $name',
  'ja' => '$nameさんの祈り',
  _ => 'Prayer from $name',
};

/// "{name}'s prayer": the request's own voice, by the person who asked for it — a different
/// identity from whoever is praying in response (see [prayerFromNameLabel]), for the same reason
/// as [prayerPartnerFallbackName]. Only used once a real display name is known; an anonymous
/// request or one with no name on file keeps the generic "Your request"/"Their request" label
/// instead (see [requesterLabelFor]), rather than invent an identity.
String requesterPrayerLabel(String localeCode, String name) => switch (localeCode) {
  'ko' => '$name의 기도',
  'es' => 'La oración de $name',
  'tl' => 'Panalangin ni $name',
  'ja' => '$nameさんの祈り',
  _ => "$name's prayer",
};

/// [PrayerRequest.author] values that are not a real name (see its own doc comment): the
/// backend sends the literal "Anonymous" when the owner chose to hide their name, and "A prayer
/// partner" when they didn't but have none on file. Neither is ever wrapped in a possessive label.
const _notARealName = {'Anonymous', 'A prayer partner'};

/// The request's voice-playback title: "{name}'s prayer" once [request]'s owner has a real,
/// known display name, or the existing generic ownership label when the name is anonymous,
/// missing, or not yet loaded.
String requesterLabelFor(AppLocalizations l10n, String localeCode, PrayerRequest request) {
  final author = request.author.trim();
  final hasRealName = author.isNotEmpty && !_notARealName.contains(author);
  if (hasRealName) return requesterPrayerLabel(localeCode, author);
  return request.isMine ? l10n.yourRequestLabel : l10n.theirRequestLabel;
}

/// What the player shows while [voice] plays: "Prayer from Maria Santos", then the request title.
PlaybackItem prayerPlayback(
  VoicePrayer voice, {
  required String key,
  required String requestTitle,
  void Function()? onStarted,
}) {
  final localeCode = services.locale.language.code;
  final person = _mockPerson(voice);
  final name = voice.displayName ?? person?.name ?? prayerPartnerFallbackName(localeCode);
  final audioUrl = _usablePrayerAudioUrl(voice.audioUrl);
  return PlaybackItem(
    key: key,
    label: prayerFromNameLabel(localeCode, name),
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
    this.responseTint = false,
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

  /// The Wall card's warm-tan look for a response under the original recording. Scoped to this
  /// row only: [VoiceRow]'s own `compact` background is unchanged for every other caller.
  final bool responseTint;
  final List<Widget> trailing;

  /// Called only after the playback engine confirms that the voice has started.
  final VoidCallback? onStarted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final localeCode = services.locale.language.code;
    final person = _mockPerson(voice);
    final name = voice.displayName ?? person?.name ?? prayerPartnerFallbackName(localeCode);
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
          color: responseTint ? AppColors.warmSoft : (compact ? AppColors.bg : AppColors.card),
          borderRadius: BorderRadius.circular(compact ? 16 : 18),
          border: responseTint ? null : Border.all(color: AppColors.line),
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
                    prayerFromNameLabel(localeCode, name),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  Text(
                    l10n.prayerRecordingUnavailable,
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }
    final location = voice.city ?? person?.city ?? l10n.locationNotShared;
    return ListenableBuilder(
      listenable: services.player,
      builder: (context, _) {
        final loading = services.player.isLoading(playKey);
        final failed = services.player.hasError(playKey);
        final playing = services.player.isPlaying(playKey);
        return VoiceRow(
          title: name,
          subtitle: failed
              ? l10n.bibleCouldNotPlayRetry
              : loading
              ? l10n.bibleLoadingRecording
              : l10n.requestLocationDuration(location, formatClock(voice.seconds)),
          textWidth: textWidth,
          compact: compact,
          backgroundColor: responseTint ? AppColors.warmSoft : null,
          borderColor: responseTint ? Colors.transparent : null,
          playLabel: failed
              ? l10n.retryPrayerFromName(name)
              : l10n.playPrayerFromName(name),
          stopLabel: l10n.stopPrayerFromName(name),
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
