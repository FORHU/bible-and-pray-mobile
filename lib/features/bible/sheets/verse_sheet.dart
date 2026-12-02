import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/audio/playback.dart';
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

/// Opens a verse. An open verse hands you the first open verse in line (first come, first served).
Future<void> showVerseSheet(BuildContext context, int verse) {
  final target = services.bible.verseToRead(verse);
  return showAppSheet<void>(context, (_) => VerseSheet(verse: target));
}

/// One verse: its one voice (play it, or report it), or a recorder to read it yourself.
class VerseSheet extends StatefulWidget {
  const VerseSheet({super.key, required this.verse});

  static const maxSeconds = 30;

  final int verse;

  @override
  State<VerseSheet> createState() => _VerseSheetState();
}

class _VerseSheetState extends State<VerseSheet> {
  late final _recorder = RecorderController(maxSeconds: VerseSheet.maxSeconds, recorder: services.newRecorder());

  bool _uploaded = false;
  bool _reporting = false;
  String? _reason;
  ReportedRecording? _reportSent;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    await services.bible.upload(widget.verse, _recorder.clip!.length);
    if (mounted) setState(() => _uploaded = true);
  }

  Future<void> _sendReport() async {
    final item = await services.bible.report(widget.verse, _reason!);
    if (mounted) setState(() => _reportSent = item);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([services.bible, services.player, _recorder]),
      builder: (context, _) {
        final bible = services.bible;
        final verse = bible.chapter.verse(widget.verse);
        if (_uploaded) {
          return SheetBody(
            children: [
              SuccessView(
                title: 'Uploaded',
                body: 'You are the voice of ${verse.reference}. You can read one verse in each of the other 65 books.',
              ),
            ],
          );
        }
        if (_reportSent case final item?) {
          final n = item.reports;
          return SheetBody(
            children: [
              SuccessView(
                title: 'Report sent',
                body:
                    'Thank you. ${verse.reference} now has $n ${n == 1 ? 'report' : 'reports'}. '
                    'An admin will listen and decide.',
              ),
            ],
          );
        }
        final reading = bible.readingOf(verse.number);
        return SheetBody(
          children: [
            SheetHeader(kicker: '${verse.reference} · ${bible.language} · ${bible.edition.translation}'),
            Text(verse.text, style: AppText.scripture.copyWith(fontSize: 26, height: 1.3)),
            if (reading != null)
              if (_reporting && !bible.hasReported(verse.number)) _reportForm() else ..._voiced(verse, reading)
            else if (!bible.canRead)
              Panel(
                gap: 4,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'You already read Genesis 1:${bible.myVerse}.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const Text(
                    'One verse per book, so this one is for someone else. Exodus is your next book.',
                    textAlign: TextAlign.center,
                    style: AppText.muted,
                  ),
                ],
              )
            else ...[
              const Panel(
                gap: 4,
                children: [
                  Text('This verse is yours to read.', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(
                    'Record it, listen back, then upload. You can read one verse in each book.',
                    style: AppText.small,
                  ),
                ],
              ),
              RecorderPanel(controller: _recorder, label: 'Read the verse aloud', playbackText: verse.text),
              AppButton(
                label: 'Upload my verse',
                expand: true,
                onPressed: _recorder.phase == RecorderPhase.done && _recorder.clip != null ? _upload : null,
              ),
            ],
          ],
        );
      },
    );
  }

  List<Widget> _voiced(Verse verse, Reading reading) {
    final bible = services.bible;
    final reader = Reader.of(reading.readerId);
    final key = 'take-${verse.number}';
    return [
      VoiceRow(
        title: reader.name,
        subtitle: '${reader.church} · ${formatClock(reading.seconds)}',
        playLabel: 'Play ${verse.reference} read by ${reader.name}',
        onPlay: () => services.player.play(
          PlaybackItem(
            key: key,
            label: verse.reference,
            subtitle: 'Read by ${reader.name}',
            text: verse.text,
            voice: reader.voice,
          ),
        ),
        wave: WaveMini(seed: verse.number + 4, bars: 14, active: services.player.isPlaying(key)),
      ),
      const Text(
        'One voice per verse, first come, first served. Every accent and every age is welcome, so there '
        'is no voting on voices.',
        style: AppText.small,
      ),
      if (reading.isMine)
        const Align(alignment: Alignment.centerLeft, child: StatusTag('This is your verse', positive: true))
      else if (bible.hasReported(verse.number))
        const Text('You reported this recording. An admin will review it.', style: AppText.small)
      else
        Align(
          alignment: Alignment.centerLeft,
          child: Semantics(
            button: true,
            child: InkWell(
              onTap: () => setState(() => _reporting = true),
              borderRadius: BorderRadius.circular(8),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 2, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(LucideIcons.flag, size: 15, color: AppColors.flag),
                    SizedBox(width: 6),
                    Text(
                      'Report this recording',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.flag),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ];
  }

  Widget _reportForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        const Text('What is wrong with this recording?', style: AppText.h2),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            for (final reason in ReportReasons.all)
              _ReasonButton(label: reason, selected: reason == _reason, onTap: () => setState(() => _reason = reason)),
          ], 8),
        ),
        const Text(
          'Accents, age and pronunciation are never a reason to report. An admin listens and decides.',
          style: AppText.small,
        ),
        AppButton(label: 'Send report', expand: true, onPressed: _reason == null ? null : _sendReport),
      ], 10),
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
                Expanded(
                  child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
                ),
                if (selected) const Icon(LucideIcons.check, size: 18, color: AppColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
