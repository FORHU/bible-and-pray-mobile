import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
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
    final library = services.library;
    final version = services.bible.version;
    final translation = services.bible.edition.translation;
    final children = <Widget>[
      Row(
        children: [
          const Icon(LucideIcons.download, size: 18),
          const SizedBox(width: 8),
          const Expanded(child: Text('Read offline', style: AppText.h3)),
          if (library.isDownloaded(bookId, version)) const StatusTag('Downloaded', positive: true) else if (library.owns(bookId)) const StatusTag('Owned', positive: true),
        ],
      ),
    ];

    if (library.error != null) {
      children.addAll([
        const Text('Your library could not load.', style: AppText.small),
        AppButton(label: 'Try again', small: true, variant: AppButtonVariant.white, onPressed: () => library.load(force: true)),
      ]);
    } else if (!library.isLoaded) {
      children.add(const LinearProgressIndicator(minHeight: 2));
    } else if (library.needsAccount) {
      children.add(const Text('Sign in with your email account to buy books and read them offline.', style: AppText.small));
    } else if (library.progressOf(bookId, version) case final progress?) {
      children.addAll([
        ProgressBar(value: progress),
        Text('Downloading $bookName ($translation)… ${(progress * 100).round()}%', key: const Key('download-progress'), style: AppText.small),
      ]);
    } else if (library.owns(bookId)) {
      if (library.isDownloaded(bookId, version)) {
        children.addAll([
          Text('$bookName ($translation) is on this device and reads without internet.', style: AppText.small),
          AppButton(
            key: const Key('remove-download'),
            label: 'Remove from this device',
            small: true,
            variant: AppButtonVariant.white,
            onPressed: () => _remove(version),
          ),
          const FinePrint('You keep the book: download it again any time, free.', center: false),
        ]);
      } else {
        children.addAll([
          const Text('You own this book. Download it in any translation, as often as you like, without paying again.', style: AppText.small),
          AppButton(key: const Key('download-book'), label: 'Download $translation', icon: LucideIcons.download, expand: true, onPressed: () => _download(version)),
        ]);
      }
    } else {
      final book = library.book(bookId);
      if (book == null || !book.forSale) {
        children.add(const Text('This book is not available for download yet.', style: AppText.small));
      } else {
        children.addAll([
          Text('Buy $bookName once to read it offline in every translation. Downloading again is always free.', style: AppText.small),
          AppButton(
            key: const Key('buy-book'),
            label: book.pendingPurchaseId == null ? 'Buy for ${book.priceLabel}' : 'Finish buying · ${book.priceLabel}',
            expand: true,
            onPressed: () => showPurchaseSheet(context, bookId: bookId, bookName: bookName),
          ),
        ]);
      }
    }
    return Panel(gap: 12, children: children);
  }

  Future<void> _download(String version) async {
    try {
      await services.library.download(bookId, version);
      services.toasts.show('$bookName saved for offline reading');
    } on ApiException catch (e) {
      services.toasts.show(e is NetworkError ? 'You are offline. Try the download again when you are connected.' : e.message);
    }
  }

  Future<void> _remove(String version) async {
    await services.library.removeDownload(bookId, version);
    services.toasts.show('$bookName removed from this device. You still own it.');
  }
}
