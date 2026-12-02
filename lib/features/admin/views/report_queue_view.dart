import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../components/report_card.dart';

/// Admin: recordings listeners reported, most reports first. Removing one reopens its verse.
/// In the real app this is a separate dashboard; the prototype shows it inside the app.
class ReportQueueView extends StatelessWidget {
  const ReportQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.bible],
      alsoListenTo: [services.player],
      builder: (context) {
        final bible = services.bible;
        return TabScreen(
          children: [
            Row(
              children: [
                CircleIconButton(
                  icon: LucideIcons.chevronLeft,
                  iconSize: 20,
                  semanticLabel: 'Back to Home',
                  onPressed: () => context.go('/home'),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Report queue',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink),
                  ),
                ),
                const _AdminTag(),
              ],
            ),
            // Equal heights, so a label that wraps does not make one card taller.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: gapped(
                  [
                    Expanded(
                      child: _Stat(value: bible.openReports, label: 'to review'),
                    ),
                    Expanded(
                      child: _Stat(value: bible.totalReports, label: 'reports in total'),
                    ),
                    Expanded(
                      child: _Stat(value: bible.removedThisWeek, label: 'removed this week'),
                    ),
                  ],
                  8,
                  axis: Axis.horizontal,
                ),
              ),
            ),
            const Text(
              'Listeners report recordings that are not the Bible. Nothing is hidden until an admin decides. '
              'Removing a recording reopens the verse for the next person.',
              style: AppText.small,
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([for (final item in bible.reportQueue) ReportCard(item: item)], 10),
            ),
          ],
        );
      },
    );
  }
}

class _AdminTag extends StatelessWidget {
  const _AdminTag();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: AppColors.espresso, borderRadius: BorderRadius.circular(6)),
      child: const Text(
        'ADMIN',
        style: TextStyle(fontSize: 10, letterSpacing: .6, fontWeight: FontWeight.w600, color: AppColors.card),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatCount(value),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              letterSpacing: -.4,
              color: AppColors.ink,
              fontFeatures: AppText.tabular,
            ),
          ),
          Text(label, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
        ],
      ),
    );
  }
}
