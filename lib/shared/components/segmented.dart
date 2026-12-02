import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

class Segment<T> {
  const Segment({required this.value, required this.label, this.icon, this.badge});

  final T value;
  final String label;
  final IconData? icon;
  final Widget? badge;
}

/// Equal-width pill segments on a soft track; the selected one is white and raised.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({super.key, required this.segments, required this.selected, required this.onChanged});

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(999)),
      child: Row(
        children: [
          for (final s in segments)
            Expanded(
              child: _SegmentButton(segment: s, selected: s.value == selected, onTap: () => onChanged(s.value)),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({required this.segment, required this.selected, required this.onTap});

  final Segment<Object?> segment;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : AppColors.muted;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.card : Colors.transparent,
        shape: const StadiumBorder(),
        elevation: selected ? 1 : 0,
        shadowColor: const Color(0x14000000),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (segment.icon != null) ...[Icon(segment.icon, size: 15, color: color), const SizedBox(width: 6)],
                Flexible(
                  child: Text(
                    segment.label,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontWeight: FontWeight.w600, color: color),
                  ),
                ),
                if (segment.badge != null) ...[const SizedBox(width: 6), segment.badge!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
