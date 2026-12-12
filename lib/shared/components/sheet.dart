import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'app_button.dart';
import 'layout.dart';

/// Opens a bottom sheet over the whole app (bottom bar included), up to 88% of the screen.
Future<T?> showAppSheet<T>(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.bg,
    barrierColor: AppColors.scrim,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .88),
    builder: builder,
  );
}

/// A sheet's scrolling content: grab handle, then [children] 18px apart.
class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 10, 20, 28 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: gapped([const _GrabHandle(), ...children], 18),
      ),
    );
  }
}

class _GrabHandle extends StatelessWidget {
  const _GrabHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 5,
        decoration: BoxDecoration(color: AppColors.grab, borderRadius: BorderRadius.circular(3)),
      ),
    );
  }
}

/// Kicker (and optional big title) with a close button on the right.
class SheetHeader extends StatelessWidget {
  const SheetHeader({super.key, required this.kicker, this.title});

  final String kicker;
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                kicker,
                style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AppColors.muted),
              ),
              if (title != null) ...[const SizedBox(height: 4), Text(title!, style: AppText.h2.copyWith(fontSize: 24))],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Semantics(
          button: true,
          label: AppLocalizations.of(context).genericClose,
          child: Material(
            color: AppColors.card,
            shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).pop(),
              child: const SizedBox(width: 36, height: 36, child: Icon(LucideIcons.x, size: 16, color: AppColors.ink)),
            ),
          ),
        ),
      ],
    );
  }
}

/// The check mark, a title, a line of text and Done: what every sheet shows when it worked.
class SuccessView extends StatelessWidget {
  const SuccessView({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
      child: Column(
        children: gapped([
          Container(
            width: 68,
            height: 68,
            decoration: const BoxDecoration(color: AppColors.espresso, shape: BoxShape.circle),
            child: const Icon(LucideIcons.check, size: 30, color: AppColors.card),
          ),
          Text(title, textAlign: TextAlign.center, style: AppText.h2.copyWith(fontSize: 24)),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(body, textAlign: TextAlign.center, style: AppText.muted),
          ),
          AppButton(label: AppLocalizations.of(context).doneButton, expand: true, onPressed: () => Navigator.of(context).pop()),
        ], 12),
      ),
    );
  }
}
