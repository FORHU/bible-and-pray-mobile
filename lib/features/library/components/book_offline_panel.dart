import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../models/offline_book.dart';
import '../offline/voice_pack_storage.dart';
import '../stores/offline_voices_store.dart';

/// On a book's page: one free button that downloads the readers' voices of the book for offline
/// listening. The book's text downloads quietly with them, since a chapter opens offline only
/// from a saved copy. Nothing is bought.
///
/// What is on this device can always be removed, even when the translation's voices can no longer
/// be downloaded or the library cannot load (offline, or the server is down). A copy of the text
/// saved before voices could be downloaded still reads, and can be removed too.
class BookOfflinePanel extends StatelessWidget {
  const BookOfflinePanel({super.key, required this.bookId, required this.bookName});

  final String bookId;
  final String bookName;

  @override
  Widget build(BuildContext context) => Watch([services.library, services.bible, services.voices], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final library = services.library;
    final voices = services.voices;
    final version = services.bible.version;
    final saved = library.downloads.where((d) => d.bookId == bookId && d.version == version).firstOrNull;
    final textSaved = saved != null;
    final voicesSaved = voices.isDownloaded(bookId, version);
    final offered = voices.supported && services.bible.edition.offlineVoices;
    final complete = voicesSaved || (textSaved && !offered);
    final children = <Widget>[
      Row(
        children: [
          const Icon(Icons.headphones_rounded, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(l10n.offlineReadOffline, style: AppText.h3)),
          if (complete) StatusTag(l10n.tagDownloaded, positive: true),
        ],
      ),
    ];

    final textProgress = library.progressOf(bookId, version);
    final voicesProgress = voices.progressOf(bookId, version);
    if (library.error != null) {
      children.addAll([
        Text(l10n.offlineLibraryLoadFailed, style: AppText.small),
        AppButton(label: l10n.loadFailedRetry, small: true, variant: AppButtonVariant.white, onPressed: () => library.load(force: true)),
      ]);
      // What is on this device does not need the server: it still reads, and can be removed.
      if (textSaved || voicesSaved) children.addAll(_onDevice(context, l10n, version, saved, voicesSaved: voicesSaved));
    } else if (!library.isLoaded) {
      children.add(const LinearProgressIndicator(minHeight: 2));
    } else if (textProgress != null || voicesProgress != null) {
      children.addAll(_progress(l10n, version, textProgress: textProgress, voicesProgress: voicesProgress));
    } else if (complete) {
      children.addAll(_onDevice(context, l10n, version, saved, voicesSaved: voicesSaved));
    } else if (library.needsAccount) {
      children.add(Text(l10n.offlineSignInToDownload, style: AppText.small));
    } else if (!offered) {
      children.add(Text(l10n.offlineVoicesNotAvailable, style: AppText.small));
    } else {
      children.addAll([
        Text(l10n.offlineVoicesNote(bookName), style: AppText.small),
        _comfortable(
          AppButton(
            key: const Key('download-voices'),
            label: l10n.offlineVoicesDownload,
            icon: LucideIcons.download,
            expand: true,
            onPressed: () => _download(context, version),
          ),
        ),
        // Text saved earlier (or by a download that stopped) can still be removed.
        if (textSaved) _removeButton(context, l10n, version),
      ]);
    }
    return Panel(gap: 12, children: children);
  }

  List<Widget> _progress(AppLocalizations l10n, String version, {double? textProgress, VoiceDownloadProgress? voicesProgress}) {
    if (voicesProgress == null) {
      // The text comes first and is small, so it shows as getting the voices ready.
      return [
        ProgressBar(value: textProgress ?? 0),
        Text(l10n.offlineVoicesPreparing, key: const Key('voices-progress'), style: AppText.small),
      ];
    }
    return [
      ProgressBar(value: voicesProgress.fraction),
      Text(
        voicesProgress.total == 0 ? l10n.offlineVoicesPreparing : l10n.offlineVoicesDownloading(voicesProgress.done, voicesProgress.total),
        key: const Key('voices-progress'),
        style: AppText.small,
      ),
      _comfortable(
        AppButton(
          key: const Key('cancel-voices'),
          label: l10n.offlineVoicesCancel,
          small: true,
          variant: AppButtonVariant.white,
          onPressed: voicesProgress.cancelling ? null : () => services.voices.cancel(bookId, version),
        ),
      ),
    ];
  }

  List<Widget> _onDevice(
    BuildContext context,
    AppLocalizations l10n,
    String version,
    OfflineBookInfo? saved, {
    required bool voicesSaved,
  }) {
    final edition = services.bible.edition;
    final translation = saved?.shortName(l10n) ?? edition.shortName(l10n);
    // The voices' note names no translation, except a draft: that is always said.
    final voiced = saved?.isDraft ?? edition.isDraft ? '$bookName ($translation)' : bookName;
    return [
      Text(voicesSaved ? l10n.offlineVoicesOnDevice(voiced) : l10n.offlineOnDeviceNote(bookName, translation), style: AppText.small),
      _removeButton(context, l10n, version),
      FinePrint(l10n.offlineDownloadAgainNote, center: false),
    ];
  }

  Widget _removeButton(BuildContext context, AppLocalizations l10n, String version) => _comfortable(
    AppButton(
      key: const Key('remove-download'),
      label: l10n.offlineRemoveFromDevice,
      small: true,
      variant: AppButtonVariant.white,
      onPressed: () => _remove(context, version),
    ),
  );

  /// The download controls were reported as too small to see and to hit. A button's own padding
  /// leaves the pill about 34px tall when small and 45px when not, under the 48px a finger needs
  /// (Material's minimum touch target). This only raises that floor: the pill keeps its shape,
  /// colours and place in the card, and a button that is already tall enough is untouched.
  static Widget _comfortable(Widget button) =>
      ConstrainedBox(constraints: const BoxConstraints(minHeight: minTapTarget), child: button);

  static const minTapTarget = 48.0;

  /// Saves the book's text (when it is not on this device yet), then its voices.
  Future<void> _download(BuildContext context, String version) async {
    final l10n = AppLocalizations.of(context);
    final library = services.library;
    final voices = services.voices;
    try {
      if (!library.isDownloaded(bookId, version)) await library.download(bookId, version);
      final complete = await voices.download(bookId, version);
      final pack = voices.pack(bookId, version);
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
    } on Unauthorized {
      services.toasts.show(l10n.offlineSignInToDownload);
    } on ApiException catch (e) {
      services.toasts.show(e is NetworkError ? l10n.offlineDownloadOfflineRetry : e.message);
    }
  }

  /// Removes the book from this device: its voices and its text in this translation.
  Future<void> _remove(BuildContext context, String version) async {
    final l10n = AppLocalizations.of(context);
    await services.voices.remove(bookId, version);
    await services.library.removeDownload(bookId, version);
    services.toasts.show(l10n.offlineRemovedToast(bookName));
  }
}
