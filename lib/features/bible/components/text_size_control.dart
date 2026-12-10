import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/layout.dart';
import '../stores/bible_store.dart';

/// Three "A"s in growing sizes that set the Bible text size: small, medium, large.
class TextSizeControl extends StatelessWidget {
  const TextSizeControl({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final size in TextSize.values)
            Semantics(
              button: true,
              selected: bible.textSize == size,
              label: l10n.textSizeSemantics(_label(l10n, size)),
              excludeSemantics: true,
              child: Material(
                key: Key('text-size-${size.name}'),
                color: bible.textSize == size ? AppColors.espresso : Colors.transparent,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => bible.setTextSize(size),
                  child: SizedBox(
                    width: 38,
                    height: 34,
                    child: Center(
                      child: Text(
                        'A',
                        style: TextStyle(
                          fontFamily: AppFonts.word,
                          fontSize: size.button,
                          fontWeight: FontWeight.w500,
                          height: 1,
                          color: bible.textSize == size ? AppColors.card : AppColors.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  static String _label(AppLocalizations l10n, TextSize size) => switch (size) {
    TextSize.small => l10n.textSizeSmall,
    TextSize.medium => l10n.textSizeMedium,
    TextSize.large => l10n.textSizeLarge,
  };
}
