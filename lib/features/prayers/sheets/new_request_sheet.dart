import 'dart:async';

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
import '../components/request_card.dart';
import '../models/prayer_request.dart';
import '../stores/prayer_store.dart';

/// Ask for prayer. With three requests already open, explains the limit instead.
Future<void> showNewRequestSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => services.prayers.canPost ? const NewRequestSheet() : const RequestLimitSheet());

/// Ask for prayer: a short title, then a written request and/or your own voice (at least one of the
/// two), and whether to stay anonymous.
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
  /// Matches the artifact's `openNewRequest()`: a category is always pre-selected, so posting is
  /// never blocked on one. Health, the first of [kPrayerCategories], is the default.
  final _category = TextEditingController(text: kPrayerCategories.first);
  bool _anonymous = true;
  bool _posted = false;
  bool _posting = false;
  bool _missingContentTouched = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    _text.addListener(() => setState(() {}));
    _category.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _recorder.dispose();
    _title.dispose();
    _text.dispose();
    _category.dispose();
    super.dispose();
  }

  /// Everything but whether there's a written request or a recording, which is validated (with
  /// its own message) on submit, rather than just disabling Post with no explanation.
  bool get _canPost => _title.text.trim().isNotEmpty;

  Future<void> _post(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    if (_text.text.trim().isEmpty && _recorder.clip == null) {
      setState(() => _missingContentTouched = true);
      return;
    }
    setState(() {
      _posting = true;
      _error = null;
    });
    final user = services.session.user;
    try {
      await services.prayers.postRequest(
        title: _title.text.trim(),
        kind: _recorder.clip != null ? RequestKind.voice : RequestKind.text,
        text: _text.text.trim(),
        length: _recorder.clip?.length,
        clip: _recorder.clip,
        category: _category.text.trim(),
        anonymous: _anonymous,
        authorName: user.name,
        place: user.place,
      );
      await services.homeStats.load(force: true);
      if (mounted) setState(() => _posted = true);
      // Prayer notifications are on by default: after your request is the moment to ask Android.
      unawaited(services.notifications.askAfterPrayerRequest());
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = switch (error) {
        NetworkError() => l10n.offlineConnectRetry,
        _ when error.code == 'open_request_limit' => l10n.openRequestLimitError,
        _ => error.message,
      });
    } catch (_) {
      if (mounted) setState(() => _error = l10n.postRequestFailedError);
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_posted) {
      return SheetBody(
        children: [
          SuccessView(
            title: l10n.requestPostedTitle,
            body: l10n.requestPostedBody,
          ),
        ],
      );
    }
    return ListenableBuilder(
      listenable: _recorder,
      builder: (context, _) => SheetBody(
        children: [
          SheetHeader(kicker: l10n.askForPrayerKicker, title: l10n.whatCanWePrayForTitle),
          _Field(
            fieldKey: const Key('new-request-title'),
            controller: _title,
            hint: l10n.titleFieldHint,
            maxLength: NewRequestSheet.maxTitleLength,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              _Field(
                fieldKey: const Key('new-request-category'),
                controller: _category,
                hint: l10n.genericCategory,
                maxLength: 60,
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in kPrayerCategories)
                    _CategoryOption(
                      prayerCategoryLabel(l10n, category),
                      selected: _category.text.trim() == category,
                      onTap: () => _category.text = category,
                    ),
                ],
              ),
            ], 8),
          ),
          Text(l10n.howToShareLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              Text(l10n.writeRequestLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
              _Field(
                fieldKey: const Key('new-request-body'),
                controller: _text,
                hint: l10n.writeRequestBodyHint,
                maxLength: NewRequestSheet.maxTextLength,
                lines: 5,
              ),
              Text(
                l10n.charCountLabel(_text.text.length, NewRequestSheet.maxTextLength),
                textAlign: TextAlign.right,
                style: AppText.small.copyWith(fontFeatures: AppText.tabular),
              ),
            ], 4),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: gapped([
              Text(l10n.addVoiceLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
              RecorderPanel(controller: _recorder, label: l10n.tellUsInYourVoiceLabel),
              if (_missingContentTouched && _text.text.trim().isEmpty && _recorder.clip == null)
                Text(
                  l10n.writeOrVoiceRequiredError,
                  key: const Key('new-request-missing-content-error'),
                  style: const TextStyle(color: AppColors.flag, fontSize: 13),
                ),
            ], 8),
          ),
          _ToggleRow(
            title: l10n.postAnonymouslyLabel,
            subtitle: l10n.onlyCityShownSubtitle,
            value: _anonymous,
            onChanged: (v) => setState(() => _anonymous = v),
          ),
          Text(
            l10n.newRequestRetentionNote,
            style: AppText.small,
          ),
          if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
          AppButton(label: _posting ? l10n.postingEllipsis : l10n.postRequestButton, expand: true, onPressed: _canPost && !_posting ? () => _post(context) : null),
        ],
      ),
    );
  }
}

class _CategoryOption extends StatelessWidget {
  const _CategoryOption(this.label, {required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.espresso : AppColors.card,
    shape: StadiumBorder(side: BorderSide(color: selected ? AppColors.espresso : AppColors.line)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          label,
          style: TextStyle(color: selected ? AppColors.card : AppColors.ink, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    ),
  );
}

/// Shown instead of the form when three of your requests are already open.
class RequestLimitSheet extends StatelessWidget {
  const RequestLimitSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const max = PrayerStore.maxOpenRequests;
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.askForPrayerKicker, title: l10n.requestLimitTitle(max)),
        Text(
          l10n.requestLimitBody(max),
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
                    CapChip(l10n.hoursLeftChip(m.hoursLeft)),
                  ],
                ),
              ),
          ], 6),
        ),
        AppButton(label: l10n.genericOk, expand: true, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    this.fieldKey,
    required this.controller,
    required this.hint,
    required this.maxLength,
    this.lines = 1,
  });

  final Key? fieldKey;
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
      key: fieldKey,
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
