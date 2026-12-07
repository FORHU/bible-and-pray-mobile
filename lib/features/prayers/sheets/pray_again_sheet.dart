import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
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

  Future<void> _post() async {
    if (_posting) return;
    setState(() {
      _posting = true;
      _error = null;
    });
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
          () => _error =
              'Could not post this round. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _posting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final entry = services.prayers.historyById(widget.historyId);
    if (_posted) {
      return SheetBody(
        children: [
          SuccessView(
            title: 'Round ${entry.round} is on the wall',
            body:
                '“${entry.title}” is open for another 24 hours. The ${formatCount(entry.people)} people who '
                'prayed before stay on your list.',
          ),
        ],
      );
    }
    return SheetBody(
      children: [
        SheetHeader(
          kicker: 'Pray again · round ${entry.round + 1}',
          title: 'Post it for another 24 hours',
        ),
        Panel(
          gap: 8,
          children: [
            Text(entry.title, style: AppText.h3),
            Text(
              entry.kind == RequestKind.voice
                  ? 'Your recording has expired. This round shares your request title as text.'
                  : 'Your original request will be shared again. Previous rounds and the people who prayed stay in History.',
              style: AppText.small,
            ),
          ],
        ),
        Panel(
          gap: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          children: [
            SummaryRow(
              label: 'Prayed so far',
              value: '${formatCount(entry.people)} people',
            ),
            const SummaryRow(
              label: 'This round',
              value: '24 hours · up to ${PrayerRequest.maxPrayers} prayers',
            ),
            const SummaryRow(
              label: 'Limit',
              value: 'One active round at a time',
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
          label: _posting ? 'Posting…' : 'Post again',
          icon: LucideIcons.refreshCw,
          expand: true,
          onPressed: _posting || !entry.canPrayAgain ? null : _post,
        ),
      ],
    );
  }
}
