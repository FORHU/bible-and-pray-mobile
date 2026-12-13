import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../services.dart';
import '../theme/app_colors.dart';

/// The dark bar above the tabs while something plays: what, who, "2 of 14", and stop.
class NowPlayingBar extends StatelessWidget {
  const NowPlayingBar({super.key});

  @override
  Widget build(BuildContext context) {
    final player = services.player;
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final now = player.current;
        if (now == null) return const SizedBox.shrink();
        final position = now.count > 1 ? l10n.nowPlayingPositionSuffix(now.index + 1, now.count) : '';
        return Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(
            color: AppColors.espresso,
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [BoxShadow(color: Color(0x592B2421), blurRadius: 30, offset: Offset(0, 12))],
          ),
          child: Row(
            children: [
              if (player.isLoading(now.item.key))
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.card),
                )
              else if (player.hasError(now.item.key))
                const Icon(Icons.error_outline_rounded, size: 22, color: AppColors.card)
              else
                const _Equalizer(),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      now.item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AppColors.card, fontSize: 14, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      player.hasError(now.item.key)
                          ? l10n.nowPlayingErrorSubtitle
                          : player.isLoading(now.item.key)
                          ? l10n.nowPlayingLoadingSubtitle
                          : '${now.item.subtitle}$position',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xBFFFFFFF), fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                button: true,
                label: l10n.nowPlayingStopSemantics,
                child: Material(
                  color: const Color(0x24FFFFFF),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: player.stop,
                    child: const SizedBox(
                      width: 40,
                      height: 40,
                      child: Icon(Icons.pause_rounded, size: 20, color: AppColors.card),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Equalizer extends StatefulWidget {
  const _Equalizer();

  @override
  State<_Equalizer> createState() => _EqualizerState();
}

class _EqualizerState extends State<_Equalizer> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 18,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Container(
                width: 3,
                height: 4 + 14 * (.5 - .5 * math.cos(2 * math.pi * (_controller.value + i / 3))),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(1)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
