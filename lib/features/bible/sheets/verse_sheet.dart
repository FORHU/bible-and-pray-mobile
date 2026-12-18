import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/audio/recorder_controller.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/recorder_panel.dart';
import '../../../shared/components/sheet.dart';
import '../../../shared/components/voice.dart';
import '../components/reader.dart';
import '../models/reading.dart';
import '../models/recording_agreement.dart';
import '../models/report.dart';
import '../models/verse.dart';
import '../stores/chapter_store.dart';
import '../views/chapter_view.dart';

/// Opens [verse] of the chapter in [store]: its voice-over (listen, report) or, while it is open,
/// a recorder to voice it yourself.
Future<void> showVerseSheet(BuildContext context, ChapterStore store, int verse) =>
    showAppSheet<void>(context, (_) => VerseSheet(store: store, verse: verse));

/// One verse: its one voice-over, or a recorder to contribute it. First come, first served, one
/// verse per book; every rule is checked again by the server, and its answer is shown as is.
class VerseSheet extends StatefulWidget {
  const VerseSheet({super.key, required this.store, required this.verse});

  static const maxSeconds = 30;

  final ChapterStore store;
  final int verse;

  @override
  State<VerseSheet> createState() => _VerseSheetState();
}

class _VerseSheetState extends State<VerseSheet> {
  late final _recorder = RecorderController(maxSeconds: VerseSheet.maxSeconds, recorder: services.newRecorder());

  bool _uploaded = false;
  bool _uploading = false;
  String? _uploadProblem;

  bool _reporting = false;
  bool _sendingReport = false;
  ReportReason? _reason;
  final _note = TextEditingController();
  ReportOutcome? _reportSent;
  String? _reportProblem;

  // The agreement a signed-in reader accepts before the recorder is shown. Only recordings by
  // readers who accepted it go into offline voice downloads.
  RecordingAgreement? _agreement;
  bool _agreementLoading = false;
  bool _accepting = false;
  String? _agreementProblem;

  ChapterStore get store => widget.store;

  Future<void> _loadAgreement({String? problem}) {
    setState(() {
      _agreementLoading = true;
      _agreementProblem = problem;
    });
    return _fetchAgreement();
  }

  Future<void> _fetchAgreement() async {
    try {
      final agreement = await store.recordingAgreement();
      if (mounted) setState(() => _agreement = agreement);
    } on ApiException catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      setState(() => _agreementProblem = e is NetworkError ? l10n.offlineConnectRetry : l10n.recordingAgreementLoadFailed);
    } finally {
      if (mounted) setState(() => _agreementLoading = false);
    }
  }

  Future<void> _acceptAgreement(RecordingAgreement agreement) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _accepting = true;
      _agreementProblem = null;
    });
    try {
      final accepted = await store.acceptRecordingAgreement(agreement.version);
      if (mounted) setState(() => _agreement = accepted);
    } on Conflict catch (e) {
      // The wording changed while it was open: show the new wording, to be read and agreed again.
      if (mounted) await _loadAgreement(problem: e.message);
    } on ApiException catch (e) {
      if (mounted) setState(() => _agreementProblem = _explain(l10n, e, l10n.bibleSignInToRecord));
    } finally {
      if (mounted) setState(() => _accepting = false);
    }
  }

  @override
  void dispose() {
    _recorder.dispose();
    _note.dispose();
    super.dispose();
  }

  static String _explain(AppLocalizations l10n, ApiException e, String signInSentence) => switch (e) {
    NetworkError() => l10n.offlineConnectRetry,
    Unauthorized() => signInSentence,
    _ => e.message,
  };

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _uploading = true;
      _uploadProblem = null;
    });
    try {
      await store.upload(widget.verse, _recorder.clip!);
      if (mounted) setState(() => _uploaded = true);
    } on ApiException catch (e) {
      // Taken first or another book reading: the store reloaded, so the sheet now shows why.
      if (mounted) setState(() => _uploadProblem = _explain(l10n, e, l10n.bibleSignInToRecord));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _sendReport() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _sendingReport = true;
      _reportProblem = null;
    });
    try {
      final outcome = await store.report(widget.verse, _reason!, description: _reason == ReportReason.other ? _note.text : null);
      if (mounted) setState(() => _reportSent = outcome);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _reportProblem = _explain(l10n, e, l10n.bibleSignInToReport);
        if (e is Conflict) _reporting = false;
      });
    } finally {
      if (mounted) setState(() => _sendingReport = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([store, services.bible, services.player, _recorder]),
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final verse = store.chapter.verse(widget.verse)!;
        if (_uploaded) {
          final left = 66 - services.bible.booksVoiced;
          return SheetBody(
            children: [
              SuccessView(
                title: l10n.bibleUploadedTitle,
                body: '${l10n.bibleVoiceOfVerse(verse.reference)} '
                    '${left > 0 ? l10n.bibleOtherBooksLeft(left) : l10n.journeyVoiceAllDone}',
              ),
            ],
          );
        }
        if (_reportSent case final outcome?) {
          final n = outcome.reportCount;
          return SheetBody(
            children: [
              SuccessView(
                title: l10n.bibleReportSentTitle,
                body:
                    '${l10n.bibleReportThankYou(verse.reference, n)} '
                    '${outcome.status.awaitingReview ? l10n.bibleReportAwaitingReview : l10n.bibleReportThreshold}',
              ),
            ],
          );
        }
        final reading = store.readingOf(verse.number);
        final edition = services.bible.isLoaded ? services.bible.editions.where((e) => e.id == store.version).firstOrNull : null;
        return SheetBody(
          children: [
            SheetHeader(kicker: [verse.reference, if (edition != null) edition.language, if (edition != null) edition.translation].join(' · ')),
            SizedBox(
              width: double.infinity,
              child: Text(verse.text, textDirection: store.textDirection, style: AppText.scripture.copyWith(fontSize: 26, height: 1.3)),
            ),
            if (reading != null)
              if (_reporting && !reading.reportedByMe) ..._reportForm(context, reading) else ..._voiced(context, verse, reading)
            else if (store.voiceUnavailable)
              Panel(
                gap: 4,
                children: [
                  if (store.voicesUnavailable)
                    Text(l10n.bibleOfflineNoticeTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    store.voicesUnavailable ? l10n.bibleOfflineVoicesNote : l10n.bibleVoiceServiceUnavailable,
                    style: AppText.small,
                  ),
                ],
              )
            else if (!store.canRead)
              _bookTaken(l10n)
            else
              ..._recorderFlow(l10n, verse),
          ],
        );
      },
    );
  }

  Widget _bookTaken(AppLocalizations l10n) {
    final bible = services.bible;
    final next = bible.nextBookToRead;
    final mine = bible.myVerseIn(store.bookId);
    return Panel(
      gap: 4,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(l10n.bibleBookTakenTitle, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
        Text(
          '${mine == null ? '' : '${l10n.bibleYouVoiced(mine)}. '}${l10n.bibleForSomeoneElse}'
          '${next == null ? '' : ' ${l10n.bibleNextBookIs(next.name)}'}',
          textAlign: TextAlign.center,
          style: AppText.muted,
        ),
        if (_uploadProblem != null) Text(_uploadProblem!, textAlign: TextAlign.center, style: AppText.small),
      ],
    );
  }

  /// Shown in place of the recorder until a signed-in reader has accepted the agreement. Signed
  /// out, the recorder shows as before and the upload asks them to sign in.
  List<Widget>? _agreementStep(AppLocalizations l10n) {
    if (!services.session.signedIn) return null;
    final agreement = _agreement;
    if (agreement != null && agreement.accepted) return null;
    if (agreement == null) {
      if (!_agreementLoading && _agreementProblem == null) {
        // First time the recorder would show: fetch the agreement, showing that it is loading.
        _agreementLoading = true;
        Future.microtask(_fetchAgreement);
      }
      return [
        if (_agreementLoading)
          Panel(children: [Text(l10n.recordingAgreementLoading, style: AppText.small)])
        else ...[
          _Notice(_agreementProblem ?? l10n.recordingAgreementLoadFailed),
          AppButton(
            key: const Key('retry-recording-agreement'),
            label: l10n.loadFailedRetry,
            variant: AppButtonVariant.plain,
            expand: true,
            onPressed: () => _loadAgreement(),
          ),
        ],
      ];
    }
    return [
      Panel(
        key: const Key('recording-agreement'),
        gap: 6,
        children: [
          Text(agreement.title, style: const TextStyle(fontWeight: FontWeight.w700)),
          for (final line in agreement.body) Text(line, style: AppText.small),
        ],
      ),
      if (_agreementProblem != null) _Notice(_agreementProblem!),
      AppButton(
        key: const Key('accept-recording-agreement'),
        label: _accepting ? l10n.recordingAgreementAccepting : l10n.recordingAgreementAccept,
        expand: true,
        onPressed: _accepting || _agreementLoading ? null : () => _acceptAgreement(agreement),
      ),
    ];
  }

  List<Widget> _recorderFlow(AppLocalizations l10n, Verse verse) {
    if (_agreementStep(l10n) case final step?) return step;
    final clip = _recorder.clip;
    return [
      Panel(
        gap: 4,
        children: [
          Text(l10n.bibleThisVerseYoursToVoice, style: const TextStyle(fontWeight: FontWeight.w700)),
          Text(l10n.bibleRecordListenUpload, style: AppText.small),
        ],
      ),
      RecorderPanel(controller: _recorder, label: l10n.bibleReadVerseAloud, playbackText: verse.text),
      if (_uploadProblem != null) _Notice(_uploadProblem!),
      AppButton(
        key: const Key('upload-verse'),
        label: _uploading ? l10n.bibleUploading : l10n.bibleUploadMyVerse,
        expand: true,
        onPressed: !_uploading && _recorder.phase == RecorderPhase.done && clip != null ? _upload : null,
      ),
    ];
  }

  static String _reasonLabel(AppLocalizations l10n, ReportReason reason) => switch (reason) {
    ReportReason.profanity => l10n.reportReasonProfanity,
    ReportReason.unclear => l10n.reportReasonUnclear,
    ReportReason.wrongVerse => l10n.reportReasonWrongVerse,
    ReportReason.inappropriate => l10n.reportReasonInappropriate,
    ReportReason.other => l10n.reportReasonOther,
  };

  List<Widget> _voiced(BuildContext context, Verse verse, Reading reading) {
    final l10n = AppLocalizations.of(context);
    final reader = Reader.of(reading);
    final key = verseKey(verse);
    final status = reading.status;
    final player = services.player;
    final playing = player.isPlaying(key);
    final loading = player.isLoading(key);
    final failed = player.hasError(key);
    final duration = formatClock(reading.seconds);
    final subtitle = [
      if (failed) l10n.bibleCouldNotPlayRetry
      else if (loading) l10n.bibleLoadingRecording
      else if (playing) l10n.biblePlayingNow
      else if (reader.detail.isNotEmpty) reader.detail,
      duration,
    ].join(' · ');
    final action = playing || loading ? l10n.bibleActionStop : failed ? l10n.bibleActionRetry : l10n.bibleActionPlay;
    return [
      // "Someone took this verse first": the upload was refused and their voice is now shown.
      if (_uploadProblem != null) _Notice(_uploadProblem!),
      VoiceRow(
        title: reader.name,
        subtitle: subtitle,
        titleBadge: status.awaitingReview ? StatusTag(l10n.bibleUnderReviewTag) : null,
        showStop: playing || loading,
        playLabel: l10n.biblePlayVerseLabel(action, verse.reference, reader.name),
        onPlay: playing || loading ? player.stop : () => player.play(verseItem(verse, reading)),
        wave: WaveMini(seed: verse.number + 4, bars: 14, active: playing),
      ),
      Text(
        status.awaitingReview ? l10n.bibleAwaitingReviewNote : l10n.bibleOneVoicePerVerseNote,
        style: AppText.small,
      ),
      if (_reportProblem != null) _Notice(_reportProblem!),
      if (reading.isMine)
        Align(alignment: Alignment.centerLeft, child: StatusTag(l10n.bibleThisIsYourVerse, positive: true))
      else if (reading.reportedByMe)
        Text(l10n.bibleAlreadyReportedNote, style: AppText.small)
      else
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            button: true,
            child: InkWell(
              key: const Key('report-voice-over'),
              onTap: () => setState(() {
                _reporting = true;
                _reportProblem = null;
              }),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.flag, size: 15, color: AppColors.flag),
                    const SizedBox(width: 6),
                    Text(
                      l10n.bibleReportVoiceOver,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.flag),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
  }

  List<Widget> _reportForm(BuildContext context, Reading reading) {
    final l10n = AppLocalizations.of(context);
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          Text(l10n.bibleWhatIsWrong, style: AppText.h2),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              for (final reason in ReportReason.values)
                _ReasonButton(label: _reasonLabel(l10n, reason), selected: reason == _reason, onTap: () => setState(() => _reason = reason)),
            ], 8),
          ),
          if (_reason == ReportReason.other)
            TextField(
              key: const Key('report-note'),
              controller: _note,
              maxLength: 500,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(hintText: l10n.bibleReportNoteHint, border: const OutlineInputBorder()),
            ),
          Text(l10n.bibleReportReasonNote, style: AppText.small),
          if (_reportProblem != null) _Notice(_reportProblem!),
          AppButton(
            key: const Key('send-report'),
            label: _sendingReport ? l10n.bibleSendingReport : l10n.bibleSendReport,
            expand: true,
            onPressed: _reason == null || _sendingReport ? null : _sendReport,
          ),
          AppButton(label: l10n.genericBack, variant: AppButtonVariant.plain, expand: true, onPressed: () => setState(() => _reporting = false)),
        ], 10),
      ),
    ];
  }
}

/// Why something did not work, in the sheet.
class _Notice extends StatelessWidget {
  const _Notice(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('sheet-notice'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: AppColors.warmSoft, borderRadius: BorderRadius.circular(14)),
      child: Text(text, style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.warmText)),
    );
  }
}

class _ReasonButton extends StatelessWidget {
  const _ReasonButton({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? AppColors.espresso : AppColors.line, width: selected ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
                if (selected) const Icon(LucideIcons.check, size: 18, color: AppColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
