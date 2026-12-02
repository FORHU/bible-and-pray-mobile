import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../../bible/components/reader.dart';
import '../../bible/models/report.dart';

/// One reported recording: how many reports and why, a play button, and Remove or Keep.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.item});

  final ReportedRecording item;

  void _play() {
    final reader = Reader.of(item.readerId);
    final verse = item.verse;
    services.player.play(
      PlaybackItem(
        key: 'adm-${item.id}',
        label: 'Reported: ${item.reference}',
        subtitle: 'Read by ${reader.name}',
        text: verse != null
            ? services.bible.chapter.verse(verse).text
            : 'This is a stand-in for the reported recording.',
        voice: reader.voice,
      ),
    );
  }

  Future<void> _remove() async {
    await services.bible.removeRecording(item.id);
    services.toasts.show('${item.reference} removed. The verse is open again.');
  }

  Future<void> _keep() async {
    await services.bible.keepRecording(item.id);
    services.toasts.show('${item.reference} kept');
  }

  @override
  Widget build(BuildContext context) {
    final reader = Reader.of(item.readerId);
    final n = item.reports;
    return Opacity(
      opacity: item.isOpen ? 1 : .6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
        ),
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
                      Text(
                        '$n',
                        style: const TextStyle(
                          fontSize: 22,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          color: AppColors.warmText,
                          fontFeatures: AppText.tabular,
                        ),
                      ),
                      Text(
                        n == 1 ? 'REPORT' : 'REPORTS',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .5,
                          color: AppColors.warmText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.reference, style: AppText.h3),
                      Text('Read by ${reader.name} · ${reader.church}', style: AppText.small),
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
                    child: Text('$reason ×$count', style: const TextStyle(fontSize: 11.5, color: AppColors.ink)),
                  ),
              ],
            ),
            VoiceRow(
              playLabel: 'Play reported recording',
              onPlay: _play,
              wave: WaveMini(
                seed: n + item.reference.length,
                bars: 22,
                active: services.player.isPlaying('adm-${item.id}'),
              ),
            ),
            if (item.isOpen)
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: AppButton(label: 'Remove, reopen verse', small: true, expand: true, onPressed: _remove),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: AppButton(
                      label: 'Keep',
                      small: true,
                      expand: true,
                      variant: AppButtonVariant.white,
                      onPressed: _keep,
                    ),
                  ),
                ],
              )
            else
              Align(
                alignment: Alignment.centerLeft,
                child: StatusTag(
                  item.status == ReportStatus.kept ? 'Kept' : 'Removed · verse reopened',
                  positive: item.status == ReportStatus.kept,
                ),
              ),
          ], 10),
        ),
      ),
    );
  }
}
