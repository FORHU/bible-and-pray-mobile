import 'dart:async';

import 'package:clock/clock.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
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
    _retryTimer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final clip = _recorder.clip;
    if (_sending || _sent || clip == null || _secondsUntilRetry > 0) return;
    setState(() {
      _sending = true;
      _error = null;
    });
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
              ? 'Please wait a moment, then tap Send again.'
              : 'Your recording is still here. You can send the same take again.';
          return;
        }
        _error = switch (error.code) {
          'already_prayed_today' =>
            'You have already prayed for this request today.',
          'prayer_limit_reached' =>
            'This request reached 100 prayers. You can still listen.',
          'request_expired' => 'This request has ended.',
          _ => error.message,
        };
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _failedClip = clip;
          _error = 'Could not send your prayer. Check your connection and try again.';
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
        if (_sent) {
          return const SheetBody(
            children: [
              SuccessView(
                title: 'Prayer sent',
                body: 'Your voice is available to them until this request day ends, then the recording is deleted.',
              ),
            ],
          );
        }
        final prayers = services.prayers;
        final request = prayers.findRequestById(widget.requestId);
        if (request == null) {
          return const SheetBody(
            children: [
              SheetHeader(
                kicker: 'Prayer Wall',
                title: 'This request has ended',
              ),
              Text(
                'The 24-hour prayer day is over. Its recordings are no longer available.',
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
              kicker:
                  '${request.hoursLeft} hours left · ${request.author}, ${request.place}',
              title: request.title,
            ),
            RequestBody(request: request, big: true),
            SectionHeader(
              'Voice prayers',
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
                          '+ ${formatCount(n - voices.length)} more prayers',
                          chevron: true,
                        ),
                      ),
                    ),
                  ),
              ], 8),
            ),
            if (full)
              const SizedBox.shrink()
            else if (prayers.hasPrayed(request.id) && !_sending)
              const SuccessView(
                title: 'You prayed',
                body: 'Your 20-second prayer was delivered. They will hear your voice.',
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  const Text('Pray for them', style: AppText.h2),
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
                    label: 'Speak a short prayer',
                    playbackText: 'Lord, please be with them today. Amen.',
                  ),
                  AppButton(
                    label: _sending
                        ? 'Sending…'
                        : waitSeconds > 0 &&
                              _recorder.phase == RecorderPhase.done
                        ? 'Send in ${formatClock(waitSeconds)}'
                        : 'Send my prayer',
                    expand: true,
                    onPressed:
                        !_sending &&
                            waitSeconds == 0 &&
                            _recorder.phase == RecorderPhase.done &&
                            _recorder.clip != null
                        ? _send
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.warmSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(LucideIcons.heart, size: 18, color: AppColors.noteText),
          SizedBox(width: 10),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'This request is full.',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                  TextSpan(
                    text:
                        ' ${PrayerRequest.maxPrayers} people have prayed, so recording is closed. You can still '
                        'listen to every prayer.',
                  ),
                ],
              ),
              style: TextStyle(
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
