import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/sheet.dart';
import '../models/prayer_request.dart';

Future<void> showPrayAgainSheet(BuildContext context, String historyId) =>
    showAppSheet<void>(context, (_) => PrayAgainSheet(historyId: historyId));

/// Repost the original request for another 24 hours after its previous round has ended.
class PrayAgainSheet extends StatefulWidget {
  const PrayAgainSheet({super.key, required this.historyId});

  final String historyId;

  @override
  State<PrayAgainSheet> createState() => _PrayAgainSheetState();
}

class _PrayAgainSheetState extends State<PrayAgainSheet> {
  bool _posted = false;
  bool _posting = false;
  String? _error;

  Future<void> _post(BuildContext context) async {
    if (_posting) return;
    setState(() {
      _posting = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    final user = services.session.user;
    try {
      await services.prayers.prayAgain(
        widget.historyId,
        authorName: 'You',
        place: user.place,
      );
      if (mounted) setState(() => _posted = true);
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = l10n.prayAgainPostFailedError,
        );
      }
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = services.prayers.historyById(widget.historyId);
    if (_posted) {
      return SheetBody(
        children: [
          SuccessView(
            title: l10n.prayAgainPostedTitle(entry.round),
            body: l10n.prayAgainPostedBody(entry.title, formatCount(entry.people)),
          ),
        ],
      );
    }
    return SheetBody(
      children: [
        SheetHeader(
          kicker: l10n.prayAgainKicker(entry.round + 1),
          title: l10n.prayAgainPostItTitle,
        ),
        Panel(
          gap: 8,
          children: [
            Text(entry.title, style: AppText.h3),
            Text(
              entry.kind == RequestKind.voice
                  ? l10n.prayAgainVoiceExpiredNote
                  : l10n.prayAgainTextSharedNote,
              style: AppText.small,
            ),
          ],
        ),
        Panel(
          gap: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          children: [
            SummaryRow(
              label: l10n.prayedSoFarLabel,
              value: l10n.peopleCountValue(formatCount(entry.people)),
            ),
            SummaryRow(
              label: l10n.thisRoundLabel,
              value: l10n.thisRoundValue(PrayerRequest.maxPrayers),
            ),
            SummaryRow(
              label: l10n.limitLabel,
              value: l10n.oneActiveRoundValue,
              last: true,
            ),
          ],
        ),
        if (_error != null)
          Text(
            _error!,
            style: const TextStyle(color: AppColors.warmText, fontSize: 13),
          ),
        AppButton(
          label: _posting ? l10n.postingEllipsis : l10n.postAgainButton,
          icon: LucideIcons.refreshCw,
          expand: true,
          onPressed: _posting || !entry.canPrayAgain ? null : () => _post(context),
        ),
      ],
    );
  }
}
