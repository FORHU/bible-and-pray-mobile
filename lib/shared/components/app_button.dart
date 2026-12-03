import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

enum AppButtonVariant { dark, white, plain }

/// The prototype's pill buttons: espresso, white with a border, or plain text.
/// Disabled (null [onPressed]) buttons fade to 35%.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.dark,
    this.small = false,
    this.expand = false,
    this.shadow = false,
    this.trailing,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool small;

  /// Fill the available width.
  final bool expand;

  /// The floating "Ask for prayer" button's lift.
  final bool shadow;

  /// Shown after the label, such as a count badge.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final (bg, fg, side) = switch (variant) {
      AppButtonVariant.dark => (AppColors.espresso, AppColors.card, BorderSide.none),
      AppButtonVariant.white => (AppColors.card, AppColors.ink, const BorderSide(color: AppColors.line)),
      AppButtonVariant.plain => (Colors.transparent, AppColors.ink, BorderSide.none),
    };
    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : .35,
        child: Material(
          color: bg,
          shape: StadiumBorder(side: side),
          clipBehavior: Clip.antiAlias,
          elevation: shadow ? 10 : 0,
          shadowColor: const Color(0x4D3D312C),
          child: InkWell(
            onTap: onPressed,
            child: Padding(
              padding: small
                  ? const EdgeInsets.symmetric(horizontal: 14, vertical: 9)
                  : const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, size: small ? 15 : 18, color: fg), const SizedBox(width: 8)],
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontWeight: FontWeight.w600,
                        fontSize: small ? 13 : 14.5,
                        height: 1.2,
                      ),
                    ),
                  ),
                  if (trailing != null) ...[const SizedBox(width: 8), trailing!],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
