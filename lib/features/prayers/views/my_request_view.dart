import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/components/layout.dart';
import '../../library/components/offline_tab_notice.dart';
import '../components/my_request_page.dart';

/// One of your requests on its own screen, opened over For me (or over Home), so the back
/// button, swiping back and Android's back all return to where it was opened from.
///
/// When the request leaves your open requests (God answered, cancelled, or it ended), the
/// screen closes by itself and Prayers shows where it went.
class MyRequestView extends StatelessWidget {
  const MyRequestView({super.key, required this.requestId});

  final String requestId;

  /// Leaves the request: back to the screen underneath, or to Prayers when nothing is.
  static void close(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go('/prayers');
    }
  }

  @override
  Widget build(BuildContext context) {
    final prayers = services.prayers;
    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, _) {
        // Leaving by swipe or Android back: Prayers shows For me again, as the back button did.
        if (didPop && prayers.openRequestId == requestId) prayers.closeMyRequest();
      },
      // Its own background, like every screen opened over a tab: without it the screen is
      // see-through and the list shows through it while you swipe it away.
      child: Material(
        color: AppColors.bg,
        child: StoreGate(
          stores: [prayers, services.points],
          alsoListenTo: [services.player],
          offline: (context, retry) => OfflineTabNotice(onRetry: retry),
          builder: (context) {
            final open = prayers.myRequests.any((r) => r.id == requestId);
            if (!open) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) close(context);
              });
              return const SizedBox.shrink();
            }
            return TabScreen(children: [MyRequestPage(request: prayers.myRequestById(requestId))]);
          },
        ),
      ),
    );
  }
}
