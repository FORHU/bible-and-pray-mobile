import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/audio/recorder_controller.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/recorder_panel.dart';
import '../../../shared/components/sheet.dart';
import '../models/prayer_request.dart';

Future<void> showPrayAgainSheet(BuildContext context, String historyId) =>
    showAppSheet<void>(context, (_) => PrayAgainSheet(historyId: historyId));

/// Repost a past request for another 24 hours (once a day), edited if things changed, with an
/// optional voice update.
class PrayAgainSheet extends StatefulWidget {
  const PrayAgainSheet({super.key, required this.historyId});

  static const maxSeconds = 60;

  final String historyId;

  @override
  State<PrayAgainSheet> createState() => _PrayAgainSheetState();
}

class _PrayAgainSheetState extends State<PrayAgainSheet> {
  late final _recorder = RecorderController(maxSeconds: PrayAgainSheet.maxSeconds, recorder: services.newRecorder());
  late final _title = TextEditingController(text: services.prayers.historyById(widget.historyId).title);
  bool _posted = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _recorder.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final user = services.session.user;
    await services.prayers.prayAgain(
      widget.historyId,
      title: _title.text.trim(),
      authorName: 'You',
      place: user.place,
      update: _recorder.phase == RecorderPhase.done ? _recorder.clip?.length : null,
    );
    if (mounted) setState(() => _posted = true);
  }

  @override
  Widget build(BuildContext context) {
    final entry = services.prayers.historyById(widget.historyId);
    if (_posted) {
      return SheetBody(
        children: [
          SuccessView(
            title: 'Round ${entry.round} is on the wall',
            body:
                '“${entry.title}” is open for another 24 hours. The ${formatCount(entry.people)} people who '
                'prayed before stay on your list.',
          ),
        ],
      );
    }
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.line),
    );
    return SheetBody(
      children: [
        SheetHeader(kicker: 'Pray again · round ${entry.round + 1}', title: 'Post it for another 24 hours'),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _title,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 15, color: AppColors.ink),
              decoration: const InputDecoration(
                counterText: '',
                filled: true,
                fillColor: AppColors.card,
                contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                border: border,
                enabledBorder: border,
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: AppColors.espresso),
                ),
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Edit the text if anything has changed, for example “Surgery is tomorrow”.',
              style: AppText.small,
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            const Text('Add a voice update (optional)', style: TextStyle(fontWeight: FontWeight.w700)),
            RecorderPanel(
              controller: _recorder,
              label: 'Say what has changed',
              playbackText: 'It is still on my heart. Thank you for praying again.',
            ),
          ], 8),
        ),
        Panel(
          gap: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          children: [
            SummaryRow(label: 'Prayed so far', value: '${formatCount(entry.people)} people'),
            const SummaryRow(label: 'This round', value: '24 hours · up to ${PrayerRequest.maxPrayers} prayers'),
            const SummaryRow(label: 'Limit', value: 'Once a day', last: true),
          ],
        ),
        AppButton(
          label: 'Post again',
          icon: LucideIcons.refreshCw,
          expand: true,
          onPressed: _title.text.trim().isEmpty ? null : _post,
        ),
      ],
    );
  }
}
