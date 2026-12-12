import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../l10n/gen/app_localizations.dart';
import '../people.dart';
import 'basics.dart';

/// A small static waveform, drawn from [seed] so each recording looks different.
/// Turns espresso while its recording is [active] (playing).
class WaveMini extends StatelessWidget {
  const WaveMini({
    super.key,
    required this.seed,
    this.bars = 26,
    this.active = false,
  });

  final int seed;
  final int bars;
  final bool active;

  @override
  Widget build(BuildContext context) {
    // As wide as its bars (3px each, 2px apart) unless a parent stretches it.
    return SizedBox(
      width: bars * 5.0 - 2,
      height: 22,
      child: CustomPaint(
        painter: _WavePainter(
          seed,
          bars,
          active ? AppColors.espresso : AppColors.waveIdle,
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.seed, this.bars, this.color);

  final int seed;
  final int bars;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    var x = 0.0;
    for (var i = 0; i < bars && x + 3 <= size.width; i++) {
      final h = 4 + (math.sin(seed * 13.7 + i * 1.9)).abs() * 16;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, (size.height - h) / 2, 3, h),
          const Radius.circular(2),
        ),
        paint,
      );
      x += 5;
    }
  }

  @override
  bool shouldRepaint(_WavePainter old) =>
      old.seed != seed || old.bars != bars || old.color != color;
}

/// Overlapping initials of the people who prayed.
class FaceStack extends StatelessWidget {
  const FaceStack({
    super.key,
    required this.people,
    this.size = 26,
    this.overlap = 8,
  });

  final List<Person> people;
  final double size;
  final double overlap;

  @override
  Widget build(BuildContext context) {
    if (people.isEmpty) return const SizedBox.shrink();
    final step = size - overlap;
    return SizedBox(
      width: size + (people.length - 1) * step,
      height: size,
      child: Stack(
        children: [
          for (var i = 0; i < people.length; i++)
            Positioned(
              left: i * step,
              child: Container(
                width: size,
                height: size,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: people[i].color,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.card, width: 2),
                ),
                child: Text(
                  people[i].initials,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.card,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// How much of a request's 24 hours is left, as a filling ring.
class CountdownRing extends StatelessWidget {
  const CountdownRing({
    super.key,
    required this.hoursLeft,
    this.totalHours = 24,
  });

  final int hoursLeft;
  final int totalHours;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppLocalizations.of(context).countdownHoursLeftSemantics(hoursLeft),
      child: SizedBox(
        width: 42,
        height: 42,
        child: CustomPaint(
          painter: _RingPainter((hoursLeft / totalHours).clamp(0.0, 1.0)),
          child: Center(
            child: Text(
              '${hoursLeft}h',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.fraction);

  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    canvas
      ..drawCircle(center, r, Paint()..color = AppColors.soft)
      ..drawArc(
        Rect.fromCircle(center: center, radius: r),
        -math.pi / 2,
        2 * math.pi * fraction,
        true,
        Paint()..color = AppColors.espresso,
      )
      ..drawCircle(center, r - 4, Paint()..color = AppColors.card);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

/// A recording in a list: play button, who and how long, then a waveform or actions.
/// [compact] is the smaller version that sits inside a card (on the page colour, 32px button).
/// Without [title] the row is just the play button and the waveform.
class VoiceRow extends StatelessWidget {
  const VoiceRow({
    super.key,
    required this.onPlay,
    required this.playLabel,
    this.title,
    this.subtitle = '',
    this.titleBadge,
    this.textWidth,
    this.wave,
    this.trailing = const [],
    this.compact = false,
    this.backgroundColor,
    this.borderColor,
    this.showStop = false,
    this.stopLabel,
    this.onStop,
  });

  final String? title;
  final String subtitle;
  final VoidCallback onPlay;
  final String playLabel;
  final Widget? titleBadge;

  /// Fixed width for the text, so waveforms line up down a list. Null lets the text take the room.
  final double? textWidth;
  final Widget? wave;
  final List<Widget> trailing;
  final bool compact;

  /// Overrides the usual bg-or-card background (a prayer response's warm tan, say), leaving every
  /// other caller's look untouched.
  final Color? backgroundColor;

  /// Overrides the usual hairline border (a prayer response has none), leaving every other
  /// caller's look untouched.
  final Color? borderColor;
  final bool showStop;
  final String? stopLabel;
  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final text = title == null
        ? null
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      title,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  if (titleBadge != null) ...[
                    const SizedBox(width: 6),
                    titleBadge!,
                  ],
                ],
              ),
              Text(
                subtitle,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
              ),
            ],
          );
    return Container(
      padding: compact
          ? const EdgeInsets.fromLTRB(6, 6, 10, 6)
          : const EdgeInsets.fromLTRB(8, 8, 12, 8),
      decoration: BoxDecoration(
        color: backgroundColor ?? (compact ? AppColors.bg : AppColors.card),
        borderRadius: BorderRadius.circular(compact ? 16 : 18),
        border: Border.all(color: borderColor ?? AppColors.line),
      ),
      child: Row(
        children: [
          PlayButton(
            onPressed: showStop ? (onStop ?? onPlay) : onPlay,
            semanticLabel: showStop
                ? (stopLabel ?? AppLocalizations.of(context).voiceRowStopPlaybackSemantics)
                : playLabel,
            size: compact ? 32 : 40,
            showStop: showStop,
          ),
          const SizedBox(width: 10),
          if (text != null)
            if (textWidth != null)
              SizedBox(width: textWidth, child: text)
            else
              Expanded(child: text),
          // Next to fixed-width text (or alone) the waveform takes the rest of the row; next to
          // flexible text it keeps its own width so the text has the room.
          if (wave != null) ...[
            if (text != null) const SizedBox(width: 10),
            if (text == null || textWidth != null)
              Expanded(child: wave!)
            else
              wave!,
          ],
          for (final t in trailing) ...[const SizedBox(width: 8), t],
        ],
      ),
    );
  }
}
