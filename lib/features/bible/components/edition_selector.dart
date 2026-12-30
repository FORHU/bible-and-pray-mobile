import 'dart:async';

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/stack_navigation.dart';
import '../../../app/services.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/region/region_sheet.dart';

/// The translation on screen, as a pill that opens the list of translations. On a book's page and
/// on a chapter.
class EditionSelector extends StatelessWidget {
  const EditionSelector({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: '${l10n.bibleLanguageGroupLabel}: $label',
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onPressed,
          // The pill is small; the area around it takes the tap too.
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Pill(label, trailingIcon: LucideIcons.chevronDown),
            ),
          ),
        ),
      ),
    );
  }
}

/// Offers the translations, with [current] (the one on screen) checked, and switches the app to the
/// one picked. A screen whose address names a version would keep showing that one, so it gives
/// [reopenAt]: where to open again for the translation picked.
Future<void> chooseEdition(
  BuildContext context, {
  required String current,
  String Function(String version)? reopenAt,
}) async {
  final chosen = await showBibleEditionSheet(context, selected: current);
  if (chosen == null) return;
  unawaited(services.bible.setVersion(chosen));
  if (reopenAt != null && context.mounted) context.swapTop(reopenAt(chosen));
}
