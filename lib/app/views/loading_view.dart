import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The welcome sky with a small spinner, while a saved session is checked at launch.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      key: Key('loading-view'),
      backgroundColor: AppColors.welcomeSky,
      body: Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.card),
        ),
      ),
    );
  }
}
