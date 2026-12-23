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
class MyRequestView extends StatefulWidget {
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
  State<MyRequestView> createState() => _MyRequestViewState();
}

class _MyRequestViewState extends State<MyRequestView> {
  /// Whether a close is already waiting on a frame, so a burst of store updates asks once
  /// instead of once per update. Several pops would take the screens underneath this one.
  bool _closing = false;

  /// Closes this screen once it is the screen a pop would actually leave.
  ///
  /// Cancelling reports itself in two steps: the store announces the request is gone and only
  /// then finishes refreshing History. That announcement arrives while the "Cancel request?"
  /// sheet is still open, and a sheet is a route above this one on the same navigator, so
  /// popping then would dismiss the sheet rather than this screen. The sheet would then close
  /// itself, taking a second route, and this screen's next update would take a third: the
  /// Prayers screen underneath, leaving nothing on screen at all.
  void _closeWhenOnTop() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback(_tryClose);
  }

  void _tryClose(Duration _) {
    if (!mounted) return;
    // A sheet (Cancel request?, God answered, a love gift) is still above this screen: let it
    // finish, then close on a later frame.
    if (ModalRoute.of(context)?.isCurrent == false) {
      WidgetsBinding.instance.addPostFrameCallback(_tryClose);
      return;
    }
    _closing = false;
    MyRequestView.close(context);
  }

  @override
  Widget build(BuildContext context) {
    final prayers = services.prayers;
    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, _) {
        // Leaving by swipe or Android back: Prayers shows For me again, as the back button did.
        if (didPop && prayers.openRequestId == widget.requestId) prayers.closeMyRequest();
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
            final open = prayers.myRequests.any((r) => r.id == widget.requestId);
            if (!open) {
              _closeWhenOnTop();
              return const SizedBox.shrink();
            }
            return TabScreen(
              children: [MyRequestPage(request: prayers.myRequestById(widget.requestId))],
            );
          },
        ),
      ),
    );
  }
}
