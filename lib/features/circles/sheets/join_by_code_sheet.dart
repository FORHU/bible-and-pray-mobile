import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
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
        _error = switch (error) {
          NetworkError() => AppLocalizations.of(context).offlineConnectRetry,
          _ when error.code == 'invite_invalid' => AppLocalizations.of(context).circleCodeInvalidError,
          _ => error.message,
        };
      });
    } catch (_) {
      if (mounted) setState(() => _error = AppLocalizations.of(context).circleJoinFailedError);
    } finally {
      if (mounted) setState(() => _joining = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final joined = _joinedCircle;
    if (joined != null) {
      return SheetBody(
        children: [
          SuccessView(title: l10n.circleJoinedTitle, body: l10n.circleJoinedBody(joined.name)),
        ],
      );
    }
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.circlesKicker, title: l10n.circleJoinWithCodeTitle),
        Text(
          l10n.circleJoinCodeInstructions,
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
            hintText: l10n.circleInvitationCodeHint,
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
          label: _joining ? l10n.circleJoiningEllipsis : l10n.circleJoinCircleButton,
          expand: true,
          onPressed: _code.text.trim().isEmpty || _joining ? null : _redeem,
        ),
      ],
    );
  }
}
