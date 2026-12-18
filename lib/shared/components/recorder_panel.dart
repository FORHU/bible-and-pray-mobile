import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/services.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../audio/playback.dart';
import '../audio/recorder_controller.dart';
import 'app_button.dart';
import 'basics.dart';
import 'recording_guard.dart';

/// Waveform, clock, mic button with a progress ring, and Listen / Record again once done.
class RecorderPanel extends StatelessWidget {
  const RecorderPanel({
    super.key,
    required this.controller,
    required this.label,
    this.playbackText,
  });

  final RecorderController controller;

  /// What to do, e.g. "Read the verse aloud".
  final String label;

  /// What the simulated take says when you listen back. Null: there is nothing to play.
  final String? playbackText;

  static const _playbackKey = 'recorder-take';

  void _listenBack(AppLocalizations l10n) {
    final clip = controller.clip;
    if (clip != null && clip.hasAudio) {
      services.player.play(
        PlaybackItem(
          key: _playbackKey,
          label: l10n.recorderYourRecordingLabel,
          subtitle: l10n.recorderListenBeforeUploadSubtitle,
          text: playbackText ?? '',
          localPath: clip.path,
        ),
      );
      return;
    }
    final text = playbackText;
    if (text == null) {
      services.toasts.show(l10n.recorderSimulatedTakeNothingToPlayToast);
      return;
    }
    services.player.play(
      PlaybackItem(
        key: _playbackKey,
        label: l10n.recorderYourRecordingLabel,
        subtitle: l10n.recorderSimulatedPlaybackSubtitle,
        text: text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RecordingGuard(
      controller: controller,
      child: ListenableBuilder(
        listenable: Listenable.merge([controller, services.player]),
        builder: (context, _) {
          final phase = controller.phase;
          final playing = services.player.isPlaying(_playbackKey);
          final paused = services.player.isPaused(_playbackKey);
          final note = switch (phase) {
            RecorderPhase.idle => l10n.recorderIdleNote(label, controller.maxSeconds),
            RecorderPhase.recording => l10n.recorderRecordingNote,
            RecorderPhase.done =>
              controller.isSimulated ? l10n.recorderSimulatedDoneNote : l10n.recorderDoneNote,
          };
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 56,
                  width: double.infinity,
                  child: CustomPaint(
                    painter: _LiveWavePainter(controller.levels),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  formatClock(controller.elapsed.inSeconds),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    fontFeatures: AppText.tabular,
                  ),
                ),
                const SizedBox(height: 12),
                _MicButton(controller: controller, label: label),
                const SizedBox(height: 12),
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                if (controller.error case final error?) ...[
                  const SizedBox(height: 8),
                  Text(
                    error,
                    key: const Key('recorder-error'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warmText,
                    ),
                  ),
                ],
                if (phase == RecorderPhase.done) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 8,
                    children: [
                      if (playing)
                        AppButton(
                          label: l10n.recorderPauseButton,
                          icon: Icons.pause_rounded,
                          variant: AppButtonVariant.white,
                          small: true,
                          onPressed: services.player.pause,
                        )
                      else if (paused)
                        AppButton(
                          label: l10n.recorderResumeButton,
                          icon: Icons.play_arrow_rounded,
                          variant: AppButtonVariant.white,
                          small: true,
                          onPressed: services.player.resume,
                        )
                      else
                        AppButton(
                          label: l10n.recorderListenBackButton,
                          icon: Icons.play_arrow_rounded,
                          variant: AppButtonVariant.white,
                          small: true,
                          onPressed: () => _listenBack(l10n),
                        ),
                      if (playing || paused)
                        AppButton(
                          label: l10n.recorderStopButton,
                          icon: Icons.stop_rounded,
                          variant: AppButtonVariant.white,
                          small: true,
                          onPressed: services.player.stop,
                        ),
                      AppButton(
                        label: l10n.recorderRecordAgainButton,
                        variant: AppButtonVariant.white,
                        small: true,
                        onPressed: controller.reset,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MicButton extends StatelessWidget {
  const _MicButton({required this.controller, required this.label});

  final RecorderController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    final recording = controller.phase == RecorderPhase.recording;
    return Semantics(
      button: true,
      label: recording ? AppLocalizations.of(context).recorderStopRecordingSemantics : label,
      child: SizedBox(
        width: 96,
        height: 96,
        child: CustomPaint(
          painter: _ProgressRingPainter(controller.progress),
          child: Center(
            child: Material(
              key: const Key('recorder-mic'),
              color: AppColors.espresso,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              elevation: recording ? 6 : 0,
              shadowColor: const Color(0x553D312C),
              child: InkWell(
                onTap: () {
                  if (recording) {
                    controller.stop();
                  } else {
                    services.player.stop();
                    controller.start();
                  }
                },
                child: SizedBox(
                  width: 80,
                  height: 80,
                  child: Icon(
                    recording ? Icons.stop_rounded : LucideIcons.mic,
                    size: 30,
                    color: AppColors.card,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  _ProgressRingPainter(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - 2,
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, stroke..color = AppColors.line);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        stroke..color = AppColors.espresso,
      );
    }
  }

  @override
  bool shouldRepaint(_ProgressRingPainter old) => old.progress != progress;
}

/// The scrolling bars: newest on the right, older bars fading out to the left.
class _LiveWavePainter extends CustomPainter {
  _LiveWavePainter(this.levels);

  final List<double> levels;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / levels.length;
    final paint = Paint();
    for (var i = 0; i < levels.length; i++) {
      final h = levels[i] * size.height * .9;
      paint.color = AppColors.espresso.withValues(
        alpha: .15 + .85 * (i / levels.length),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * w + w * .2, (size.height - h) / 2, w * .6, h),
          Radius.circular(w * .3),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_LiveWavePainter old) => !identical(old.levels, levels);
}
