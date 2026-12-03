import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/segmented.dart';
import '../../../shared/components/top_bar.dart';
import '../components/history_section.dart';
import '../components/my_request_page.dart';
import '../components/my_requests_section.dart';
import '../components/request_card.dart';
import '../sheets/new_request_sheet.dart';
import '../stores/prayer_store.dart';

/// The prayer wall, For me (your open requests, each with its own page) and History.
class PrayersView extends StatelessWidget {
  const PrayersView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.prayers, services.points],
      alsoListenTo: [services.player],
      builder: (context) {
        final prayers = services.prayers;
        final tab = prayers.tab;
        if (prayers.openRequestId case final id?) {
          return TabScreen(children: [MyRequestPage(request: prayers.myRequestById(id))]);
        }
        final (kicker, title) = switch (tab) {
          PrayerTab.wall => ('${prayers.openCount} open requests', 'Someone needs your voice'),
          PrayerTab.mine => (
            '${prayers.myRequests.length} of ${PrayerStore.maxOpenRequests} open requests',
            'Your prayer requests',
          ),
          PrayerTab.history => ('Your past requests', 'Prayer history'),
        };
        return Stack(
          children: [
            TabScreen(
              children: [
                const TopBar(title: 'Prayers'),
                TitleBlock(kicker: kicker, title: title),
                const _PrayerTabs(),
                switch (tab) {
                  PrayerTab.wall => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: gapped([for (final r in prayers.requests) RequestCard(request: r)], 12),
                  ),
                  PrayerTab.mine => const MyRequestsSection(),
                  PrayerTab.history => const HistorySection(),
                },
              ],
            ),
            if (tab != PrayerTab.history)
              Positioned(
                right: 18,
                // Clear of the now-playing bar when it is showing.
                bottom: services.player.current != null ? 88 : 16,
                child: AppButton(
                  label: 'Ask for prayer',
                  icon: LucideIcons.plus,
                  shadow: true,
                  onPressed: () => showNewRequestSheet(context),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PrayerTabs extends StatelessWidget {
  const _PrayerTabs();

  @override
  Widget build(BuildContext context) => Watch([services.prayers], builder: _build);

  Widget _build(BuildContext context) {
    final prayers = services.prayers;
    final newPrayers = prayers.newPrayerCount;
    return SegmentedTabs<PrayerTab>(
      segments: [
        const Segment(value: PrayerTab.wall, label: 'Wall'),
        Segment(value: PrayerTab.mine, label: 'For me', badge: newPrayers > 0 ? CountBadge('$newPrayers') : null),
        const Segment(value: PrayerTab.history, label: 'History'),
      ],
      selected: prayers.tab,
      onChanged: prayers.showTab,
    );
  }
}
