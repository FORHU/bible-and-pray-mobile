import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_diagnostics.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/sheet.dart';
import '../../../shared/components/top_bar.dart';
import '../../notifications/components/notification_settings_section.dart';
import 'api_diagnostics_screen.dart';
import 'edit_profile_sheet.dart';

Future<void> showAccountSheet(BuildContext context) =>
    showAppSheet<void>(context, (_) => const AccountSheet());

/// Who is signed in, notification choices, and the way out.
class AccountSheet extends StatefulWidget {
  const AccountSheet({super.key});

  @override
  State<AccountSheet> createState() => _AccountSheetState();
}

class _AccountSheetState extends State<AccountSheet> {
  bool _busy = false;

  Future<void> _signOut() async {
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    await services.signOut();
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) =>
      Watch([services.session], builder: _build);

  /// Rebuilds when the session changes, so saving a profile edit in the sheet pushed on top of
  /// this one shows up here the moment it pops back to this one.
  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = services.session;
    final user = session.user;
    final profileLine = [
      user.place,
      user.church,
    ].where((part) => part.isNotEmpty).join(' · ');
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.accountKicker),
        Row(
          children: [
            UserAvatar(initials: user.initials),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: AppText.h3),
                  const SizedBox(height: 2),
                  Text(
                    session.account?.email ?? l10n.accountExampleAccountLabel,
                    style: AppText.muted,
                  ),
                  if (profileLine.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(profileLine, style: AppText.small),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (!session.isExample)
          AppButton(
            key: const Key('account-edit-profile'),
            label: l10n.accountEditProfileButton,
            variant: AppButtonVariant.white,
            expand: true,
            onPressed: () => showEditProfileSheet(context),
          ),
        if (services.notifications.offered) const NotificationSettingsSection(),
        AppButton(
          key: const Key('account-sign-out'),
          label: _busy ? l10n.accountSigningOutEllipsis : l10n.accountSignOutButton,
          variant: AppButtonVariant.white,
          expand: true,
          onPressed: _busy ? null : _signOut,
        ),
        ApiDiagnosticsAction(
          enabled: kApiDiagnosticsEnabled,
          onPressed: () => Navigator.of(context, rootNavigator: true).push(
            MaterialPageRoute<void>(
              builder: (_) => const ApiDiagnosticsScreen(),
            ),
          ),
        ),
      ],
    );
  }
}
