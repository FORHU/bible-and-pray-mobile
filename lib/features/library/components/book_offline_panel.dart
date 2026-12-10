import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../sheets/purchase_sheet.dart';

/// On a book's page: buy it for offline reading, or (once you own it) download it, see the
/// download progress, and remove the copy from this device. Downloads are always free.
class BookOfflinePanel extends StatelessWidget {
  const BookOfflinePanel({super.key, required this.bookId, required this.bookName});

  final String bookId;
  final String bookName;

  @override
  Widget build(BuildContext context) => Watch([services.library, services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final library = services.library;
    final version = services.bible.version;
    final translation = services.bible.edition.translation;
    final children = <Widget>[
      Row(
        children: [
          const Icon(LucideIcons.download, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.offlineReadOffline, style: AppText.h3)),
          if (library.isDownloaded(bookId, version))
            StatusTag(l10n.tagDownloaded, positive: true)
          else if (library.owns(bookId))
            StatusTag(l10n.tagOwned, positive: true),
        ],
      ),
    ];

    if (library.error != null) {
      children.addAll([
        Text(l10n.offlineLibraryLoadFailed, style: AppText.small),
        AppButton(label: l10n.loadFailedRetry, small: true, variant: AppButtonVariant.white, onPressed: () => library.load(force: true)),
      ]);
    } else if (!library.isLoaded) {
      children.add(const LinearProgressIndicator(minHeight: 2));
    } else if (library.needsAccount) {
      children.add(Text(l10n.offlineSignInToBuy, style: AppText.small));
    } else if (library.progressOf(bookId, version) case final progress?) {
      children.addAll([
        ProgressBar(value: progress),
        Text(
          l10n.offlineDownloading(bookName, translation, (progress * 100).round()),
          key: const Key('download-progress'),
          style: AppText.small,
        ),
      ]);
    } else if (library.owns(bookId)) {
      if (library.isDownloaded(bookId, version)) {
        children.addAll([
          Text(l10n.offlineOnDeviceNote(bookName, translation), style: AppText.small),
          AppButton(
            key: const Key('remove-download'),
            label: l10n.offlineRemoveFromDevice,
            small: true,
            variant: AppButtonVariant.white,
            onPressed: () => _remove(context, version),
          ),
          FinePrint(l10n.offlineKeepForeverNote, center: false),
        ]);
      } else {
        children.addAll([
          Text(l10n.offlineOwnNote, style: AppText.small),
          AppButton(
            key: const Key('download-book'),
            label: l10n.offlineDownloadTranslation(translation),
            icon: LucideIcons.download,
            expand: true,
            onPressed: () => _download(context, version),
          ),
        ]);
      }
    } else {
      final book = library.book(bookId);
      if (book == null || !book.forSale) {
        children.add(Text(l10n.offlineNotAvailable, style: AppText.small));
      } else {
        children.addAll([
          Text(l10n.offlineBuyOnceNote(bookName), style: AppText.small),
          AppButton(
            key: const Key('buy-book'),
            label: book.pendingPurchaseId == null ? l10n.offlineBuyFor(book.priceLabel) : l10n.offlineFinishBuying(book.priceLabel),
            expand: true,
            onPressed: () => showPurchaseSheet(context, bookId: bookId, bookName: bookName),
          ),
        ]);
      }
    }
    return Panel(gap: 12, children: children);
  }

  Future<void> _download(BuildContext context, String version) async {
    final l10n = AppLocalizations.of(context);
    try {
      await services.library.download(bookId, version);
      services.toasts.show(l10n.offlineSavedToast(bookName));
    } on ApiException catch (e) {
      services.toasts.show(e is NetworkError ? l10n.offlineDownloadOfflineRetry : e.message);
    }
  }

  Future<void> _remove(BuildContext context, String version) async {
    final l10n = AppLocalizations.of(context);
    await services.library.removeDownload(bookId, version);
    services.toasts.show(l10n.offlineRemovedToast(bookName));
  }
}
