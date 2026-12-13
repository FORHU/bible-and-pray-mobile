import 'package:material_ui/material_ui.dart';

import '../../app/services.dart';
import '../../app/theme/app_colors.dart';
import '../../features/auth/sheets/account_sheet.dart';
import '../../l10n/gen/app_localizations.dart';
import '../region/region_sheet.dart';
import 'layout.dart';

/// Avatar, centred title, and a country/language button that opens the global country &
/// language sheet.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Watch([services.session, services.region, services.locale], builder: _build);

  Widget _build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: AppLocalizations.of(context).topBarAccountSemantics,
          child: GestureDetector(
            key: const Key('top-bar-avatar'),
            behavior: HitTestBehavior.opaque,
            onTap: () => showAccountSheet(context),
            child: UserAvatar(initials: services.session.user.initials),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.ink),
          ),
        ),
        const SizedBox(width: 10),
        _RegionButton(onPressed: () => showRegionSheet(context)),
      ],
    );
  }
}

/// Replaces the old Points shortcut: the country flag, with the interface language's own code
/// badged on its corner — this is the one global setting that visibly governs every screen's
/// text, unlike the Bible's reading language, which only matters inside Bible screens. Opens the
/// country/language sheet; Points itself moved off the top bar entirely.
class _RegionButton extends StatelessWidget {
  const _RegionButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final region = services.region;
    // Always available: the interface-language store defaults to English synchronously, with no
    // "not yet loaded" gap, unlike the Bible edition (which waits on a network fetch).
    final code = services.locale.language.code.toUpperCase();
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.topBarRegionSemanticsWithCode(region.country.name, code),
      child: SizedBox(
        key: const Key('top-bar-region'),
        width: 40,
        height: 40,
        // The badge sits in the corner, partly outside the circle: it must not share the
        // circular Material's clip, or that clip cuts its text off.
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: AppColors.card,
              shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onPressed,
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Center(child: Text(region.country.flag, style: const TextStyle(fontSize: 18))),
                ),
              ),
            ),
            Positioned(
              bottom: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                decoration: BoxDecoration(
                  color: AppColors.espresso,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: AppColors.card, width: 1),
                ),
                child: Text(
                  code,
                  style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: AppColors.card),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD9B79B), Color(0xFF9C6B52)],
        ),
        border: Border.all(color: AppColors.card, width: 2),
        boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Text(
        initials,
        style: const TextStyle(color: AppColors.card, fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
  }
}
