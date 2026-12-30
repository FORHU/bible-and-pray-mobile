import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../../shared/components/top_bar.dart';
import '../../bible/components/book_row.dart';
import '../../library/components/offline_tab_notice.dart';
import '../models/points.dart';
import '../stores/points_store.dart';

/// Balance, point packs (demo purchase), your offline books, and activity.
class PointsView extends StatelessWidget {
  const PointsView({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreGate(
      stores: [services.points, services.bible],
      alsoListenTo: [services.library],
      offline: (context, retry) => OfflineTabNotice(onRetry: retry),
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final points = services.points;
        return TabScreen(
          children: [
            TopBar(title: l10n.navPoints),
            PhotoCard(
              scene: Scene.olive,
              seed: 4,
              height: 170,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PillRow(
                    left: Pill(l10n.pointsBalancePill),
                    right: Pill(l10n.pointsPerDollarPill(PointsStore.pointsPerDollar), light: true),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatCount(points.balance),
                        style: AppText.bigNumber.copyWith(fontSize: 46, color: AppColors.card),
                      ),
                      Text(
                        l10n.pointsStayInsideAppNote,
                        style: TextStyle(fontSize: 13, color: AppColors.card.withValues(alpha: .9)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                Text(l10n.pointsAddPointsTitle, style: AppText.h2),
                Row(
                  children: gapped(
                    [for (final pack in points.packs) Expanded(child: _PackButton(pack: pack))],
                    10,
                    axis: Axis.horizontal,
                  ),
                ),
                FinePrint(l10n.pointsDemoPackNote, center: false),
              ], 12),
            ),
            const _OfflineBooks(),
            Panel(
              children: [
                Text(l10n.pointsActivityTitle, style: AppText.h2),
                Column(
                  children: [
                    for (var i = 0; i < points.activity.length; i++)
                      _ActivityRow(entry: points.activity[i], last: i == points.activity.length - 1),
                  ],
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _PackButton extends StatelessWidget {
  const _PackButton({required this.pack});

  final PointPack pack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      key: Key('pack-${pack.points}'),
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await services.points.buy(pack);
          services.toasts.show(l10n.pointsPackPurchaseToast(formatCount(pack.points)));
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          child: Column(
            children: [
              Text(
                formatCount(pack.points),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -.4,
                  fontFeatures: AppText.tabular,
                ),
              ),
              Text(l10n.pointsSuffix, style: const TextStyle(fontSize: 11.5, color: AppColors.muted)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppColors.soft, borderRadius: BorderRadius.circular(999)),
                child: Text(pack.priceLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.entry, required this.last});

  final Activity entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final positive = entry.amount > 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title),
                Text(entry.subtitle, style: AppText.small),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${positive ? '+' : ''}${formatCount(entry.amount)}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: positive ? AppColors.good : AppColors.ink,
              fontFeatures: AppText.tabular,
            ),
          ),
        ],
      ),
    );
  }
}

/// The books whose voices (with their text) are on this device, in any translation.
class _OfflineBooks extends StatelessWidget {
  const _OfflineBooks();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final library = services.library;
    final bible = services.bible;
    final saved = [for (final b in bible.books) if (library.downloads.any((d) => d.bookId == b.id)) b];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        SectionHeader(l10n.pointsOfflineBooksHeader, trailing: Text(l10n.pointsDownloadedCountSuffix(saved.length), style: AppText.small)),
        if (saved.isEmpty)
          FinePrint(library.needsAccount ? l10n.pointsSignInForOfflineNote : l10n.pointsNoOfflineBooksNote, center: false)
        else
          for (final book in saved)
            BookRow(
              key: Key('offline-${book.id}'),
              book: book,
              // The translations on this device, which may not be the chosen one.
              detail: l10n.pointsBookDetailLabel(
                book.chapters,
                [for (final d in library.downloads) if (d.bookId == book.id) d.shortName(l10n)].join(', '),
              ),
              showProgress: false,
              trailing: library.isDownloaded(book.id, bible.version)
                  ? StatusTag(l10n.tagDownloaded, positive: true)
                  : const Icon(LucideIcons.download, size: 18, color: AppColors.ink),
              onTap: () => context.push('/bible/${book.id}'),
            ),
      ], 10),
    );
  }
}
