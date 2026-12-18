import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/segmented.dart';
import '../../../shared/components/top_bar.dart';
import '../../../shared/components/sheet.dart';
import '../../library/components/offline_tab_notice.dart';
import '../components/history_section.dart';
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
  /// How often For me looks for new prayers on your requests.
  static const replyCheckEvery = Duration(seconds: 10);

  /// How often the Prayer Wall looks for new requests while it is on screen.
  static const wallCheckEvery = Duration(seconds: 20);

  Timer? _replyTimer;
  Timer? _wallTimer;

  /// Pulled down to refresh: the pull's own spinner shows, so the wall's loading bar stays hidden.
  bool _pulling = false;

  Future<void> _pullToRefresh() async {
    setState(() => _pulling = true);
    try {
      await services.prayers.refreshCurrentTab();
    } catch (_) {
      // Each list shows its own retry message; the spinner just stops.
    } finally {
      if (mounted) setState(() => _pulling = false);
    }
  }

  @override
  void initState() {
    super.initState();
    if (services.prayers.refreshOnTabChange) {
      WidgetsBinding.instance.addObserver(this);
      _replyTimer = Timer.periodic(replyCheckEvery, (_) {
        if (_canCheck) unawaited(services.prayers.checkForReplies());
      });
      _wallTimer = Timer.periodic(wallCheckEvery, (_) {
        if (_canCheck) unawaited(services.prayers.checkWallForUpdates());
      });
      // Coming back to the Prayers tab shows requests posted while you were elsewhere.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _canCheck) {
          unawaited(services.prayers.checkWallForUpdates());
        }
      });
    }
  }

  /// Only while the app is in front and the phone is not offline, so no data or battery goes to
  /// checks nobody sees.
  bool get _canCheck =>
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed &&
      !services.session.isOffline;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !services.session.isOffline) {
      unawaited(services.prayers.checkForReplies());
      unawaited(services.prayers.checkWallForUpdates());
    }
  }

  @override
  void dispose() {
    _replyTimer?.cancel();
    _wallTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.prayers, services.points],
      alsoListenTo: [services.player],
      offline: (context, retry) => OfflineTabNotice(onRetry: retry),
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final prayers = services.prayers;
        final tab = prayers.tab;
        final (kicker, title) = switch (tab) {
          PrayerTab.wall => (
            l10n.wallOpenRequestsKicker(prayers.openCount),
            l10n.wallNeedsVoiceTitle,
          ),
          PrayerTab.mine => (
            l10n.mineOpenRequestsKicker(prayers.myRequests.length, PrayerStore.maxOpenRequests),
            l10n.minePrayerRequestsTitle,
          ),
          PrayerTab.history => (l10n.historyPastRequestsKicker, l10n.historyTitle),
        };
        return Stack(
          children: [
            TabScreen(
              onRefresh: _pullToRefresh,
              children: [
                TopBar(title: l10n.navPrayers),
                TitleBlock(kicker: kicker, title: title),
                const _PrayerTabs(),
                switch (tab) {
                  PrayerTab.wall => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Not const: it reads services.prayers.filters directly, so it must be a
                      // new (non-identical) instance each rebuild or Flutter's element diffing
                      // skips rebuilding it entirely and its selected-state pills never update.
                      _WallControls(),
                      // A fixed gap below the filter/action controls, distinct from the 12px
                      // between cards: without it the controls sit flush against the wall content.
                      const SizedBox(height: 16),
                      if (prayers.wallError != null) ...[
                        _WallLoadError(
                          message: prayers.wallError!,
                          onRetry: prayers.retryWallLoad,
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (prayers.wallLoading &&
                          prayers.requests.isNotEmpty &&
                          !_pulling) ...[
                        const LinearProgressIndicator(minHeight: 2),
                        const SizedBox(height: 16),
                      ],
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
                      if (prayers.hasMoreWall || prayers.loadingMore) ...[
                        const SizedBox(height: 16),
                        AppButton(
                          label: prayers.loadingMore
                              ? l10n.loadingEllipsis
                              : l10n.wallLoadMoreRequests,
                          variant: AppButtonVariant.white,
                          expand: true,
                          onPressed: prayers.loadingMore || prayers.wallLoading
                              ? null
                              : prayers.loadMore,
                        ),
                      ],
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
                  label: l10n.askForPrayerButton,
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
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
          hintText: l10n.prayerSearchHint,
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
                l10n.wallSortNewest,
                selected:
                    services.prayers.filters.sort == PrayerWallSort.newest,
                onTap: () => _set(sort: PrayerWallSort.newest),
              ),
              _WallPill(
                l10n.wallSortEndingSoon,
                selected:
                    services.prayers.filters.sort == PrayerWallSort.endingSoon,
                onTap: () => _set(sort: PrayerWallSort.endingSoon),
              ),
              _WallPill(
                l10n.wallFilterSaved,
                selected: services.prayers.filters.savedOnly,
                onTap: () => _set(saved: !services.prayers.filters.savedOnly),
              ),
              _WallPill(
                l10n.wallFilterNotPrayedToday,
                selected: services.prayers.filters.notPrayedToday,
                onTap: () =>
                    _set(notPrayed: !services.prayers.filters.notPrayedToday),
              ),
              _FiltersButton(),
            ],
            7,
            axis: Axis.horizontal,
          ),
        ),
      ),
    ], 12),
    );
  }

  void _set({PrayerWallSort? sort, bool? saved, bool? notPrayed}) {
    final current = services.prayers.filters;
    services.prayers.updateFilters(
      current.copyWith(sort: sort, savedOnly: saved, notPrayedToday: notPrayed),
    );
  }
}

/// Matches the artifact's `.fbtn`: a plain white button, filled dark with the active count once a
/// category or prayer-count filter is set from the filter sheet, as a persistent-selection state
/// (unlike the ordinary "Load more" or "Ask for prayer" buttons, which never carry a selection).
class _FiltersButton extends StatelessWidget {
  const _FiltersButton();

  static int _activeCount(PrayerWallFilters filters) {
    var n = 0;
    if (filters.category != null) n++;
    // The filter sheet always sends the slider's current bounds, even when left at its full
    // 0–100 default: only count the prayer-count filter as active once it has actually narrowed.
    if ((filters.minimumPrayerCount ?? 0) > 0 || (filters.maximumPrayerCount ?? 100) < 100) n++;
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final active = _activeCount(services.prayers.filters);
    return AppButton(
      key: const Key('prayer-filters-button'),
      label: active > 0 ? l10n.filtersButtonActive(active) : l10n.filtersButtonLabel,
      icon: LucideIcons.slidersHorizontal,
      small: true,
      variant: active > 0 ? AppButtonVariant.dark : AppButtonVariant.white,
      onPressed: () => showAppSheet<void>(context, (_) => const _PrayerFilterSheet()),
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
    children: [
      SheetHeader(kicker: l10n.prayerWallKicker, title: l10n.filtersTitle),
      Text(l10n.genericCategory, style: AppText.h3),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _WallPill(
            l10n.categoryAllOption,
            selected: _category == null,
            onTap: () => setState(() => _category = null),
          ),
          for (final category in services.prayers.categories)
            _WallPill(
              prayerCategoryLabel(l10n, category),
              selected: _category == category,
              onTap: () => setState(() => _category = category),
            ),
        ],
      ),
      Row(
        children: [
          Expanded(child: Text(l10n.filterPrayerCountLabel, style: AppText.h3)),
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
      Row(
        children: [
          const Icon(LucideIcons.languages, size: 17, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.filterLanguageLabel)),
          StatusTag(l10n.languageNameEnglish),
        ],
      ),
      Row(
        children: [
          Expanded(
            child: AppButton(
              label: l10n.genericClear,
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
              label: l10n.filterShowRequests,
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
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
              ? l10n.wallEmptyFilteredTitle
              : l10n.wallEmptyTitle,
          style: AppText.h3,
        ),
        const SizedBox(height: 4),
        Text(
          filtered
              ? l10n.wallEmptyFilteredBody
              : l10n.wallEmptyBody,
          textAlign: TextAlign.center,
          style: AppText.muted,
        ),
      ],
    ),
    );
  }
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
        TextButton(onPressed: onRetry, child: Text(AppLocalizations.of(context).bibleActionRetry)),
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
    final l10n = AppLocalizations.of(context);
    final prayers = services.prayers;
    final newPrayers = prayers.newPrayerCount;
    return SegmentedTabs<PrayerTab>(
      segments: [
        Segment(value: PrayerTab.wall, label: l10n.prayerTabWall),
        Segment(
          value: PrayerTab.mine,
          label: l10n.prayerTabForMe,
          badge: newPrayers > 0 ? CountBadge('$newPrayers') : null,
        ),
        Segment(value: PrayerTab.history, label: l10n.prayerTabHistory),
      ],
      selected: prayers.tab,
      onChanged: prayers.showTab,
    );
  }
}
