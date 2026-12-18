import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Navigation that keeps the screen a reader came from underneath them, so the back
/// button and swiping back both return there.
extension StackNavigation on BuildContext {
  /// Whether the screen on top was pushed over another one (for example a chapter opened
  /// from Home's verse of the day, or from a circle), rather than reached through its own
  /// place in the route tree.
  bool get isOpenedOver {
    final router = GoRouter.maybeOf(this);
    return router != null &&
        router.routerDelegate.currentConfiguration.lastOrNull
            is ImperativeRouteMatch;
  }

  /// Opens [location] on top. A pushed screen pushes, so everything it was opened over
  /// stays underneath; otherwise this is a plain [GoRouterHelper.go].
  void openOnTop(String location) =>
      isOpenedOver ? push(location) : go(location);

  /// Swaps the screen on top for [location], keeping what is underneath when the screen
  /// was pushed (paging through chapters opened from Home or a circle); otherwise this is
  /// a plain [GoRouterHelper.go].
  void swapTop(String location) {
    final router = GoRouter.maybeOf(this);
    final top = router?.routerDelegate.currentConfiguration.lastOrNull;
    if (top is ImperativeRouteMatch) {
      // pushReplacement never completes the replaced page's push() future. Hand the new
      // page's result on to it, so whoever pushed the first page (a circle waiting to
      // sync the reading) hears back once the reader finally leaves.
      router!.pushReplacement<Object?>(location).then(top.complete);
    } else {
      go(location);
    }
  }
}
