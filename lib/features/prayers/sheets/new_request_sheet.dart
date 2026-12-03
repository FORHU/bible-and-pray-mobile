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
import '../../../shared/components/segmented.dart';
import '../../../shared/components/sheet.dart';
import '../models/prayer_request.dart';
import '../stores/prayer_store.dart';

/// Ask for prayer. With three requests already open, explains the limit instead.
Future<void> showNewRequestSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => services.prayers.canPost ? const NewRequestSheet() : const RequestLimitSheet());

/// Ask for prayer: a short title, then your voice or a written request, and whether to stay anonymous.
class NewRequestSheet extends StatefulWidget {
  const NewRequestSheet({super.key});

  static const maxSeconds = 60;
  static const maxTitleLength = 60;
  static const maxTextLength = 400;

  @override
  State<NewRequestSheet> createState() => _NewRequestSheetState();
}

class _NewRequestSheetState extends State<NewRequestSheet> {
  late final _recorder = RecorderController(maxSeconds: NewRequestSheet.maxSeconds, recorder: services.newRecorder());
  final _title = TextEditingController();
  final _text = TextEditingController();
  RequestKind _kind = RequestKind.voice;
  bool _anonymous = true;
  bool _posted = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _recorder.dispose();
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  bool get _canPost =>
      _title.text.trim().isNotEmpty &&
      switch (_kind) {
        RequestKind.voice => _recorder.phase == RecorderPhase.done && _recorder.clip != null,
        RequestKind.text => _text.text.trim().isNotEmpty,
      };

  void _setKind(RequestKind kind) {
    if (kind == RequestKind.text) _recorder.reset();
    setState(() => _kind = kind);
  }

  Future<void> _post() async {
    final user = services.session.user;
    await services.prayers.postRequest(
      title: _title.text.trim(),
      kind: _kind,
      text: _kind == RequestKind.text ? _text.text.trim() : null,
      length: _kind == RequestKind.voice ? _recorder.clip!.length : null,
      anonymous: _anonymous,
      authorName: user.name,
      place: user.place,
    );
    if (mounted) setState(() => _posted = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_posted) {
      return const SheetBody(
        children: [
          SuccessView(
            title: 'Request posted',
            body:
                'People can now pray for you, up to 100 voice prayers in the next 24 hours. You will hear each '
                'one under “For me”.',
          ),
        ],
      );
    }
    return ListenableBuilder(
      listenable: _recorder,
      builder: (context, _) => SheetBody(
        children: [
          const SheetHeader(kicker: 'Ask for prayer', title: 'What can we pray for?'),
          _Field(
            controller: _title,
            hint: 'Short title, e.g. Healing for my mother',
            maxLength: NewRequestSheet.maxTitleLength,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              const Text('How do you want to share it?', style: TextStyle(fontWeight: FontWeight.w700)),
              SegmentedTabs<RequestKind>(
                segments: const [
                  Segment(value: RequestKind.voice, label: 'Voice', icon: LucideIcons.mic),
                  Segment(value: RequestKind.text, label: 'Text', icon: LucideIcons.pencil),
                ],
                selected: _kind,
                onChanged: _setKind,
              ),
            ], 8),
          ),
          if (_kind == RequestKind.voice)
            RecorderPanel(controller: _recorder, label: 'Tell us in your own voice')
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Field(
                  controller: _text,
                  hint: 'Write what you would like people to pray for. Strangers will answer with their voice.',
                  maxLength: NewRequestSheet.maxTextLength,
                  lines: 5,
                ),
                const SizedBox(height: 4),
                Text(
                  '${_text.text.length} / ${NewRequestSheet.maxTextLength}',
                  textAlign: TextAlign.right,
                  style: AppText.small.copyWith(fontFeatures: AppText.tabular),
                ),
              ],
            ),
          _ToggleRow(
            title: 'Post anonymously',
            subtitle: 'Only your city is shown',
            value: _anonymous,
            onChanged: (v) => setState(() => _anonymous = v),
          ),
          const Text(
            'Your request stays open for 24 hours and takes up to 100 voice prayers. After that the voices are '
            'deleted, and the text stays in your History.',
            style: AppText.small,
          ),
          AppButton(label: 'Post request', expand: true, onPressed: _canPost ? _post : null),
        ],
      ),
    );
  }
}

/// Shown instead of the form when three of your requests are already open.
class RequestLimitSheet extends StatelessWidget {
  const RequestLimitSheet({super.key});

  @override
  Widget build(BuildContext context) {
    const max = PrayerStore.maxOpenRequests;
    return SheetBody(
      children: [
        const SheetHeader(kicker: 'Ask for prayer', title: 'You have $max open requests'),
        const Text(
          'To keep the wall fair, each person can have up to $max requests open at once. A new one can be '
          'posted as soon as one of yours ends.',
          style: AppText.muted,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            for (final m in services.prayers.myRequests)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(m.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 12),
                    CapChip('${m.hoursLeft}h left'),
                  ],
                ),
              ),
          ], 6),
        ),
        AppButton(label: 'OK', expand: true, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({required this.controller, required this.hint, required this.maxLength, this.lines = 1});

  final TextEditingController controller;
  final String hint;
  final int maxLength;
  final int lines;

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide(color: AppColors.line),
    );
    return TextField(
      controller: controller,
      maxLength: maxLength,
      minLines: lines,
      maxLines: lines,
      textCapitalization: TextCapitalization.sentences,
      style: const TextStyle(fontSize: 15, height: 1.45, color: AppColors.ink),
      decoration: InputDecoration(
        hintText: hint,
        hintMaxLines: lines,
        hintStyle: const TextStyle(color: AppColors.faint),
        counterText: '',
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: border,
        enabledBorder: border,
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: AppColors.espresso),
        ),
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      toggled: value,
      label: title,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(subtitle, style: AppText.small),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 46,
                  height: 28,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: value ? AppColors.espresso : AppColors.switchOff,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 150),
                    alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(
                        color: AppColors.card,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 3, offset: Offset(0, 1))],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
