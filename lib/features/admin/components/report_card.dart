import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../../bible/components/reader.dart';
import '../../bible/models/reading.dart';
import '../../bible/models/report.dart';

/// One reported voice-over: how many reports and why, what listeners wrote, a play button, and
/// the moderator's decision.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.item});

  final ReportedRecording item;

  Reader get _reader => Reader.named(item.readerName, readerId: item.readerId);

  void _play() {
    services.player.play(
      PlaybackItem(
        key: 'adm-${item.id}',
        label: 'Reported: ${item.reference}',
        subtitle: 'Read by ${_reader.name}',
        text: 'This is a stand-in for the reported recording of ${item.reference}.',
        voice: _reader.voice,
        url: item.audioUrl,
        requiresAuthentication: false,
      ),
    );
  }

  Future<void> _decide(ModerationAction action) async {
    try {
      await services.bible.moderate(item.id, action);
      services.toasts.show(switch (action) {
        ModerationAction.remove => '${item.reference} removed. The verse is open again.',
        ModerationAction.approve => '${item.reference} kept',
        ModerationAction.review => '${item.reference} is under review',
      });
    } on ApiException catch (e) {
      services.toasts.show(e is NetworkError ? 'You are offline. Try again when you are connected.' : e.message);
    }
  }

  static String _statusLabel(VoiceOverStatus status) => switch (status) {
    VoiceOverStatus.active => 'Reported',
    VoiceOverStatus.flagged => 'Flagged for review',
    VoiceOverStatus.underReview => 'Under review',
    VoiceOverStatus.approved => 'Kept',
    VoiceOverStatus.removed => 'Removed · verse reopened',
  };

  @override
  Widget build(BuildContext context) {
    final n = item.reports;
    return Opacity(
      opacity: item.isOpen ? 1 : .6,
      child: Container(
        key: Key('report-${item.id}'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.line)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(minWidth: 54),
                  height: 54,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$n', style: const TextStyle(fontSize: 22, height: 1, fontWeight: FontWeight.w700, color: AppColors.warmText, fontFeatures: AppText.tabular)),
                      Text(n == 1 ? 'REPORT' : 'REPORTS', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: .5, color: AppColors.warmText)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.reference, style: AppText.h3),
                      Text('Read by ${_reader.name} · ${_reader.detail}', style: AppText.small),
                      const SizedBox(height: 4),
                      StatusTag(_statusLabel(item.status), positive: item.status == VoiceOverStatus.approved),
                    ],
                  ),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final MapEntry(key: reason, value: count) in item.reasons.entries)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(999)),
                    child: Text('${reason.label} ×$count', style: const TextStyle(fontSize: 11.5, color: AppColors.ink)),
                  ),
              ],
            ),
            for (final note in item.notes) Text('“$note”', style: AppText.small.copyWith(fontStyle: FontStyle.italic)),
            VoiceRow(
              playLabel: 'Play reported recording',
              onPlay: _play,
              wave: WaveMini(seed: n + item.reference.length, bars: 22, active: services.player.isPlaying('adm-${item.id}')),
            ),
            if (item.isOpen) ...[
              if (item.status == VoiceOverStatus.flagged)
                AppButton(label: 'Start review', small: true, expand: true, variant: AppButtonVariant.white, onPressed: () => _decide(ModerationAction.review)),
              Row(
                children: [
                  Expanded(flex: 3, child: AppButton(label: 'Remove, reopen verse', small: true, expand: true, onPressed: () => _decide(ModerationAction.remove))),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: AppButton(label: 'Keep', small: true, expand: true, variant: AppButtonVariant.white, onPressed: () => _decide(ModerationAction.approve)),
                  ),
                ],
              ),
            ],
          ], 10),
        ),
      ),
    );
  }
}
