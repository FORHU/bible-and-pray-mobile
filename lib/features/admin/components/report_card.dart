import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/audio/playback.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/voice.dart';
import '../../bible/components/reader.dart';
import '../../bible/models/reading.dart';
import '../../bible/models/report.dart';

/// "Reported: {reference}", a [PlaybackItem] label built with no [BuildContext] (set up before any
/// widget needing one), kept in step with the ARB catalogs by hand instead, for the same reason as
/// [Reader._you].
String _reportedRecordingLabel(String localeCode, String reference) => switch (localeCode) {
  'ko' => '신고됨: $reference',
  'es' => 'Reportado: $reference',
  'tl' => 'Isinumbong: $reference',
  'ja' => '報告済み: $reference',
  _ => 'Reported: $reference',
};

/// "This is a stand-in for the reported recording of {reference}.", for the same reason as
/// [_reportedRecordingLabel].
String _reportedRecordingStandInText(String localeCode, String reference) => switch (localeCode) {
  'ko' => '이것은 신고된 $reference 녹음의 대체 텍스트입니다.',
  'es' => 'Este es un texto de relleno para la grabación reportada de $reference.',
  'tl' => 'Ito ay panghalili para sa isinumbong na rekording ng $reference.',
  'ja' => 'これは報告された$referenceの録音の仮テキストです。',
  _ => 'This is a stand-in for the reported recording of $reference.',
};

/// [ReportReason.label] itself stays English (a stable value other code may rely on), so the
/// display form is built here instead of touching the model.
String reportReasonLabel(AppLocalizations l10n, ReportReason reason) => switch (reason) {
  ReportReason.profanity => l10n.reportReasonProfanity,
  ReportReason.unclear => l10n.reportReasonUnclear,
  ReportReason.wrongVerse => l10n.reportReasonWrongVerse,
  ReportReason.inappropriate => l10n.reportReasonInappropriate,
  ReportReason.other => l10n.reportReasonOther,
};

/// One reported voice-over: how many reports and why, what listeners wrote, a play button, and
/// the moderator's decision.
class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.item});

  final ReportedRecording item;

  Reader get _reader => Reader.named(item.readerName, readerId: item.readerId);

  void _play() {
    final localeCode = services.locale.language.code;
    services.player.play(
      PlaybackItem(
        key: 'adm-${item.id}',
        label: _reportedRecordingLabel(localeCode, item.reference),
        subtitle: readByName(_reader.name),
        text: _reportedRecordingStandInText(localeCode, item.reference),
        voice: _reader.voice,
        url: item.audioUrl,
        requiresAuthentication: false,
      ),
    );
  }

  Future<void> _decide(BuildContext context, ModerationAction action) async {
    final l10n = AppLocalizations.of(context);
    try {
      await services.bible.moderate(item.id, action);
      services.toasts.show(switch (action) {
        ModerationAction.remove => l10n.adminRemovedToast(item.reference),
        ModerationAction.approve => l10n.adminKeptToast(item.reference),
        ModerationAction.review => l10n.adminUnderReviewToast(item.reference),
      });
    } on ApiException catch (e) {
      services.toasts.show(e is NetworkError ? l10n.adminOfflineRetryError : e.message);
    }
  }

  static String _statusLabel(AppLocalizations l10n, VoiceOverStatus status) => switch (status) {
    VoiceOverStatus.active => l10n.reportStatusReported,
    VoiceOverStatus.flagged => l10n.reportStatusFlagged,
    VoiceOverStatus.underReview => l10n.bibleUnderReviewTag,
    VoiceOverStatus.approved => l10n.reportStatusKept,
    VoiceOverStatus.removed => l10n.reportStatusRemoved,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
                      Text(l10n.adminReportCountLabel(n), style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: .5, color: AppColors.warmText)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.reference, style: AppText.h3),
                      Text(l10n.adminReadByDetailLabel(_reader.name, _reader.detail), style: AppText.small),
                      const SizedBox(height: 4),
                      StatusTag(_statusLabel(l10n, item.status), positive: item.status == VoiceOverStatus.approved),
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
                    child: Text(l10n.adminReasonCountLabel(reportReasonLabel(l10n, reason), count), style: const TextStyle(fontSize: 11.5, color: AppColors.ink)),
                  ),
              ],
            ),
            for (final note in item.notes) Text('“$note”', style: AppText.small.copyWith(fontStyle: FontStyle.italic)),
            VoiceRow(
              playLabel: l10n.adminPlayReportedRecordingSemantics,
              onPlay: _play,
              wave: WaveMini(seed: n + item.reference.length, bars: 22, active: services.player.isPlaying('adm-${item.id}')),
            ),
            if (item.isOpen) ...[
              if (item.status == VoiceOverStatus.flagged)
                AppButton(label: l10n.adminStartReviewButton, small: true, expand: true, variant: AppButtonVariant.white, onPressed: () => _decide(context, ModerationAction.review)),
              Row(
                children: [
                  Expanded(flex: 3, child: AppButton(label: l10n.adminRemoveReopenButton, small: true, expand: true, onPressed: () => _decide(context, ModerationAction.remove))),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: AppButton(label: l10n.adminKeepButton, small: true, expand: true, variant: AppButtonVariant.white, onPressed: () => _decide(context, ModerationAction.approve)),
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
