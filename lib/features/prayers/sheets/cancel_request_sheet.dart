import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/sheet.dart';

Future<void> showCancelRequestSheet(BuildContext context, String requestId) =>
    showAppSheet<void>(context, (_) => CancelRequestSheet(requestId: requestId));

/// Asks for confirmation before cancelling one of your own active requests. Dismissing this sheet
/// (the plain Cancel button, the close button, or tapping outside) cancels nothing; only the
/// confirm button below does.
class CancelRequestSheet extends StatefulWidget {
  const CancelRequestSheet({super.key, required this.requestId});

  final String requestId;

  @override
  State<CancelRequestSheet> createState() => _CancelRequestSheetState();
}

class _CancelRequestSheetState extends State<CancelRequestSheet> {
  bool _cancelling = false;
  String? _error;

  Future<void> _confirm() async {
    if (_cancelling) return;
    setState(() {
      _cancelling = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    try {
      await services.prayers.cancelRequest(widget.requestId);
      // Only this sheet's own route: if something already dismissed it, popping again would
      // take the screen underneath instead.
      if (mounted && ModalRoute.of(context)?.isCurrent != false) {
        Navigator.of(context).pop();
      }
      services.toasts.show(l10n.myRequestCancelledToast);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.requestUpdateFailedToast);
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.yourRequestLabel, title: l10n.myRequestCancelConfirmTitle),
        Text(l10n.myRequestCancelConfirmBody, style: AppText.small),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: AppColors.warmText, fontSize: 13)),
        Row(
          children: gapped([
            Expanded(
              child: AppButton(
                label: l10n.genericCancel,
                variant: AppButtonVariant.white,
                expand: true,
                onPressed: _cancelling ? null : () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(
              child: AppButton(
                key: const Key('confirm-cancel-request'),
                label: _cancelling ? l10n.myRequestCancellingEllipsis : l10n.myRequestCancelButton,
                expand: true,
                onPressed: _cancelling ? null : _confirm,
              ),
            ),
          ], 10, axis: Axis.horizontal),
        ),
      ],
    );
  }
}
