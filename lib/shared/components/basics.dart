import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';

final _thousands = NumberFormat.decimalPattern('en_US');

/// 1240 → "1,240".
String formatCount(num n) => _thousands.format(n);

/// 14 → "0:14", 75 → "1:15".
String formatClock(int seconds) => '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// A white rounded card with a hairline border: the prototype's `.panel`.
class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.children,
    this.gap = 14,
    this.padding = const EdgeInsets.all(18),
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  final List<Widget> children;
  final double gap;
  final EdgeInsetsGeometry padding;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(crossAxisAlignment: crossAxisAlignment, children: _gap(children, gap)),
    );
  }
}

List<Widget> _gap(List<Widget> children, double gap) => [
  for (var i = 0; i < children.length; i++) ...[if (i > 0) SizedBox(height: gap), children[i]],
];

/// A thin progress bar (6px, espresso on soft).
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(3),
        child: SizedBox(
          height: 6,
          child: ColoredBox(
            color: AppColors.soft,
            child: Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: v,
                heightFactor: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.espresso,
                    borderRadius: BorderRadius.all(Radius.circular(3)),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded label on a photo: dark glass by default, white when [light]. Icons are star yellow.
class Pill extends StatelessWidget {
  const Pill(this.label, {super.key, this.icon, this.iconColor, this.light = false, this.trailingIcon});

  final String label;
  final IconData? icon;

  /// After the label: a chevron when the pill opens something.
  final IconData? trailingIcon;
  final Color? iconColor;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final fg = light ? AppColors.ink : AppColors.card;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: light ? AppColors.card : AppColors.glass,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 13, color: iconColor ?? AppColors.star), const SizedBox(width: 5)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  color: fg,
                  fontWeight: light ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (trailingIcon != null) ...[const SizedBox(width: 5), Icon(trailingIcon, size: 13, color: fg)],
          ],
        ),
      ),
    );
  }
}

/// Small solid tag: "In the Bible" (espresso) or "Saved" / "You prayed" (green).
class StatusTag extends StatelessWidget {
  const StatusTag(this.label, {super.key, this.positive = false});

  final String label;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: positive ? AppColors.good : AppColors.espresso,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10.5, height: 1.2, fontWeight: FontWeight.w600, color: AppColors.card),
        ),
      ),
    );
  }
}

/// The small "You" chip next to your church or language.
class YouChip extends StatelessWidget {
  const YouChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(999)),
      child: Text(
        AppLocalizations.of(context).youChip,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.ink),
      ),
    );
  }
}

/// Warm count badge ("3", "new").
class CountBadge extends StatelessWidget {
  const CountBadge(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.warm, borderRadius: BorderRadius.circular(9)),
      child: Text(
        label,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.card, height: 1),
      ),
    );
  }
}

/// "23 / 100": how many prayed out of the cap. Warm when the request is [full].
class CapChip extends StatelessWidget {
  const CapChip(this.label, {super.key, this.full = false});

  final String label;
  final bool full;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: full ? AppColors.warmSoft : AppColors.soft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: full ? AppColors.warmText : AppColors.muted,
            fontFeatures: AppText.tabular,
          ),
        ),
      ),
    );
  }
}

/// "You give · 300 points": a label and a bold value, with a hairline under all but the [last].
class SummaryRow extends StatelessWidget {
  const SummaryRow({super.key, required this.label, required this.value, this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Text(label, style: AppText.muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700, fontFeatures: AppText.tabular),
            ),
          ),
        ],
      ),
    );
  }
}

/// A soft box of fine print explaining what is kept and for how long.
class KeepNote extends StatelessWidget {
  const KeepNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(14)),
      child: Text(text, style: const TextStyle(fontSize: 12, height: 1.45, color: AppColors.muted)),
    );
  }
}

/// "God answered" (green) or "Still praying" (warm).
class StatusPill extends StatelessWidget {
  const StatusPill(this.label, {super.key, required this.positive});

  final String label;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: positive ? AppColors.good.withValues(alpha: .14) : AppColors.warmSoft,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        child: Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w700,
            color: positive ? AppColors.good : AppColors.warmText,
          ),
        ),
      ),
    );
  }
}

/// Section title with an optional trailing note or link. The (short) title keeps its width; the
/// trailing part takes the rest, right-aligned, and is the one that wraps when space is tight.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    if (trailing == null) return Text(title, style: AppText.h2);
    return Row(
      children: [
        Text(title, style: AppText.h2),
        const SizedBox(width: 12),
        Expanded(
          child: Align(alignment: Alignment.centerRight, child: trailing),
        ),
      ],
    );
  }
}

/// Two pills on a photo, pushed to either side; the left one gives way first.
class PillRow extends StatelessWidget {
  const PillRow({super.key, required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    // No Spacer: it would take half the free space and cut the left pill short. With
    // spaceBetween the left pill may use all the room the right one leaves.
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: left),
        const SizedBox(width: 8),
        right,
      ],
    );
  }
}

/// Muted "All 66 ›"-style link text.
class LinkLabel extends StatelessWidget {
  const LinkLabel(this.label, {super.key, this.chevron = false});

  final String label;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Flexible, so a narrow screen (or a larger display size) shortens the label instead of
        // running it past the edge. It still takes its natural width wherever there is room.
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.muted),
          ),
        ),
        if (chevron) const Icon(LucideIcons.chevronRight, size: 15, color: AppColors.muted),
      ],
    );
  }
}

/// Kicker line above a large title.
class TitleBlock extends StatelessWidget {
  const TitleBlock({super.key, required this.kicker, required this.title});

  final String kicker;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kicker, style: AppText.kicker),
        const SizedBox(height: 4),
        Text(title, style: AppText.h1),
      ],
    );
  }
}

/// A round button with an icon, white with a hairline border unless [color] is given.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.size = 40,
    this.iconSize = 18,
    this.color = AppColors.card,
    this.iconColor = AppColors.ink,
    this.bordered = true,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final double size;
  final double iconSize;
  final Color color;
  final Color iconColor;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final shape = CircleBorder(side: bordered ? const BorderSide(color: AppColors.line) : BorderSide.none);
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: color,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(icon, size: iconSize, color: iconColor),
          ),
        ),
      ),
    );
  }
}

/// The round espresso play button on voice rows.
class PlayButton extends StatelessWidget {
  const PlayButton({super.key, required this.onPressed, required this.semanticLabel, this.size = 40, this.showStop = false});

  final VoidCallback onPressed;
  final String semanticLabel;
  final double size;
  final bool showStop;

  @override
  Widget build(BuildContext context) {
    return CircleIconButton(
      icon: showStop ? Icons.stop_rounded : Icons.play_arrow_rounded,
      size: size,
      iconSize: size * .55,
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      color: AppColors.espresso,
      iconColor: AppColors.card,
      bordered: false,
    );
  }
}

/// The muted fine print under some screens.
class FinePrint extends StatelessWidget {
  const FinePrint(this.text, {super.key, this.center = true});

  final String text;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: center ? TextAlign.center : TextAlign.start,
      style: TextStyle(fontSize: center ? 11.5 : 12, height: 1.4, color: AppColors.muted),
    );
  }
}
