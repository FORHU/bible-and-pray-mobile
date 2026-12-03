import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/photo_card.dart';
import '../../../shared/components/top_bar.dart';
import '../../bible/components/book_row.dart';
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
      builder: (context) {
        final points = services.points;
        return TabScreen(
          children: [
            const TopBar(title: 'Points'),
            PhotoCard(
              scene: Scene.olive,
              seed: 4,
              height: 170,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const PillRow(
                    left: Pill('Your balance'),
                    right: Pill('${PointsStore.pointsPerDollar} pts = \$1', light: true),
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
                        'Points stay inside the app',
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
                const Text('Add points', style: AppText.h2),
                Row(
                  children: gapped(
                    [for (final pack in points.packs) Expanded(child: _PackButton(pack: pack))],
                    10,
                    axis: Axis.horizontal,
                  ),
                ),
                const FinePrint(
                  'Demo only: tapping a pack adds points without charging anything. '
                  'The real app would use App Store / Google Play in-app purchase.',
                  center: false,
                ),
              ], 12),
            ),
            const _OfflineBooks(),
            Panel(
              children: [
                const Text('Activity', style: AppText.h2),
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
          services.toasts.show('+${formatCount(pack.points)} points (demo)');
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
              const Text('points', style: TextStyle(fontSize: 11.5, color: AppColors.muted)),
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

/// The books you bought to read offline, and whether each is on this device.
class _OfflineBooks extends StatelessWidget {
  const _OfflineBooks();

  @override
  Widget build(BuildContext context) {
    final library = services.library;
    final bible = services.bible;
    final owned = [for (final b in bible.books) if (library.owns(b.id)) b];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: gapped([
        SectionHeader('Your offline books', trailing: Text('${owned.length} owned', style: AppText.small)),
        if (library.needsAccount)
          const FinePrint('Sign in with your email account to buy books and read them offline.', center: false)
        else if (owned.isEmpty)
          const FinePrint('Buy a book from its page in the Bible tab to read it without internet.', center: false)
        else
          for (final book in owned)
            BookRow(
              key: Key('owned-${book.id}'),
              book: book,
              detail: '${book.chapters} chapters · ${bible.edition.translation}',
              showProgress: false,
              trailing: library.isDownloaded(book.id, bible.version)
                  ? const StatusTag('Downloaded', positive: true)
                  : const Icon(LucideIcons.download, size: 18, color: AppColors.ink),
              onTap: () => context.go('/bible/${book.id}'),
            ),
        const FinePrint('Bought once, yours on every device. Downloading again is always free.', center: false),
      ], 10),
    );
  }
}
