import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/segmented.dart';
import '../../../shared/components/sheet.dart';
import '../models/circle.dart';

Future<void> showCreateCircleSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const CreateCircleSheet());

/// A new Circle's name, an optional description, whether it is public or private, and where it
/// reads from. The creator becomes its owner.
class CreateCircleSheet extends StatefulWidget {
  const CreateCircleSheet({super.key});

  static const maxNameLength = 80;
  static const maxDescriptionLength = 500;

  @override
  State<CreateCircleSheet> createState() => _CreateCircleSheetState();
}

class _CreateCircleSheetState extends State<CreateCircleSheet> {
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _language = TextEditingController();
  final _country = TextEditingController();
  CircleVisibility _visibility = CircleVisibility.private;
  bool _creating = false;
  String? _error;
  Circle? _created;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _language.dispose();
    _country.dispose();
    super.dispose();
  }

  bool get _canCreate => _name.text.trim().isNotEmpty && !_creating;

  Future<void> _create() async {
    if (!_canCreate) return;
    setState(() {
      _creating = true;
      _error = null;
    });
    try {
      final circle = await services.circles.create(
        name: _name.text.trim(),
        description: _description.text.trim().isEmpty ? null : _description.text.trim(),
        visibility: _visibility,
        language: _language.text.trim().isEmpty ? null : _language.text.trim(),
        country: _country.text.trim().isEmpty ? null : _country.text.trim(),
      );
      if (mounted) setState(() => _created = circle);
    } on NetworkError {
      if (mounted) setState(() => _error = AppLocalizations.of(context).offlineConnectRetry);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = AppLocalizations.of(context).circleCreateFailedError);
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final created = _created;
    if (created != null) {
      return SheetBody(
        children: [
          SuccessView(
            title: l10n.circleCreatedTitle,
            body: created.visibility == CircleVisibility.public
                ? l10n.circleCreatedPublicBody(created.name)
                : l10n.circleCreatedPrivateBody(created.name),
          ),
        ],
      );
    }
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.circlesKicker, title: l10n.circlesCreateHeaderTitle),
        _Field(fieldKey: const Key('create-circle-name'), controller: _name, hint: l10n.circleNameHint, maxLength: CreateCircleSheet.maxNameLength),
        _Field(
          fieldKey: const Key('create-circle-description'),
          controller: _description,
          hint: l10n.circleDescriptionHintOptional,
          maxLength: CreateCircleSheet.maxDescriptionLength,
          lines: 3,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            Text(l10n.circleWhoCanFindLabel, style: const TextStyle(fontWeight: FontWeight.w700)),
            SegmentedTabs<CircleVisibility>(
              segments: [
                Segment(value: CircleVisibility.private, label: l10n.circleVisibilityPrivate),
                Segment(value: CircleVisibility.public, label: l10n.circleVisibilityPublic),
              ],
              selected: _visibility,
              onChanged: (v) => setState(() => _visibility = v),
            ),
            Text(
              _visibility == CircleVisibility.public ? l10n.circlePublicNote : l10n.circlePrivateNote,
              style: AppText.small,
            ),
          ], 8),
        ),
        Row(
          children: gapped([
            Expanded(
              child: _Field(fieldKey: const Key('create-circle-language'), controller: _language, hint: l10n.circleLanguageHintOptional, maxLength: 60),
            ),
            Expanded(
              child: _Field(fieldKey: const Key('create-circle-country'), controller: _country, hint: l10n.circleCountryHintOptional, maxLength: 100),
            ),
          ], 10, axis: Axis.horizontal),
        ),
        if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
        AppButton(
          key: const Key('create-circle-submit'),
          label: _creating ? l10n.circleCreatingEllipsis : l10n.circleCreateSubmitButton,
          expand: true,
          onPressed: _canCreate ? _create : null,
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({this.fieldKey, required this.controller, required this.hint, required this.maxLength, this.lines = 1});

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
