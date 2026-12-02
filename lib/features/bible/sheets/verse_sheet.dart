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
import '../../../shared/people.dart';
import '../models/take.dart';
import '../models/verse.dart';

Future<void> showVerseSheet(BuildContext context, int verse) =>
    showAppSheet<void>(context, (_) => VerseSheet(verse: verse));

/// One verse: every take (like the best one; the most-liked plays in the Bible) and a recorder
/// for your own.
class VerseSheet extends StatefulWidget {
  const VerseSheet({super.key, required this.verse});

  final int verse;

  @override
  State<VerseSheet> createState() => _VerseSheetState();
}

class _VerseSheetState extends State<VerseSheet> {
  late final _recorder = RecorderController(maxSeconds: 30, recorder: services.newRecorder());

  /// Null until sent; then whether yours was the verse's first take.
  bool? _sentFirst;

  @override
  void dispose() {
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final first = await services.bible.submitTake(widget.verse, _recorder.clip!.length);
    if (mounted) setState(() => _sentFirst = first);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([services.bible, services.player, _recorder]),
      builder: (context, _) {
        final bible = services.bible;
        final verse = bible.chapter.verse(widget.verse);
        if (_sentFirst case final first?) {
          return SheetBody(
            children: [
              SuccessView(
                title: 'Your take is in',
                body: first
                    ? 'You are the voice of ${verse.reference}. Your church just moved up the race.'
                    : 'Listeners can now like your take. The most-liked take plays in the Bible.',
              ),
            ],
          );
        }
        final takes = bible.takesFor(verse.number);
        return SheetBody(
          children: [
            SheetHeader(kicker: '${verse.reference} · ${bible.language}'),
            Text(verse.text, style: AppText.scripture.copyWith(fontSize: 26, height: 1.3)),
            if (takes.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped([
                  SectionHeader(
                    '${takes.length} ${takes.length == 1 ? 'take' : 'takes'}',
                    trailing: const Text(
                      'Most-liked plays in the Bible',
                      textAlign: TextAlign.end,
                      style: AppText.small,
                    ),
                  ),
                  for (var i = 0; i < takes.length; i++) _takeRow(verse, takes[i], inTheBible: i == 0),
                ], 8),
              )
            else
              const Panel(
                gap: 4,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('No one has read this verse yet.', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('Your voice can be the one in the Bible.', textAlign: TextAlign.center, style: AppText.muted),
                ],
              ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                const Text('Record your take', style: AppText.h2),
                RecorderPanel(controller: _recorder, label: 'Read the verse aloud'),
                AppButton(
                  label: 'Send my take',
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

  Widget _takeRow(Verse verse, Take take, {required bool inTheBible}) {
    final bible = services.bible;
    final user = services.session.user;
    final person = take.isMine ? null : personById(take.readerId!);
    final name = person?.name ?? 'You';
    final liked = bible.isLiked(take.id);
    return VoiceRow(
      title: name,
      subtitle: '${person?.church ?? user.church} · ${formatClock(take.seconds)}',
      titleBadge: inTheBible ? const StatusTag('In the Bible') : null,
      playLabel: 'Play take by $name',
      onPlay: () => services.player.play(
        PlaybackItem(
          key: 'take-${take.id}',
          label: verse.reference,
          subtitle: 'Take by ${person?.name ?? 'you'}',
          text: verse.text,
          voice: person == null ? 0 : mockPeople.indexOf(person),
        ),
      ),
      trailing: [
        Semantics(
          button: true,
          toggled: liked,
          label: 'Like',
          child: InkWell(
            key: Key('like-${take.id}'),
            borderRadius: BorderRadius.circular(999),
            onTap: () => bible.toggleLike(verse.number, take.id),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_rounded, size: 15, color: liked ? const Color(0xFFC4553F) : AppColors.muted),
                  const SizedBox(width: 4),
                  Text(
                    '${take.likes}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: liked ? const Color(0xFFC4553F) : AppColors.muted,
                      fontFeatures: AppText.tabular,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
