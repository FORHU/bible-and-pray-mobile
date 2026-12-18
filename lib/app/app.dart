import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/notifications/models/notification_target.dart';
import '../l10n/gen/app_localizations.dart';
import '../shared/components/toast.dart';
import '../shared/locale/app_locale.dart';
import 'router/app_router.dart';
import 'services.dart';
import 'theme/app_theme.dart';

class BibleNPrayerApp extends StatefulWidget {
  const BibleNPrayerApp({super.key});

  @override
  State<BibleNPrayerApp> createState() => _BibleNPrayerAppState();
}

class _BibleNPrayerAppState extends State<BibleNPrayerApp> {
  late final GoRouter _router = buildRouter(services.session);

  @override
  void initState() {
    super.initState();
    services.notifications.attachOpener(_openNotification);
  }

  /// A tapped notification. Opened on the next turn of the event loop, so a sign-in that just
  /// finished has settled the router on Home first.
  void _openNotification(Map<String, String> data) {
    final target = notificationTarget(data);
    if (target == null) return;
    Future<void>.delayed(Duration.zero, () {
      if (!mounted) return;
      switch (target) {
        case ReadingTarget():
          _router.go(target.location);
        case PrayerTarget(:final requestId):
          services.prayers.openFromNotification(requestId);
          // Over For me, so back returns there. A request that is no longer open shows For me.
          _router.go(services.prayers.openRequestId == requestId ? '/prayers/request/$requestId' : '/prayers');
        case CirclePrayerTarget():
          _router.go(target.location);
      }
    });
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: services.locale,
      builder: (context, _) => MaterialApp.router(
        title: 'BibleNPrayer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: _router,
        locale: services.locale.language.locale,
        supportedLocales: [for (final language in AppLocale.values) language.locale],
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // The toast sits above the navigator so it shows over bottom sheets too.
        builder: (context, child) => Stack(
          children: [
            child ?? const SizedBox.shrink(),
            Positioned(top: 0, left: 0, right: 0, child: ToastHost(controller: services.toasts)),
          ],
        ),
      ),
    );
  }
}
