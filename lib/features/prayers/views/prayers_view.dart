import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/segmented.dart';
import '../../../shared/components/top_bar.dart';
import '../../../shared/components/sheet.dart';
import '../components/history_section.dart';
import '../components/my_request_page.dart';
import '../components/my_requests_section.dart';
import '../components/request_card.dart';
import '../sheets/new_request_sheet.dart';
import '../stores/prayer_store.dart';
import '../api/prayer_repository.dart';

/// The prayer wall, For me (your open requests, each with its own page) and History.
class PrayersView extends StatefulWidget {
  const PrayersView({super.key});

  @override
  State<PrayersView> createState() => _PrayersViewState();
}

class _PrayersViewState extends State<PrayersView> with WidgetsBindingObserver {
  Timer? _replyTimer;

  @override
  void initState() {
    super.initState();
    if (services.prayers.refreshOnTabChange) {
      WidgetsBinding.instance.addObserver(this);
      _replyTimer = Timer.periodic(const Duration(seconds: 10), (_) {
        if (WidgetsBinding.instance.lifecycleState ==
            AppLifecycleState.resumed) {
          unawaited(services.prayers.checkForReplies());
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(services.prayers.checkForReplies());
    }
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.prayers, services.points],
      alsoListenTo: [services.player],
      builder: (context) {
        final prayers = services.prayers;
        final tab = prayers.tab;
        if (prayers.openRequestId case final id?) {
          return TabScreen(
            children: [MyRequestPage(request: prayers.myRequestById(id))],
          );
        }
        final (kicker, title) = switch (tab) {
          PrayerTab.wall => (
            '${prayers.openCount} open requests',
            'Someone needs your voice',
          ),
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
                    children: [
                      const _WallControls(),
                      if (prayers.wallError != null)
                        _WallLoadError(
                          message: prayers.wallError!,
                          onRetry: prayers.retryWallLoad,
                        ),
                      if (prayers.wallLoading && prayers.requests.isNotEmpty)
                        const LinearProgressIndicator(minHeight: 2),
                      if (prayers.requests.isEmpty && prayers.wallLoading)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                        )
                      else if (prayers.requests.isEmpty &&
                          prayers.wallError == null)
                        _WallEmpty(filters: prayers.filters)
                      else if (prayers.requests.isNotEmpty)
                        ...gapped([
                          for (final r in prayers.requests)
                            RequestCard(request: r),
                        ], 12),
                      if (prayers.hasMoreWall || prayers.loadingMore)
                        AppButton(
                          label: prayers.loadingMore
                              ? 'Loading…'
                              : 'Load more requests',
                          variant: AppButtonVariant.white,
                          expand: true,
                          onPressed: prayers.loadingMore || prayers.wallLoading
                              ? null
                              : prayers.loadMore,
                        ),
                    ],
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

class _WallControls extends StatefulWidget {
  const _WallControls();

  @override
  State<_WallControls> createState() => _WallControlsState();
}

class _WallControlsState extends State<_WallControls> {
  Timer? _searchDelay;
  late final TextEditingController _search = TextEditingController(
    text: services.prayers.filters.search,
  );

  @override
  void dispose() {
    _searchDelay?.cancel();
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: gapped([
      TextField(
        controller: _search,
        onChanged: (value) {
          _searchDelay?.cancel();
          _searchDelay = Timer(
            const Duration(milliseconds: 280),
            () => services.prayers.search(value),
          );
        },
        decoration: InputDecoration(
          hintText: 'Search requests',
          prefixIcon: const Icon(LucideIcons.search, size: 18),
          filled: true,
          fillColor: AppColors.card,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 12,
            horizontal: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppColors.line),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppColors.line),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: AppColors.espresso),
          ),
        ),
      ),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: gapped(
            [
              _WallPill(
                'Newest',
                selected:
                    services.prayers.filters.sort == PrayerWallSort.newest,
                onTap: () => _set(sort: PrayerWallSort.newest),
              ),
              _WallPill(
                'Ending soon',
                selected:
                    services.prayers.filters.sort == PrayerWallSort.endingSoon,
                onTap: () => _set(sort: PrayerWallSort.endingSoon),
              ),
              _WallPill(
                'Saved',
                selected: services.prayers.filters.savedOnly,
                onTap: () => _set(saved: !services.prayers.filters.savedOnly),
              ),
              _WallPill(
                'Not prayed today',
                selected: services.prayers.filters.notPrayedToday,
                onTap: () =>
                    _set(notPrayed: !services.prayers.filters.notPrayedToday),
              ),
              AppButton(
                label: 'Filters',
                icon: LucideIcons.slidersHorizontal,
                small: true,
                variant: AppButtonVariant.white,
                onPressed: () => showAppSheet<void>(
                  context,
                  (_) => const _PrayerFilterSheet(),
                ),
              ),
            ],
            7,
            axis: Axis.horizontal,
          ),
        ),
      ),
    ], 12),
  );

  void _set({PrayerWallSort? sort, bool? saved, bool? notPrayed}) {
    final current = services.prayers.filters;
    services.prayers.updateFilters(
      current.copyWith(sort: sort, savedOnly: saved, notPrayedToday: notPrayed),
    );
  }
}

class _WallPill extends StatelessWidget {
  const _WallPill(this.label, {required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.espresso : AppColors.card,
    shape: StadiumBorder(
      side: BorderSide(color: selected ? AppColors.espresso : AppColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.card : AppColors.ink,
          ),
        ),
      ),
    ),
  );
}

class _PrayerFilterSheet extends StatefulWidget {
  const _PrayerFilterSheet();

  @override
  State<_PrayerFilterSheet> createState() => _PrayerFilterSheetState();
}

class _PrayerFilterSheetState extends State<_PrayerFilterSheet> {
  late String? _category = services.prayers.filters.category;
  late RangeValues _count = RangeValues(
    (services.prayers.filters.minimumPrayerCount ?? 0).toDouble(),
    (services.prayers.filters.maximumPrayerCount ?? 100).toDouble(),
  );

  @override
  Widget build(BuildContext context) => SheetBody(
    children: [
      const SheetHeader(kicker: 'Prayer Wall', title: 'Filters'),
      const Text('Category', style: AppText.h3),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _WallPill(
            'All',
            selected: _category == null,
            onTap: () => setState(() => _category = null),
          ),
          for (final category in services.prayers.categories)
            _WallPill(
              category,
              selected: _category == category,
              onTap: () => setState(() => _category = category),
            ),
        ],
      ),
      Row(
        children: [
          const Expanded(child: Text('Prayer count', style: AppText.h3)),
          Text(
            '${_count.start.round()}–${_count.end.round()}',
            style: AppText.muted,
          ),
        ],
      ),
      RangeSlider(
        values: _count,
        min: 0,
        max: 100,
        divisions: 20,
        activeColor: AppColors.espresso,
        onChanged: (value) => setState(() => _count = value),
      ),
      const Row(
        children: [
          Icon(LucideIcons.languages, size: 17, color: AppColors.muted),
          SizedBox(width: 8),
          Expanded(child: Text('Language')),
          StatusTag('English'),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: AppButton(
              label: 'Clear',
              variant: AppButtonVariant.white,
              onPressed: () {
                services.prayers.updateFilters(
                  services.prayers.filters.copyWith(
                    clearCategory: true,
                    clearPrayerCount: true,
                  ),
                );
                Navigator.of(context).pop();
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: AppButton(
              label: 'Show requests',
              onPressed: () {
                services.prayers.updateFilters(
                  services.prayers.filters.copyWith(
                    category: _category,
                    clearCategory: _category == null,
                    minimumPrayerCount: _count.start.round(),
                    maximumPrayerCount: _count.end.round(),
                  ),
                );
                Navigator.of(context).pop();
              },
            ),
          ),
        ],
      ),
    ],
  );
}

class _WallEmpty extends StatelessWidget {
  const _WallEmpty({required this.filters});

  final PrayerWallFilters filters;

  bool get filtered =>
      filters.search.isNotEmpty ||
      filters.savedOnly ||
      filters.notPrayedToday ||
      filters.category != null ||
      filters.minimumPrayerCount != null ||
      filters.maximumPrayerCount != null;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: AppColors.line),
    ),
    child: Column(
      children: [
        const Icon(LucideIcons.heartHandshake, size: 28, color: AppColors.warm),
        const SizedBox(height: 8),
        Text(
          filtered
              ? 'No requests match these filters'
              : 'No open prayer requests yet',
          style: AppText.h3,
        ),
        const SizedBox(height: 4),
        Text(
          filtered
              ? 'Try another search or clear a filter.'
              : 'Tap Ask for prayer to share a request.',
          textAlign: TextAlign.center,
          style: AppText.muted,
        ),
      ],
    ),
  );
}

class _WallLoadError extends StatelessWidget {
  const _WallLoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppColors.warmSoft,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: AppColors.noteText, fontSize: 13),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}

class _PrayerTabs extends StatelessWidget {
  const _PrayerTabs();

  @override
  Widget build(BuildContext context) =>
      Watch([services.prayers], builder: _build);

  Widget _build(BuildContext context) {
    final prayers = services.prayers;
    final newPrayers = prayers.newPrayerCount;
    return SegmentedTabs<PrayerTab>(
      segments: [
        const Segment(value: PrayerTab.wall, label: 'Wall'),
        Segment(
          value: PrayerTab.mine,
          label: 'For me',
          badge: newPrayers > 0 ? CountBadge('$newPrayers') : null,
        ),
        const Segment(value: PrayerTab.history, label: 'History'),
      ],
      selected: prayers.tab,
      onChanged: prayers.showTab,
    );
  }
}
