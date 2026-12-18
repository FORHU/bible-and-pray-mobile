import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/layout.dart';

/// A tab that needs the server, opened without a connection: says so and points to the books
/// downloaded on this device, which still read offline. [onRetry] tries the server again.
class OfflineTabNotice extends StatelessWidget {
  const OfflineTabNotice({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Watch([services.library], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasDownloads = services.library.downloads.isNotEmpty;
    return Center(
      key: const Key('offline-tab-notice'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.offlineTabTitle, style: AppText.h3),
            const SizedBox(height: 6),
            Text(
              hasDownloads ? l10n.offlineTabBody : l10n.offlineTabBodyNoDownloads,
              style: AppText.muted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (hasDownloads) ...[
              AppButton(
                key: const Key('open-downloads'),
                label: l10n.offlineTabOpenDownloads,
                icon: LucideIcons.bookOpen,
                small: true,
                onPressed: () => context.go('/bible'),
              ),
              const SizedBox(height: 8),
            ],
            AppButton(
              key: const Key('offline-retry'),
              label: l10n.loadFailedRetry,
              small: true,
              variant: AppButtonVariant.white,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
