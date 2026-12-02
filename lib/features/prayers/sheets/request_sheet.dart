import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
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
  late final _recorder = RecorderController(maxSeconds: RequestSheet.maxSeconds, recorder: services.newRecorder());
  bool _sent = false;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    await services.prayers.pray(widget.requestId, _recorder.clip!.length);
    if (mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([services.prayers, services.player, _recorder]),
      builder: (context, _) {
        if (_sent) {
          return const SheetBody(
            children: [
              SuccessView(
                title: 'Prayer sent',
                body:
                    'Your voice is now in their inbox for 24 hours. Your name stays with their request, so if '
                    'they send a love gift later, you get a share.',
              ),
            ],
          );
        }
        final prayers = services.prayers;
        final request = prayers.requestById(widget.requestId);
        final full = request.isFull;
        final n = prayers.prayedCount(request);
        final voices = request.voices.take(RequestSheet.shownVoices).toList();
        return SheetBody(
          children: [
            SheetHeader(
              kicker: '${request.hoursLeft} hours left · ${request.author}, ${request.place}',
              title: request.title,
            ),
            RequestBody(request: request, big: true),
            SectionHeader('Voice prayers', trailing: CapChip('$n / ${PrayerRequest.maxPrayers}', full: full)),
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
                if (n > voices.length) FinePrint('+ ${formatCount(n - voices.length)} more prayers'),
              ], 8),
            ),
            if (full)
              const SizedBox.shrink()
            else if (prayers.hasPrayed(request.id))
              const SuccessView(
                title: 'You prayed',
                body: 'Your 20-second prayer was delivered. They will hear your voice.',
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  const Text('Pray for them', style: AppText.h2),
                  RecorderPanel(
                    controller: _recorder,
                    label: 'Speak a short prayer',
                    playbackText: 'Lord, please be with them today. Amen.',
                  ),
                  AppButton(
                    label: 'Send my prayer',
                    expand: true,
                    onPressed: _recorder.phase == RecorderPhase.done && _recorder.clip != null ? _send : null,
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
      decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(18)),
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
                    style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.ink),
                  ),
                  TextSpan(
                    text:
                        ' ${PrayerRequest.maxPrayers} people have prayed, so recording is closed. You can still '
                        'listen to every prayer.',
                  ),
                ],
              ),
              style: TextStyle(fontSize: 13, height: 1.4, color: AppColors.noteText),
            ),
          ),
        ],
      ),
    );
  }
}
