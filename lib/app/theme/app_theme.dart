import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

abstract final class AppFonts {
  /// Interface text.
  static const ui = 'DMSans';

  /// Scripture and quotes.
  static const word = 'Newsreader';
}

/// Type scale from the prototype. Sizes are logical pixels; heights are line-height ratios.
abstract final class AppText {
  static const tabular = [FontFeature.tabularFigures()];

  static const h1 = TextStyle(
    fontSize: 30,
    height: 1.05,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.6,
    color: AppColors.ink,
  );
  static const h2 = TextStyle(
    fontSize: 19,
    height: 1.2,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.38,
    color: AppColors.ink,
  );
  static const h3 = TextStyle(
    fontSize: 16,
    height: 1.25,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.32,
    color: AppColors.ink,
  );
  static const body = TextStyle(fontSize: 14, height: 1.45, color: AppColors.ink);
  static const small = TextStyle(fontSize: 12, height: 1.35, color: AppColors.muted);
  static const muted = TextStyle(fontSize: 14, height: 1.45, color: AppColors.muted);
  static const kicker = TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.muted);
  static const bigNumber = TextStyle(
    fontSize: 34,
    height: 1,
    fontWeight: FontWeight.w600,
    letterSpacing: -1,
    color: AppColors.ink,
    fontFeatures: tabular,
  );
  static const scripture = TextStyle(fontFamily: AppFonts.word, fontSize: 19, height: 1.35, color: AppColors.ink);
}

abstract final class AppTheme {
  /// How an inner screen opens, and how swiping back closes it.
  ///
  /// Android with gesture navigation: predictive back. The screen follows a back swipe from either
  /// edge and shows the page under it (Android 14+, with `enableOnBackInvokedCallback` in the
  /// manifest); older Android fades. Android with the 3 navigation buttons has no back swipe of
  /// its own, so the app draws the iPhone's swipe from the left edge there
  /// ([AndroidSwipeBackPageTransitionsBuilder]). iOS: the native swipe from the left edge. On the web the browser's own back (and
  /// Safari's edge swipe) already goes back, so Flutter's swipe stays off there to avoid going back
  /// twice.
  static const pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: kIsWeb ? FadeForwardsPageTransitionsBuilder() : AndroidSwipeBackPageTransitionsBuilder(),
      TargetPlatform.iOS: kIsWeb ? FadeForwardsPageTransitionsBuilder() : CupertinoPageTransitionsBuilder(),
    },
  );

  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.espresso,
      primary: AppColors.espresso,
      onPrimary: AppColors.card,
      surface: AppColors.bg,
      onSurface: AppColors.ink,
    );
    return ThemeData(
      colorScheme: scheme,
      fontFamily: AppFonts.ui,
      scaffoldBackgroundColor: AppColors.bg,
      splashFactory: InkRipple.splashFactory,
      textTheme: const TextTheme(bodyMedium: AppText.body, bodyLarge: AppText.body),
      textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.espresso),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.espresso),
      pageTransitionsTheme: pageTransitions,
    );
  }
}

/// Page transitions for Android that always let people swipe back.
///
/// With gesture navigation, Android owns the screen's edges: its back gesture shows a preview of
/// the page underneath ([PredictiveBackPageTransitionsBuilder]). With the 3 navigation buttons,
/// Android has no back swipe at all, so the app draws the iPhone's swipe from the left edge
/// instead ([CupertinoPageTransitionsBuilder]). The phone reports gesture navigation as a left
/// system gesture inset.
class AndroidSwipeBackPageTransitionsBuilder extends PageTransitionsBuilder {
  const AndroidSwipeBackPageTransitionsBuilder();

  static const _systemGesture = PredictiveBackPageTransitionsBuilder();
  static const _edgeSwipe = CupertinoPageTransitionsBuilder();

  /// Whether the phone has its own back gesture on the left edge.
  static bool hasSystemBackGesture(BuildContext context) =>
      (MediaQuery.maybeSystemGestureInsetsOf(context)?.left ?? 0) > 0;

  @override
  Duration get transitionDuration => _systemGesture.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _systemGesture.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final builder = hasSystemBackGesture(context) ? _systemGesture : _edgeSwipe;
    return builder.buildTransitions<T>(route, context, animation, secondaryAnimation, child);
  }
}
