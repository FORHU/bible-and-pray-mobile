import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../components/journey_section.dart';
import '../components/level_panel.dart';
import '../components/progress_panels.dart';
import '../components/verse_of_the_day_card.dart';

/// Verse of the day, today's journey, your level, the language and church races, and (for
/// moderators) the report queue.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StoreGate(
      stores: [services.bible, services.prayers, services.points],
      alsoListenTo: [services.session],
      builder: (context) => TabScreen(
        children: [
          TopBar(title: l10n.appName),
          const VerseOfTheDayCard(),
          const FullBleed(child: JourneySection()),
          const LevelPanel(),
          const LanguageRacePanel(),
          const ChurchRacePanel(),
          const _AdminButton(),
          FinePrint(l10n.homeExampleDataNote),
        ],
      ),
    );
  }
}

class _AdminButton extends StatelessWidget {
  const _AdminButton();

  @override
  Widget build(BuildContext context) {
    return Watch(
      [services.bible, services.session],
      // Moderators and admins only.
      builder: (context) => !services.session.isStaff
          ? const SizedBox.shrink()
          : AppButton(
              label: AppLocalizations.of(context).homeAdminReportQueue,
              icon: LucideIcons.shield,
              variant: AppButtonVariant.white,
              expand: true,
              trailing: CountBadge('${services.bible.openReports}'),
              onPressed: () => context.go('/admin'),
            ),
    );
  }
}
