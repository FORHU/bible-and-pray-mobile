import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/recorder_controller.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/recorder_panel.dart';
import '../../../shared/components/sheet.dart';
import '../../../shared/components/voice.dart';
import '../components/reader.dart';
import '../models/reading.dart';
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

  ChapterStore get store => widget.store;

  @override
  void dispose() {
    _recorder.dispose();
    _note.dispose();
    super.dispose();
  }

  static String _explain(ApiException e, String action) => switch (e) {
    NetworkError() => 'You are offline. Connect and try again.',
    Unauthorized() => 'Sign in with your email account to $action.',
    _ => e.message,
  };

  Future<void> _upload() async {
    setState(() {
      _uploading = true;
      _uploadProblem = null;
    });
    try {
      await store.upload(widget.verse, _recorder.clip!);
      if (mounted) setState(() => _uploaded = true);
    } on ApiException catch (e) {
      // Taken first or another book reading: the store reloaded, so the sheet now shows why.
      if (mounted) setState(() => _uploadProblem = _explain(e, 'record a verse'));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _sendReport() async {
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
        _reportProblem = _explain(e, 'report a voice-over');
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
        final verse = store.chapter.verse(widget.verse)!;
        if (_uploaded) {
          final left = 66 - services.bible.booksVoiced;
          return SheetBody(
            children: [
              SuccessView(
                title: 'Uploaded',
                body: 'You are the voice of ${verse.reference}. '
                    '${left > 0 ? 'You can voice one verse in each of the other $left books.' : 'You have voiced a verse in all 66 books.'}',
              ),
            ],
          );
        }
        if (_reportSent case final outcome?) {
          final n = outcome.reportCount;
          return SheetBody(
            children: [
              SuccessView(
                title: 'Report sent',
                body:
                    'Thank you. ${verse.reference} now has $n ${n == 1 ? 'report' : 'reports'}. '
                    '${outcome.status.awaitingReview ? 'A moderator will listen and decide; it stays up until then.' : 'When six listeners report a voice-over, a moderator listens and decides.'}',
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
              if (_reporting && !reading.reportedByMe) ..._reportForm(reading) else ..._voiced(verse, reading)
            else if (store.voicesUnavailable)
              const Panel(
                gap: 4,
                children: [
                  Text('You are offline.', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('Voices and recording come back when you are connected.', style: AppText.small),
                ],
              )
            else if (!store.canRead)
              _bookTaken()
            else
              ..._recorderFlow(verse),
          ],
        );
      },
    );
  }

  Widget _bookTaken() {
    final bible = services.bible;
    final next = bible.nextBookToRead;
    final mine = bible.myVerseIn(store.bookId);
    return Panel(
      gap: 4,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Text('You have already contributed a voice-over for this book.', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700)),
        Text(
          '${mine == null ? '' : 'You voiced $mine. '}One verse per book, so this one is for someone else.'
          '${next == null ? '' : ' ${next.name} is your next book.'}',
          textAlign: TextAlign.center,
          style: AppText.muted,
        ),
        if (_uploadProblem != null) Text(_uploadProblem!, textAlign: TextAlign.center, style: AppText.small),
      ],
    );
  }

  List<Widget> _recorderFlow(Verse verse) {
    final clip = _recorder.clip;
    return [
      const Panel(
        gap: 4,
        children: [
          Text('This verse is yours to voice.', style: TextStyle(fontWeight: FontWeight.w700)),
          Text('Record it, listen back, then upload. You can voice one verse in each book, and nobody can replace it.', style: AppText.small),
        ],
      ),
      RecorderPanel(controller: _recorder, label: 'Read the verse aloud', playbackText: verse.text),
      if (_uploadProblem != null) _Notice(_uploadProblem!),
      AppButton(
        key: const Key('upload-verse'),
        label: _uploading ? 'Uploading…' : 'Upload my verse',
        expand: true,
        onPressed: !_uploading && _recorder.phase == RecorderPhase.done && clip != null ? _upload : null,
      ),
    ];
  }

  List<Widget> _voiced(Verse verse, Reading reading) {
    final reader = Reader.of(reading);
    final key = verseKey(verse);
    final status = reading.status;
    final player = services.player;
    final playing = player.isPlaying(key);
    final loading = player.isLoading(key);
    final failed = player.hasError(key);
    final duration = formatClock(reading.seconds);
    final subtitle = [
      if (failed) 'Could not play. Tap to retry.'
      else if (loading) 'Loading recording…'
      else if (playing) 'Playing'
      else if (reader.detail.isNotEmpty) reader.detail,
      duration,
    ].join(' · ');
    return [
      // "Someone took this verse first": the upload was refused and their voice is now shown.
      if (_uploadProblem != null) _Notice(_uploadProblem!),
      VoiceRow(
        title: reader.name,
        subtitle: subtitle,
        titleBadge: status.awaitingReview ? const StatusTag('Under review') : null,
        showStop: playing || loading,
        playLabel: '${playing || loading ? 'Stop' : failed ? 'Retry' : 'Play'} ${verse.reference} read by ${reader.name}',
        onPlay: playing || loading ? player.stop : () => player.play(verseItem(verse, reading)),
        wave: WaveMini(seed: verse.number + 4, bars: 14, active: playing),
      ),
      Text(
        status.awaitingReview
            ? 'Listeners reported this voice-over and a moderator is reviewing it. It stays up until a decision.'
            : 'One voice per verse, first come, first served. Every accent and every age is welcome, so there is no voting on voices.',
        style: AppText.small,
      ),
      if (_reportProblem != null) _Notice(_reportProblem!),
      if (reading.isMine)
        const Align(alignment: Alignment.centerLeft, child: StatusTag('This is your verse', positive: true))
      else if (reading.reportedByMe)
        const Text('You have already reported this voice-over. A moderator will review it.', style: AppText.small)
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
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.flag, size: 15, color: AppColors.flag),
                    SizedBox(width: 6),
                    Text('Report Voice-Over', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.flag)),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
  }

  List<Widget> _reportForm(Reading reading) {
    return [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped([
          const Text('What is wrong with this voice-over?', style: AppText.h2),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              for (final reason in ReportReason.values)
                _ReasonButton(label: reason.label, selected: reason == _reason, onTap: () => setState(() => _reason = reason)),
            ], 8),
          ),
          if (_reason == ReportReason.other)
            TextField(
              key: const Key('report-note'),
              controller: _note,
              maxLength: 500,
              maxLines: 3,
              minLines: 2,
              decoration: const InputDecoration(hintText: 'Tell the moderators what is wrong (optional)', border: OutlineInputBorder()),
            ),
          const Text('Accents, age and pronunciation are never a reason to report. A moderator listens and decides.', style: AppText.small),
          if (_reportProblem != null) _Notice(_reportProblem!),
          AppButton(
            key: const Key('send-report'),
            label: _sendingReport ? 'Sending…' : 'Send report',
            expand: true,
            onPressed: _reason == null || _sendingReport ? null : _sendReport,
          ),
          AppButton(label: 'Back', variant: AppButtonVariant.plain, expand: true, onPressed: () => setState(() => _reporting = false)),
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
