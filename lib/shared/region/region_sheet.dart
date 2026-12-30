import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/services.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../components/app_button.dart';
import '../components/layout.dart';
import '../components/sheet.dart';
import '../locale/app_locale.dart';
import 'region.dart';

/// The global country/language sheet opened from the top bar: three independent choices, a
/// country (this app's own preference, not the profile's), a Bible language, and the interface
/// language. All three collapse to one field that opens its own picker, the same pattern whether
/// the list behind it has ~196 countries or five interface languages.
Future<void> showRegionSheet(BuildContext context) {
  return showAppSheet<void>(context, (context) => const _RegionSheet());
}

/// Every translation of every Bible language: from the region sheet, and from screens that switch it
/// in place (a book's page, a chapter).
/// [selected] is the version on screen. Returns the version picked, or null when closed without
/// one; the caller hands it to `BibleStore.setVersion`.
Future<String?> showBibleEditionSheet(BuildContext context, {required String selected}) {
  return showAppSheet<String>(context, (context) => _BibleEditionPickerSheet(selected: selected));
}

class _RegionSheet extends StatelessWidget {
  const _RegionSheet();

  @override
  Widget build(BuildContext context) =>
      Watch([services.region, services.bible, services.locale], builder: _build);

  Future<void> _chooseEdition(BuildContext context) async {
    final bible = services.bible;
    final chosen = await showBibleEditionSheet(context, selected: bible.version);
    if (chosen != null) await bible.setVersion(chosen);
  }

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final region = services.region;
    final bible = services.bible;
    final locale = services.locale;
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.regionSheetKicker, title: l10n.regionSheetTitle),
        _OptionGroup(
          label: l10n.countryGroupLabel,
          children: [
            _DropdownField(
              key: const Key('region-country-field'),
              leading: _FlagBadge(region.country.flag),
              label: region.country.name,
              onTap: () => showAppSheet<void>(context, (_) => const _CountryPickerSheet()),
            ),
          ],
        ),
        if (bible.isLoaded && bible.languages.isNotEmpty)
          _OptionGroup(
            label: l10n.bibleLanguageGroupLabel,
            children: [
              _DropdownField(
                key: const Key('region-bible-language-field'),
                label: bible.language,
                sublabel: l10n.bibleSublabel(bible.edition.shortName(l10n)),
                onTap: () => _chooseEdition(context),
              ),
            ],
          ),
        Text(l10n.regionNote, style: AppText.small),
        _OptionGroup(
          label: l10n.interfaceLanguageGroupLabel,
          children: [
            _DropdownField(
              key: const Key('region-interface-language-field'),
              label: locale.language.nativeName,
              onTap: () =>
                  showAppSheet<void>(context, (_) => const _InterfaceLanguagePickerSheet()),
            ),
          ],
        ),
        Text(l10n.interfaceLanguageNote, style: AppText.small),
        AppButton(label: l10n.doneButton, expand: true, onPressed: () => Navigator.of(context).pop()),
      ],
    );
  }
}

/// All ~196 countries, searchable: opened from the collapsed country field rather than listed
/// inline, since that many rows cannot fit a settings sheet directly.
class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet();

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final region = services.region;
    final query = _search.text.trim().toLowerCase();
    final results = query.isEmpty
        ? kRegions
        : kRegions.where((r) => r.name.toLowerCase().contains(query)).toList();
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.regionSheetKicker, title: l10n.countryGroupLabel),
        TextField(
          key: const Key('country-picker-search'),
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: l10n.countrySearchHint,
            prefixIcon: const Icon(LucideIcons.search, size: 18),
            filled: true,
            fillColor: AppColors.card,
            contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.line)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.line)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: const BorderSide(color: AppColors.espresso)),
          ),
        ),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l10n.countrySearchEmpty, style: AppText.small, textAlign: TextAlign.center),
          )
        else
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .5),
            child: ListView.separated(
              key: const Key('country-picker-list'),
              shrinkWrap: true,
              itemCount: results.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final r = results[i];
                return _OptionRow(
                  key: Key('region-${r.code}'),
                  leading: _FlagBadge(r.flag),
                  label: r.name,
                  selected: r.code == region.country.code,
                  onTap: () {
                    region.setCountry(r);
                    Navigator.of(context).pop();
                  },
                );
              },
            ),
          ),
      ],
    );
  }
}

/// Every translation, grouped by language: a language with several (Korean's KRV and OAT) offers
/// each of them.
class _BibleEditionPickerSheet extends StatelessWidget {
  const _BibleEditionPickerSheet({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bible = services.bible;
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.regionSheetKicker, title: l10n.bibleLanguageGroupLabel),
        for (final language in bible.languages)
          for (final edition in bible.editionsIn(language))
            _OptionRow(
              key: Key('edition-${edition.id}'),
              label: edition.label(l10n),
              sublabel: edition.name,
              selected: edition.id == selected,
              onTap: () => Navigator.of(context).pop(edition.id),
            ),
      ],
    );
  }
}

/// All five interface languages, picked from the collapsed interface-language field.
class _InterfaceLanguagePickerSheet extends StatelessWidget {
  const _InterfaceLanguagePickerSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = services.locale;
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.regionSheetKicker, title: l10n.interfaceLanguageGroupLabel),
        for (final value in AppLocale.values)
          _OptionRow(
            key: Key('interface-lang-${value.code}'),
            label: value.nativeName,
            selected: value == locale.language,
            onTap: () {
              locale.setLanguage(value);
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }
}

class _OptionGroup extends StatelessWidget {
  const _OptionGroup({required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: gapped([
        Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.ink)),
        ...gapped(children, 8),
      ], 8),
    );
  }
}

/// A circular badge clipping a flag glyph to a disc, matching the screenshot's rounded country
/// icon rather than a plain (roughly rectangular) emoji glyph.
class _FlagBadge extends StatelessWidget {
  const _FlagBadge(this.flag);

  final String flag;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        color: AppColors.bg,
        child: Text(flag, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}

/// The collapsed field shown in [_RegionSheet] for a choice with too many options to list inline:
/// the current value, with a chevron, opening a picker sheet on tap. Visually a sibling of
/// [_OptionRow] (same card, border and radius) but never itself "selected": it always shows
/// whichever one value is current.
class _DropdownField extends StatelessWidget {
  const _DropdownField({super.key, this.leading, required this.label, this.sublabel, required this.onTap});

  final Widget? leading;
  final String label;
  final String? sublabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.line),
          ),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.ink)),
                    if (sublabel != null) Text(sublabel!, style: AppText.small),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronDown, size: 18, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// A full-width settings row: an espresso border and a checkmark when selected, matching the
/// artifact's `.reasons` list (not a pill chip). Used inside the country/Bible-language pickers,
/// and for the still-inline interface-language list.
class _OptionRow extends StatelessWidget {
  const _OptionRow({super.key, this.leading, required this.label, this.sublabel, required this.selected, required this.onTap});

  final Widget? leading;
  final String label;
  final String? sublabel;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: selected ? null : onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? AppColors.espresso : AppColors.line, width: selected ? 1.5 : 1),
            ),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.ink)),
                      if (sublabel != null) Text(sublabel!, style: AppText.small),
                    ],
                  ),
                ),
                if (selected) const Icon(LucideIcons.check, size: 18, color: AppColors.espresso),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
