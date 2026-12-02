import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/sheet.dart';
import '../../../shared/components/top_bar.dart';

Future<void> showAccountSheet(BuildContext context) => showAppSheet<void>(context, (_) => const AccountSheet());

/// Who is signed in, and the way out.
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
    await services.session.signOut();
    if (mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final session = services.session;
    final user = session.user;
    return SheetBody(
      children: [
        const SheetHeader(kicker: 'Your account'),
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
                  Text(session.account?.email ?? 'Example account', style: AppText.muted),
                ],
              ),
            ),
          ],
        ),
        AppButton(
          key: const Key('account-sign-out'),
          label: _busy ? 'Signing out…' : 'Sign out',
          variant: AppButtonVariant.white,
          expand: true,
          onPressed: _busy ? null : _signOut,
        ),
      ],
    );
  }
}
