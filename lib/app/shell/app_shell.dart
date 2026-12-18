import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../services.dart';
import '../theme/app_colors.dart';
import 'now_playing_bar.dart';

/// The frame around the five tabs: the page, the now-playing bar floating above the bottom bar,
/// and the bottom bar itself.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  /// The bottom bar, in order. Home, Bible and Prayers first, then Circles beside Prayers, with
  /// Points last, as in the V3 prototype's own tab bar. Public so the order can be asserted
  /// without reaching into the widget tree.
  ///
  /// Points keeps its place here and its full route, wallet, balance, activity and downloads;
  /// only [visibleTabs] leaves it out of the rendered bar, per the V3 UI revision that drops its
  /// shortcut. Reach it in a test with `goToRoute(tester, '/points')`.
  static const tabs = [
    ('/home', 'Home', LucideIcons.house, true),
    ('/bible', 'Bible', LucideIcons.bookOpen, true),
    ('/prayers', 'Prayers', LucideIcons.heart, true),
    ('/circles', 'Circles', LucideIcons.users, true),
    ('/points', 'Points', LucideIcons.circleDollarSign, false),
  ];

  static List<String> get tabOrder => [for (final (_, label, _, _) in tabs) label];
  static List<String> get tabPaths => [for (final (path, _, _, _) in tabs) path];

  /// The tabs the bottom bar actually renders.
  static List<(String, String, IconData)> get visibleTabs => [
    for (final (path, label, icon, visible) in tabs) if (visible) (path, label, icon),
  ];

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  @override
  void initState() {
    super.initState();
    // After this frame: loading notifies listeners, which must not happen mid-build.
    scheduleMicrotask(services.loadAll);
  }

  /// Android back on the first screen of Bible, Prayers, Circles or Points goes to Home, the
  /// way most tabbed apps behave; only back on Home leaves the app. Screens opened inside a tab
  /// are popped by their own navigator before this is asked.
  bool get _backGoesHome =>
      widget.location != '/home' && AppShell.tabPaths.contains(widget.location);

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_backGoesHome,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _backGoesHome) context.go('/home');
      },
      child: Scaffold(
        backgroundColor: AppColors.bg,
        body: Stack(
          children: [
            Positioned.fill(child: widget.child),
            const Positioned(left: 12, right: 12, bottom: 12, child: NowPlayingBar()),
          ],
        ),
        bottomNavigationBar: _TabBar(location: widget.location),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.location});

  final String location;

  /// The label shown to the user, in the interface language. The key passed to [_TabButton] stays
  /// in English (the identifier [AppShell.tabs] already carries), so `nav-home` etc. never change
  /// when the interface language does.
  static String _displayLabel(AppLocalizations l10n, String path) => switch (path) {
    '/home' => l10n.navHome,
    '/bible' => l10n.navBible,
    '/prayers' => l10n.navPrayers,
    '/circles' => l10n.navCircles,
    '/points' => l10n.navPoints,
    _ => path,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
          child: Row(
            children: [
              for (final (path, label, icon) in AppShell.visibleTabs)
                Expanded(
                  child: _TabButton(
                    label: label,
                    displayLabel: _displayLabel(l10n, path),
                    icon: icon,
                    selected: location.startsWith(path),
                    onTap: () => context.go(path),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.displayLabel,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  /// The English identifier `nav-${label.toLowerCase()}` is derived from: stable across languages.
  final String label;

  /// What is actually shown and announced, in the interface language.
  final String displayLabel;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ink : AppColors.faint;
    return Semantics(
      button: true,
      selected: selected,
      label: displayLabel,
      excludeSemantics: true,
      child: InkWell(
        key: Key('nav-${label.toLowerCase()}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              Text(
                displayLabel,
                style: TextStyle(fontSize: 11, color: color, fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
