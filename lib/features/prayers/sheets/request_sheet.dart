import 'dart:async';

import 'package:clock/clock.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/audio/recorder.dart';
import '../../../shared/audio/recorder_controller.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/recorder_panel.dart';
import '../../../shared/components/sheet.dart';
import '../components/prayer_voice_row.dart';
import '../components/request_body.dart';
import '../models/prayer_request.dart';

Future<void> showRequestSheet(BuildContext context, String requestId) =>
    showAppSheet<void>(context, (_) => RequestSheet(requestId: requestId));

/// Hear someone's request and the prayers so far, and answer with a 20-second voice prayer.
/// At 100 prayers recording closes; listening stays open.
class RequestSheet extends StatefulWidget {
  const RequestSheet({super.key, required this.requestId});

  static const maxSeconds = 20;
  static const shownVoices = 4;

  final String requestId;

  @override
  State<RequestSheet> createState() => _RequestSheetState();
}

class _RequestSheetState extends State<RequestSheet> {
  late final _recorder = RecorderController(
    maxSeconds: RequestSheet.maxSeconds,
    recorder: services.newRecorder(),
  );
  bool _sent = false;
  bool _sending = false;
  String? _error;
  RecordedClip? _failedClip;
  DateTime? _retryAt;
  Timer? _retryTimer;

  @override
  void initState() {
    super.initState();
    services.prayers.pauseWallChecks();
  }

  int get _secondsUntilRetry {
    final remaining = _retryAt?.difference(clock.now()).inMicroseconds ?? 0;
    if (remaining <= 0) return 0;
    return (remaining + Duration.microsecondsPerSecond - 1) ~/
        Duration.microsecondsPerSecond;
  }

  void _setRetryDeadline(DateTime? deadline) {
    _retryTimer?.cancel();
    _retryAt = deadline;
    if (_secondsUntilRetry == 0) return;
    _retryTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsUntilRetry == 0) timer.cancel();
      setState(() {});
    });
  }

  @override
  void dispose() {
    services.prayers.resumeWallChecks();
    _retryTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _send(BuildContext context) async {
    final clip = _recorder.clip;
    if (_sending || _sent || clip == null || _secondsUntilRetry > 0) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    try {
      await services.prayers.pray(widget.requestId, clip.length, clip: clip);
      if (mounted) setState(() => _sent = true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _failedClip = clip;
        if (error is RateLimited) {
          _setRetryDeadline(error.retryAt);
          _error = error.retryAt == null
              ? l10n.waitThenSendAgainError
              : l10n.recordingStillHereError;
          return;
        }
        if (error is NetworkError) {
          _error = l10n.offlineConnectRetry;
          return;
        }
        _error = switch (error.code) {
          'already_prayed_today' => l10n.alreadyPrayedTodayError,
          'prayer_limit_reached' => l10n.requestReachedMaxPrayersError,
          'request_expired' => l10n.requestExpiredError,
          _ => error.message,
        };
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _failedClip = clip;
          _error = l10n.sendPrayerFailedError;
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        services.prayers,
        services.player,
        _recorder,
      ]),
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        if (_sent) {
          return SheetBody(
            children: [
              SuccessView(
                title: l10n.prayerSentTitle,
                body: l10n.prayerSentBody,
              ),
            ],
          );
        }
        final prayers = services.prayers;
        final request = prayers.findRequestById(widget.requestId);
        if (request == null) {
          return SheetBody(
            children: [
              SheetHeader(
                kicker: l10n.prayerWallKicker,
                title: l10n.requestEndedTitle,
              ),
              Text(
                l10n.requestEndedBody,
                style: AppText.muted,
              ),
            ],
          );
        }
        final waitSeconds = _secondsUntilRetry;
        final full = request.isFull;
        final n = prayers.prayedCount(request);
        final voices = request.voices.take(RequestSheet.shownVoices).toList();
        return SheetBody(
          children: [
            SheetHeader(
              kicker: l10n.requestSheetKicker(request.hoursLeft, request.author, request.place),
              title: request.title,
            ),
            RequestBody(request: request, big: true),
            SectionHeader(
              l10n.voicePrayersHeader,
              trailing: CapChip('$n / ${PrayerRequest.maxPrayers}', full: full),
            ),
            if (full) const _FullNote(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                for (var k = 0; k < voices.length; k++)
                  PrayerVoiceRow(
                    voice: voices[k],
                    playKey: 'rp-${request.id}-$k',
                    requestTitle: request.title,
                    waveSeed: k + request.title.length,
                  ),
                if (n > voices.length)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      onTap: () => showAllPrayerVoicesSheet(
                        context,
                        title: request.title,
                        requestId: request.id,
                        roundId: request.roundId ?? '',
                        voices: request.voices,
                        total: n,
                        keyPrefix: 'rp-${request.id}-all',
                      ),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: LinkLabel(
                          l10n.morePrayersLinkLabel(n - voices.length),
                          chevron: true,
                        ),
                      ),
                    ),
                  ),
              ], 8),
            ),
            if (request.isMine)
              Text(l10n.cannotPrayOwnRequestNote, style: AppText.muted)
            else if (full)
              const SizedBox.shrink()
            else if (prayers.hasPrayed(request.id) && !_sending)
              SuccessView(
                title: l10n.requestYouPrayedTag,
                body: l10n.youPrayedBody,
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  Text(l10n.prayForThemTitle, style: AppText.h2),
                  if (_error != null && identical(_failedClip, _recorder.clip))
                    Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.flag,
                        fontSize: 13,
                      ),
                    ),
                  RecorderPanel(
                    controller: _recorder,
                    label: l10n.speakShortPrayerLabel,
                    playbackText: l10n.prayerPlaybackSampleText,
                  ),
                  AppButton(
                    label: _sending
                        ? l10n.sendingEllipsis
                        : waitSeconds > 0 &&
                              _recorder.phase == RecorderPhase.done
                        ? l10n.sendInCountdown(formatClock(waitSeconds))
                        : l10n.sendMyPrayerButton,
                    expand: true,
                    onPressed:
                        !_sending &&
                            waitSeconds == 0 &&
                            _recorder.phase == RecorderPhase.done &&
                            _recorder.clip != null
                        ? () => _send(context)
                        : null,
                  ),
                ], 12),
              ),
          ],
        );
      },
    );
  }
}

class _FullNote extends StatelessWidget {
  const _FullNote();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warmSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(LucideIcons.heart, size: 18, color: AppColors.noteText),
          const SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: l10n.requestFullBold,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  TextSpan(
                    text: l10n.requestFullRest(PrayerRequest.maxPrayers),
                  ),
                ],
              ),
              style: const TextStyle(
                fontSize: 13,
                height: 1.4,
                color: AppColors.noteText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
