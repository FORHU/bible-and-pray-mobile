import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Shown while the saved session is checked at launch.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: const Key('loading-view'),
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          FractionallySizedBox(
            widthFactor: 0.8,
            heightFactor: 0.65,
            child: Center(
              child: Image.asset(
                'assets/branding/splash_logo.png',
                width: 192,
                height: 192,
                fit: BoxFit.contain,
                semanticLabel: 'Bible&Prayer',
              ),
            ),
          ),
          const SafeArea(
            child: Align(
              alignment: Alignment(0, 0.88),
              child: SizedBox.square(
                dimension: 28,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.ink),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
