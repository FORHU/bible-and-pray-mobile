import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/services.dart';
import '../../app/theme/app_colors.dart';
import '../../features/auth/sheets/account_sheet.dart';
import 'basics.dart';
import 'layout.dart';

/// Avatar, centred title, and a coin button that opens Points.
class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Watch([services.session, services.points], builder: _build);

  Widget _build(BuildContext context) {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Your account',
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
        CircleIconButton(
          icon: LucideIcons.circleDollarSign,
          semanticLabel: 'Points: ${formatCount(services.points.balance)}',
          onPressed: () => context.go('/points'),
        ),
      ],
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
