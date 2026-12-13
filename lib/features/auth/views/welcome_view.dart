import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/landscape.dart';
import '../components/brand_logos.dart';
import '../sheets/auth_sheet.dart';

/// Sign-up over a lake at dawn. Email accounts are real; social sign-in is demo-only until OAuth
/// is supported.
class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.welcomeSky,
      body: Stack(
        children: [
          const Positioned.fill(child: Landscape(scene: Scene.lake, seed: 21)),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 50),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    l10n.welcomeTitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 44,
                      height: 1,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1.5,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.welcomeSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.ink.withValues(alpha: .75),
                  ),
                ),
                const Spacer(),
                const _AuthCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthCard extends StatelessWidget {
  const _AuthCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    void socialSignIn() {
      if (services.isMockMode) {
        services.session.signInAsExample();
      } else {
        services.toasts.show(l10n.welcomeSocialUnavailable);
      }
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 22),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 50,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppButton(
            label: l10n.welcomeCreateAccount,
            expand: true,
            onPressed: () => showAuthSheet(context, AuthMode.create),
          ),
          const SizedBox(height: 6),
          AppButton(
            label: l10n.welcomeHaveAccount,
            variant: AppButtonVariant.plain,
            expand: true,
            onPressed: () => showAuthSheet(context, AuthMode.signIn),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(0, 14, 0, 12),
            padding: const EdgeInsets.only(top: 14),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.line)),
            ),
            child: Text(
              l10n.welcomeSignUpWith,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _SocialButton(
                svg: BrandLogos.apple,
                label: l10n.welcomeContinueWithApple,
                onTap: socialSignIn,
              ),
              const SizedBox(width: 16),
              _SocialButton(
                svg: BrandLogos.google,
                label: l10n.welcomeContinueWithGoogle,
                onTap: socialSignIn,
              ),
              const SizedBox(width: 16),
              _SocialButton(
                svg: BrandLogos.facebook,
                label: l10n.welcomeContinueWithFacebook,
                onTap: socialSignIn,
                size: 22,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.svg,
    required this.label,
    required this.onTap,
    this.size = 20,
  });

  final String svg;
  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: AppColors.card,
        shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 46,
            height: 46,
            child: Center(
              child: SvgPicture.string(
                svg,
                width: size,
                height: size,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
