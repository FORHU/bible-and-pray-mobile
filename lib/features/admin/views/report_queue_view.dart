import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../components/report_card.dart';

/// Moderators: voice-overs listeners reported, waiting ones first, most reports first. Removing
/// one reopens its verse. Only staff accounts (moderator or admin) see it.
class ReportQueueView extends StatelessWidget {
  const ReportQueueView({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      // Its own background, so the screen is not see-through while you swipe it away.
      color: AppColors.bg,
      child: StoreGate(
        stores: [services.bible],
        alsoListenTo: [services.player],
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          final bible = services.bible;
          if (!bible.isStaff) {
            return TabScreen(
              children: [
                _BackRow(),
                Panel(
                  children: [
                    Text(l10n.adminModeratorsOnlyTitle, style: AppText.h3),
                    Text(l10n.adminModeratorsOnlyBody, style: AppText.muted),
                  ],
                ),
              ],
            );
          }
          return TabScreen(
            children: [
              Row(
                children: [
                  CircleIconButton(
                    icon: LucideIcons.chevronLeft,
                    iconSize: 20,
                    semanticLabel: l10n.adminBackToHomeSemantics,
                    onPressed: () => _backToHome(context),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.adminReportQueueTitle,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink),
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
                        child: _Stat(value: bible.openReports, label: l10n.adminStatToReview),
                      ),
                      Expanded(
                        child: _Stat(value: bible.totalReports, label: l10n.adminStatTotalReports),
                      ),
                      Expanded(
                        child: _Stat(value: bible.removedThisWeek, label: l10n.adminStatRemovedThisWeek),
                      ),
                    ],
                    8,
                    axis: Axis.horizontal,
                  ),
                ),
              ),
              Text(l10n.adminQueueExplainer, style: AppText.small),
              if (bible.reportQueue.isEmpty)
                Panel(children: [Text(l10n.adminQueueEmptyNote, style: AppText.muted)])
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: gapped([for (final item in bible.reportQueue) ReportCard(item: item)], 10),
                ),
            ],
          );
        },
      ),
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
      child: Text(
        AppLocalizations.of(context).adminTagLabel,
        style: const TextStyle(fontSize: 10, letterSpacing: .6, fontWeight: FontWeight.w600, color: AppColors.card),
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

class _BackRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleIconButton(
          icon: LucideIcons.chevronLeft,
          iconSize: 20,
          semanticLabel: AppLocalizations.of(context).adminBackToHomeSemantics,
          onPressed: () => _backToHome(context),
        ),
      ],
    );
  }
}

/// Back to Home: the page the queue was pushed over, or Home itself when the queue was opened
/// straight from its address (a link, or the web's address bar) with nothing under it.
void _backToHome(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/home');
  }
}
