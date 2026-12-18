import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../audio/recorder_controller.dart';
import 'app_button.dart';
import 'layout.dart';
import 'sheet.dart';

/// Keeps a recording from being lost by accident. While [controller] is recording, or holds a
/// take that has not been sent, every way of closing the sheet around it (the close button,
/// tapping outside, dragging it down, Android's back gesture) first asks "Discard this
/// recording?". Once the take is sent the sheet shows its success view instead of the recorder,
/// this guard leaves the tree, and the sheet closes freely again.
class RecordingGuard extends StatefulWidget {
  const RecordingGuard({super.key, required this.controller, required this.child});

  final RecorderController controller;
  final Widget child;

  @override
  State<RecordingGuard> createState() => _RecordingGuardState();
}

class _RecordingGuardState extends State<RecordingGuard> {
  SheetDragLockState? _lock;
  bool _asking = false;

  bool get _hasTake => widget.controller.phase != RecorderPhase.idle;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lock = SheetDragLock.maybeOf(context);
    _syncLock();
  }

  @override
  void didUpdateWidget(RecordingGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onChange);
      widget.controller.addListener(_onChange);
      _syncLock();
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    _lock?.release(this);
    super.dispose();
  }

  void _onChange() {
    _syncLock();
    if (mounted) setState(() {});
  }

  void _syncLock() {
    if (_hasTake) {
      _lock?.hold(this);
    } else {
      _lock?.release(this);
    }
  }

  Future<void> _confirmDiscard() async {
    if (_asking) return;
    _asking = true;
    final navigator = Navigator.of(context);
    try {
      final discard = await showAppSheet<bool>(context, (_) => const _DiscardSheet());
      if (discard != true || !mounted) return;
      widget.controller.reset();
      // The take is gone, so the guard is off and this pop goes through.
      if (mounted) navigator.pop();
    } finally {
      _asking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: !_hasTake,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: widget.child,
    );
  }
}

class _DiscardSheet extends StatelessWidget {
  const _DiscardSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.recorderYourRecordingLabel, title: l10n.recorderDiscardTitle),
        Text(l10n.recorderDiscardBody, style: AppText.small),
        Row(
          children: gapped([
            Expanded(
              child: AppButton(
                key: const Key('recording-keep'),
                label: l10n.recorderKeepButton,
                variant: AppButtonVariant.white,
                expand: true,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            Expanded(
              child: AppButton(
                key: const Key('recording-discard'),
                label: l10n.recorderDiscardButton,
                expand: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ], 10, axis: Axis.horizontal),
        ),
      ],
    );
  }
}
