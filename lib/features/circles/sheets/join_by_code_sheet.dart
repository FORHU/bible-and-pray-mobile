import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/sheet.dart';
import '../models/circle.dart';

Future<void> showJoinByCodeSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const JoinByCodeSheet());

/// Redeems a private circle's invitation code.
class JoinByCodeSheet extends StatefulWidget {
  const JoinByCodeSheet({super.key});

  @override
  State<JoinByCodeSheet> createState() => _JoinByCodeSheetState();
}

class _JoinByCodeSheetState extends State<JoinByCodeSheet> {
  final _code = TextEditingController();
  bool _joining = false;
  String? _error;
  Circle? _joinedCircle;

  @override
  void initState() {
    super.initState();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _redeem() async {
    final code = _code.text.trim();
    if (code.isEmpty || _joining) return;
    setState(() {
      _joining = true;
      _error = null;
    });
    try {
      final result = await services.circles.redeemInvite(code);
      if (mounted) setState(() => _joinedCircle = result.circle);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.code == 'invite_invalid'
            ? 'This code is invalid or no longer available.'
            : error.message;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not join. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final joined = _joinedCircle;
    if (joined != null) {
      return SheetBody(
        children: [
          SuccessView(title: 'Joined', body: 'You are now part of ${joined.name}.'),
        ],
      );
    }
    return SheetBody(
      children: [
        const SheetHeader(kicker: 'Churches, fellowships, friends', title: 'Join with a code'),
        const Text(
          'Ask the circle for its invitation code, then enter it below.',
          style: AppText.muted,
        ),
        TextField(
          key: const Key('join-code-field'),
          controller: _code,
          autocorrect: false,
          textCapitalization: TextCapitalization.none,
          onSubmitted: (_) => _redeem(),
          style: const TextStyle(fontSize: 15, color: AppColors.ink),
          decoration: InputDecoration(
            hintText: 'Invitation code',
            hintStyle: const TextStyle(color: AppColors.faint),
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              borderSide: BorderSide(color: AppColors.line),
            ),
          ),
        ),
        if (_error != null) Text(_error!, style: const TextStyle(color: AppColors.flag, fontSize: 13)),
        AppButton(
          key: const Key('join-code-submit'),
          label: _joining ? 'Joining…' : 'Join circle',
          expand: true,
          onPressed: _code.text.trim().isEmpty || _joining ? null : _redeem,
        ),
      ],
    );
  }
}
