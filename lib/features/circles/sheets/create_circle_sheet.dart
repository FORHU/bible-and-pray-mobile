import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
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
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not create your circle. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final created = _created;
    if (created != null) {
      return SheetBody(
        children: [
          SuccessView(
            title: 'Circle created',
            body: created.visibility == CircleVisibility.public
                ? '${created.name} is public: anyone can find and join it.'
                : '${created.name} is private: share an invitation code so others can join.',
          ),
        ],
      );
    }
    return SheetBody(
      children: [
        const SheetHeader(kicker: 'Churches, fellowships, friends', title: 'Create a circle'),
        _Field(fieldKey: const Key('create-circle-name'), controller: _name, hint: 'Circle name', maxLength: CreateCircleSheet.maxNameLength),
        _Field(
          fieldKey: const Key('create-circle-description'),
          controller: _description,
          hint: 'What is this circle for? (optional)',
          maxLength: CreateCircleSheet.maxDescriptionLength,
          lines: 3,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: gapped([
            const Text('Who can find this circle?', style: TextStyle(fontWeight: FontWeight.w700)),
            SegmentedTabs<CircleVisibility>(
              segments: const [
                Segment(value: CircleVisibility.private, label: 'Private'),
                Segment(value: CircleVisibility.public, label: 'Public'),
              ],
              selected: _visibility,
              onChanged: (v) => setState(() => _visibility = v),
            ),
            Text(
              _visibility == CircleVisibility.public
                  ? 'Anyone can find and join a public circle.'
                  : 'A private circle is joined only with an invitation code.',
              style: AppText.small,
            ),
          ], 8),
        ),
        Row(
          children: gapped([
            Expanded(
              child: _Field(fieldKey: const Key('create-circle-language'), controller: _language, hint: 'Language (optional)', maxLength: 60),
            ),
            Expanded(
              child: _Field(fieldKey: const Key('create-circle-country'), controller: _country, hint: 'Country (optional)', maxLength: 100),
            ),
          ], 10, axis: Axis.horizontal),
        ),
        if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
        AppButton(
          key: const Key('create-circle-submit'),
          label: _creating ? 'Creating…' : 'Create circle',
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
