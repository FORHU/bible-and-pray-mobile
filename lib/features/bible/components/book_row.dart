import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/photo_card.dart';
import '../models/book.dart';

/// A book as a card: cover, name, a detail line, something on the right, and optionally how far you
/// have read it.
class BookRow extends StatelessWidget {
  const BookRow({
    super.key,
    required this.book,
    required this.detail,
    required this.trailing,
    this.showProgress = true,
    this.onTap,
  });

  final Book book;
  final String detail;
  final Widget trailing;
  final bool showProgress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
          child: Row(
            children: [
              PhotoCard(
                scene: book.artwork,
                seed: book.artworkSeed,
                width: 64,
                height: 64,
                radius: 14,
                shade: false,
                padding: EdgeInsets.zero,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(book.name, style: AppText.h3),
                              Text(detail, style: AppText.small.copyWith(fontFeatures: AppText.tabular)),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        trailing,
                      ],
                    ),
                    if (showProgress) ...[
                      const SizedBox(height: 8),
                      ProgressBar(value: book.percentRead / 100),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
