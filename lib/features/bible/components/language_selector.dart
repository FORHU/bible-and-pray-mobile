import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/components/layout.dart';

/// Selects a Bible language and, when available, a translation within it.
class LanguageSelector extends StatelessWidget {
  const LanguageSelector({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final bible = services.bible;
    final translations = bible.editionsIn(bible.language);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: 'Bible language',
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.line),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              key: const Key('bible-language-dropdown'),
              value: bible.language,
              isExpanded: true,
              menuMaxHeight: 360,
              dropdownColor: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              items: [
                for (final language in bible.languages)
                  DropdownMenuItem(value: language, child: Text(language, overflow: TextOverflow.ellipsis)),
              ],
              onChanged: (language) {
                if (language != null) bible.setLanguage(language);
              },
            ),
          ),
        ),
        if (translations.length > 1) ...[
          const SizedBox(height: 8),
          _TranslationRow(
            labels: [for (final e in translations) e.translation],
            selected: bible.edition.translation,
            onTap: (abbr) => bible.setVersion(translations.firstWhere((e) => e.translation == abbr).id),
          ),
        ],
      ],
    );
  }
}

class _TranslationRow extends StatelessWidget {
  const _TranslationRow({required this.labels, required this.selected, required this.onTap});

  final List<String> labels;
  final String selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final label = labels[i];
          final on = label == selected;
          return Semantics(
            selected: on,
            button: true,
            child: Material(
              key: Key('translation-$label'),
              color: on ? AppColors.espresso : AppColors.card,
              shape: StadiumBorder(side: BorderSide(color: on ? AppColors.espresso : AppColors.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: on ? null : () => onTap(label),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Text(
                    label,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: on ? AppColors.card : AppColors.muted),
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
