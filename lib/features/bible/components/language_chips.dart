import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/components/layout.dart';

/// One chip per language the API offers (English first, the default); when a language has more
/// than one translation, a second row picks it. The choice is remembered.
class LanguageChips extends StatelessWidget {
  const LanguageChips({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final bible = services.bible;
    final translations = bible.editionsIn(bible.language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ChipRow(
          labels: bible.languages,
          selected: bible.language,
          keyPrefix: 'language',
          onTap: (language) => bible.setLanguage(language),
        ),
        if (translations.length > 1) ...[
          const SizedBox(height: 8),
          _ChipRow(
            labels: [for (final e in translations) e.translation],
            selected: bible.edition.translation,
            keyPrefix: 'translation',
            small: true,
            onTap: (abbr) => bible.setVersion(translations.firstWhere((e) => e.translation == abbr).id),
          ),
        ],
      ],
    );
  }
}

class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.labels, required this.selected, required this.keyPrefix, required this.onTap, this.small = false});

  final List<String> labels;
  final String selected;
  final String keyPrefix;
  final ValueChanged<String> onTap;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: small ? 32 : 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final label = labels[i];
          final on = label == selected;
          return Semantics(
            selected: on,
            button: true,
            child: Material(
              key: Key('$keyPrefix-$label'),
              color: on ? AppColors.espresso : AppColors.card,
              shape: StadiumBorder(side: BorderSide(color: on ? AppColors.espresso : AppColors.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: on ? null : () => onTap(label),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: small ? 12 : 15, vertical: small ? 6 : 8),
                  child: Text(
                    label,
                    style: TextStyle(fontSize: small ? 12 : 13, fontWeight: FontWeight.w500, color: on ? AppColors.card : AppColors.muted),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
