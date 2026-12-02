import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/components/layout.dart';

/// One chip per language. Each has its own Bible, rounds and counter.
class LanguageChips extends StatelessWidget {
  const LanguageChips({super.key});

  @override
  Widget build(BuildContext context) => Watch([services.bible], builder: _build);

  Widget _build(BuildContext context) {
    final bible = services.bible;
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        itemCount: bible.editions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final language = bible.editions[i].language;
          final on = language == bible.language;
          return Semantics(
            selected: on,
            child: Material(
              color: on ? AppColors.espresso : AppColors.card,
              shape: StadiumBorder(side: BorderSide(color: on ? AppColors.espresso : AppColors.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  bible.setLanguage(language);
                  if (language != 'English') {
                    services.toasts.show('$language: its own Bible, rounds and counter');
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                  child: Text(
                    language,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: on ? AppColors.card : AppColors.muted,
                    ),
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
