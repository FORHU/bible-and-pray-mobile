import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/top_bar.dart';
import '../components/journey_section.dart';
import '../components/level_panel.dart';
import '../components/progress_panels.dart';
import '../components/verse_of_the_day_card.dart';

/// Verse of the day, today's journey, your level, the language and church races, and the admin queue.
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.bible, services.prayers, services.points],
      alsoListenTo: [services.session],
      builder: (context) => const TabScreen(
        children: [
          TopBar(title: 'BibleNPrayer'),
          VerseOfTheDayCard(),
          FullBleed(child: JourneySection()),
          LevelPanel(),
          LanguageRacePanel(),
          ChurchRacePanel(),
          _AdminButton(),
          FinePrint(
            'Prototype with example data. In the real app the admin queue is a separate dashboard. '
            'Points and payments are not real.',
          ),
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
      [services.bible],
      builder: (context) => AppButton(
        label: 'Admin: report queue',
        icon: LucideIcons.shield,
        variant: AppButtonVariant.white,
        expand: true,
        trailing: CountBadge('${services.bible.openReports}'),
        onPressed: () => context.go('/admin'),
      ),
    );
  }
}
