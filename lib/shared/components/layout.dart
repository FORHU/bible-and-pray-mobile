import 'package:material_ui/material_ui.dart';

import '../../app/api/api_exception.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../loadable_store.dart';

/// [children] with [gap] of space between each.
List<Widget> gapped(Iterable<Widget> children, double gap, {Axis axis = Axis.vertical}) {
  final out = <Widget>[];
  for (final child in children) {
    if (out.isNotEmpty) out.add(axis == Axis.vertical ? SizedBox(height: gap) : SizedBox(width: gap));
    out.add(child);
  }
  return out;
}

/// Marks a [TabScreen] child that runs edge to edge (a horizontal strip) instead of inside the
/// 18px side gutter.
class FullBleed extends StatelessWidget {
  const FullBleed({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// The scrolling body every screen shares: 18px gutter, 24px between sections, and room at the
/// bottom for the now-playing bar and the floating button.
class TabScreen extends StatelessWidget {
  const TabScreen({
    super.key,
    required this.children,
    this.gap = 24,
    this.top = 8,
    this.safeTop = true,
    this.onRefresh,
  });

  static const bottomRoom = 120.0;

  final List<Widget> children;
  final double gap;
  final double top;
  final bool safeTop;

  /// When set, pulling the screen down from the top runs this and shows a spinner until it ends.
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final refresh = onRefresh;
    final scroll = SingleChildScrollView(
      // A short screen can still be pulled down to refresh.
      physics: refresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.only(top: top, bottom: bottomRoom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: gapped(
          children.map(
            (c) => c is FullBleed ? c : Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: c),
          ),
          gap,
        ),
      ),
    );
    return SafeArea(
      top: safeTop,
      bottom: false,
      child: refresh == null ? scroll : RefreshIndicator(onRefresh: refresh, child: scroll),
    );
  }
}

/// Rebuilds [builder] whenever any of [listenables] changes.
///
/// Every component that reads a store wraps itself in this. A parent's rebuild is not enough:
/// a component built as `const` is reused as-is and would show stale data.
class Watch extends StatelessWidget {
  const Watch(this.listenables, {super.key, required this.builder});

  final List<Listenable> listenables;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(listenable: Listenable.merge(listenables), builder: (context, _) => builder(context));
  }
}

/// Shows a spinner until [stores] have loaded, a retry message if one failed (or [offline] when the
/// failure is no connection), else [builder].
/// Rebuilds whenever any of [stores] (or [alsoListenTo]) changes.
class StoreGate extends StatelessWidget {
  const StoreGate({
    super.key,
    required this.stores,
    required this.builder,
    this.alsoListenTo = const [],
    this.offline,
  });

  final List<LoadableStore> stores;
  final List<Listenable> alsoListenTo;
  final WidgetBuilder builder;

  /// Shown in place of the generic failure when every store that failed could not reach the
  /// server (no connection), with a retry for them. Null keeps the generic failure.
  final Widget Function(BuildContext context, VoidCallback retry)? offline;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([...stores, ...alsoListenTo]),
      builder: (context, _) {
        final failed = stores.where((s) => s.error != null).toList();
        if (failed.isNotEmpty) {
          void retry() {
            for (final s in failed) {
              s.load(force: true);
            }
          }

          final showOffline = offline;
          if (showOffline != null && failed.every((s) => s.error is NetworkError)) {
            return showOffline(context, retry);
          }
          return _LoadFailed(onRetry: retry);
        }
        if (stores.any((s) => !s.isLoaded)) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2.5));
        }
        return builder(context);
      },
    );
  }
}

class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.loadFailedTitle, style: AppText.h3),
            const SizedBox(height: 6),
            Text(l10n.loadFailedBody, style: AppText.muted, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.line),
                shape: const StadiumBorder(),
              ),
              child: Text(l10n.loadFailedRetry),
            ),
          ],
        ),
      ),
    );
  }
}
