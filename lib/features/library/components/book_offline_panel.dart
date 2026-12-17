import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../offline/voice_pack_storage.dart';
import '../sheets/purchase_sheet.dart';

/// On a book's page: buy it for offline reading, or (once you own it) download it, see the
/// download progress, and remove the copy from this device. Downloads are always free.
///
/// When the translation allows it, the readers' voices download too, as a separate step: they
/// are larger than the text. A book on this device can always be removed, even when the library
/// cannot load (offline, or the server is down).
class BookOfflinePanel extends StatelessWidget {
  const BookOfflinePanel({super.key, required this.bookId, required this.bookName});

  final String bookId;
  final String bookName;

  @override
  Widget build(BuildContext context) => Watch([services.library, services.bible, services.voices], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final library = services.library;
    final version = services.bible.version;
    final translation = services.bible.edition.translation;
    final onDevice = library.isDownloaded(bookId, version);
    final children = <Widget>[
      Row(
        children: [
          const Icon(LucideIcons.download, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.offlineReadOffline, style: AppText.h3)),
          if (onDevice)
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
      // What is on this device does not need the server: it still reads, and can be removed.
      if (onDevice) children.addAll(_onDevice(context, l10n, version, translation));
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
      if (onDevice) {
        children.addAll(_onDevice(context, l10n, version, translation));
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

    final voices = _voices(context, l10n, version);
    if (voices.isNotEmpty) {
      children.addAll([const Divider(height: 8), ...voices]);
    }
    return Panel(gap: 12, children: children);
  }

  List<Widget> _onDevice(BuildContext context, AppLocalizations l10n, String version, String translation) => [
    Text(l10n.offlineOnDeviceNote(bookName, translation), style: AppText.small),
    AppButton(
      key: const Key('remove-download'),
      label: l10n.offlineRemoveFromDevice,
      small: true,
      variant: AppButtonVariant.white,
      onPressed: () => _remove(context, version),
    ),
    FinePrint(l10n.offlineKeepForeverNote, center: false),
  ];

  /// The voices part: shown when the translation's voices can be downloaded and you own the
  /// book, or when its voices are already on this device (so they can always be removed).
  List<Widget> _voices(BuildContext context, AppLocalizations l10n, String version) {
    final voices = services.voices;
    final library = services.library;
    if (!voices.supported) return const [];
    final saved = voices.isDownloaded(bookId, version);
    final progress = voices.progressOf(bookId, version);
    final offered = services.bible.edition.offlineVoices && library.isLoaded && library.owns(bookId);
    if (!saved && progress == null && !offered) return const [];

    final header = Row(
      children: [
        const Icon(Icons.headphones_rounded, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(l10n.offlineVoicesTitle, style: AppText.h3)),
        if (saved) StatusTag(l10n.tagDownloaded, positive: true),
      ],
    );
    if (progress != null) {
      return [
        header,
        ProgressBar(value: progress.fraction),
        Text(
          progress.total == 0 ? l10n.offlineVoicesPreparing : l10n.offlineVoicesDownloading(progress.done, progress.total),
          key: const Key('voices-progress'),
          style: AppText.small,
        ),
        AppButton(
          key: const Key('cancel-voices'),
          label: l10n.offlineVoicesCancel,
          small: true,
          variant: AppButtonVariant.white,
          onPressed: progress.cancelling ? null : () => voices.cancel(bookId, version),
        ),
      ];
    }
    if (saved) {
      return [
        header,
        Text(l10n.offlineVoicesOnDevice(bookName), style: AppText.small),
        AppButton(
          key: const Key('remove-voices'),
          label: l10n.offlineVoicesRemove,
          small: true,
          variant: AppButtonVariant.white,
          onPressed: () => _removeVoices(context, version),
        ),
      ];
    }
    return [
      header,
      Text(l10n.offlineVoicesNote(bookName), style: AppText.small),
      AppButton(
        key: const Key('download-voices'),
        label: l10n.offlineVoicesDownload,
        icon: LucideIcons.download,
        expand: true,
        onPressed: () => _downloadVoices(context, version),
      ),
    ];
  }

  Future<void> _download(BuildContext context, String version) async {
    final l10n = AppLocalizations.of(context);
    try {
      await services.library.download(bookId, version);
      services.toasts.show(l10n.offlineSavedToast(bookName));
    } on OfflineStorageFull {
      services.toasts.show(l10n.offlineStorageFull);
    } on ApiException catch (e) {
      services.toasts.show(e is NetworkError ? l10n.offlineDownloadOfflineRetry : e.message);
    }
  }

  /// Removes the book from this device, its voices in this translation included.
  Future<void> _remove(BuildContext context, String version) async {
    final l10n = AppLocalizations.of(context);
    await services.library.removeDownload(bookId, version);
    await services.voices.remove(bookId, version);
    services.toasts.show(l10n.offlineRemovedToast(bookName));
  }

  Future<void> _downloadVoices(BuildContext context, String version) async {
    final l10n = AppLocalizations.of(context);
    try {
      final complete = await services.voices.download(bookId, version);
      final pack = services.voices.pack(bookId, version);
      if (complete && pack != null && pack.files.isEmpty) {
        services.toasts.show(l10n.offlineVoicesNoneYet);
      } else if (complete) {
        services.toasts.show(l10n.offlineVoicesSavedToast(bookName));
      } else {
        services.toasts.show(l10n.offlineVoicesStoppedToast);
      }
    } on OfflineStorageFull {
      services.toasts.show(l10n.offlineStorageFull);
    } on VoiceFileMismatch {
      services.toasts.show(l10n.offlineDownloadOfflineRetry);
    } on ApiException catch (e) {
      services.toasts.show(e is NetworkError ? l10n.offlineDownloadOfflineRetry : e.message);
    }
  }

  Future<void> _removeVoices(BuildContext context, String version) async {
    final l10n = AppLocalizations.of(context);
    await services.voices.remove(bookId, version);
    services.toasts.show(l10n.offlineVoicesRemovedToast(bookName));
  }
}
