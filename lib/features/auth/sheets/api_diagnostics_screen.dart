import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_diagnostics.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';

const _diagnosticsChannel = MethodChannel('com.forhu.biblenprayer/diagnostics');

/// An account-sheet action that disappears entirely from non-diagnostic builds.
class ApiDiagnosticsAction extends StatelessWidget {
  const ApiDiagnosticsAction({
    super.key,
    required this.enabled,
    required this.onPressed,
  });

  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return const SizedBox.shrink();
    return AppButton(
      key: const Key('account-api-diagnostics'),
      label: AppLocalizations.of(context).accountDiagnosticsButton,
      variant: AppButtonVariant.white,
      expand: true,
      onPressed: onPressed,
    );
  }
}

/// A temporary screen for viewing and sharing sanitized API request results.
class ApiDiagnosticsScreen extends StatefulWidget {
  const ApiDiagnosticsScreen({
    super.key,
    this.collector,
    this.enabled = kApiDiagnosticsEnabled,
    this.onCopy,
    this.onShare,
  });

  final ApiDiagnosticCollector? collector;
  final bool enabled;
  final Future<void> Function(String text)? onCopy;
  final Future<void> Function(String text)? onShare;

  @override
  State<ApiDiagnosticsScreen> createState() => _ApiDiagnosticsScreenState();
}

class _ApiDiagnosticsScreenState extends State<ApiDiagnosticsScreen> {
  late final ApiDiagnosticCollector _collector =
      widget.collector ?? apiDiagnosticCollector;
  bool _showEntries = false;

  Future<void> _copy() async {
    final text = _collector.shareText;
    if (text.isEmpty) return;
    try {
      if (widget.onCopy case final copy?) {
        await copy(text);
      } else {
        await Clipboard.setData(ClipboardData(text: text));
      }
      if (mounted) _showMessage('Diagnostics copied.');
    } catch (_) {
      if (mounted) _showMessage('Could not copy diagnostics.');
    }
  }

  Future<void> _share() async {
    final text = _collector.shareText;
    if (text.isEmpty) return;
    try {
      if (widget.onShare case final share?) {
        await share(text);
      } else {
        await _diagnosticsChannel.invokeMethod<void>('shareText', {
          'text': text,
        });
      }
    } catch (_) {
      if (mounted) _showMessage('Could not open the share menu.');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return Scaffold(
        appBar: AppBar(title: const Text('Diagnostics')),
        body: const Center(
          child: Text(
            'Diagnostics are unavailable in this build.',
            style: AppText.body,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Diagnostics')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _collector,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Text('Help us investigate a problem', style: AppText.h2),
              const SizedBox(height: 8),
              const Text(
                '1. Reproduce the problem.\n'
                '2. Return to Diagnostics.\n'
                '3. Tap Share Diagnostics.\n'
                '4. Send the resulting text to the developer.',
                style: AppText.body,
              ),
              const SizedBox(height: 20),
              AppButton(
                label: _showEntries
                    ? 'Hide captured entries'
                    : 'View captured entries',
                variant: AppButtonVariant.white,
                expand: true,
                onPressed: () => setState(() => _showEntries = !_showEntries),
              ),
              if (_showEntries) ...[
                const SizedBox(height: 12),
                if (_collector.entries.isEmpty)
                  const _EmptyHistory()
                else
                  for (final entry in _collector.entries)
                    _DiagnosticEntryCard(entry: entry),
              ],
              const SizedBox(height: 14),
              AppButton(
                label: 'Copy Diagnostics',
                variant: AppButtonVariant.white,
                expand: true,
                onPressed: _collector.entries.isEmpty ? null : _copy,
              ),
              AppButton(
                label: 'Share Diagnostics',
                expand: true,
                onPressed: _collector.entries.isEmpty ? null : _share,
              ),
              AppButton(
                label: 'Clear History',
                variant: AppButtonVariant.plain,
                expand: true,
                onPressed: _collector.entries.isEmpty ? null : _collector.clear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiagnosticEntryCard extends StatelessWidget {
  const _DiagnosticEntryCard({required this.entry});

  final ApiDiagnosticEntry entry;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.card,
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(14),
    ),
    child: SelectableText(entry.shareLine, style: AppText.small),
  );
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: Text('No requests captured yet.', style: AppText.muted),
  );
}
