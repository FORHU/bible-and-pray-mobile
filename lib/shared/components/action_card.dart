import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// A wide rounded card that says what to do next: a small kicker, a bold line, and a round icon on
/// the right ("Next open verse · Read Genesis 1:12", "Play 4 new prayers"). [calm] is the white
/// version for something already done. Without [onTap] it is not a button.
class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.kicker,
    required this.title,
    this.subtitle,
    this.icon,
    this.calm = false,
    this.onTap,
  });

  final String kicker;
  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool calm;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final fg = calm ? AppColors.ink : AppColors.card;
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(kicker, style: TextStyle(fontSize: 12, color: fg.withValues(alpha: .75))),
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: fg),
                ),
                if (subtitle != null) Text(subtitle!, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ],
            ),
          ),
          if (icon != null) ...[
            const SizedBox(width: 12),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, color: calm ? AppColors.soft : const Color(0x29FFFFFF)),
              child: Icon(icon, size: 18, color: fg),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      child: Material(
        color: calm ? AppColors.card : AppColors.espresso,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: calm ? const BorderSide(color: AppColors.line) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}
