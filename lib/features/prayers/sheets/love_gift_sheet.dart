import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../../../shared/components/sheet.dart';
import '../../points/stores/points_store.dart';

Future<void> showLoveGiftSheet(BuildContext context, String requestId) =>
    showAppSheet<void>(context, (_) => LoveGiftSheet(requestId: requestId));

/// A thank-you for an answered prayer: points split evenly among everyone who prayed, in every
/// round. The asker does not pick who gets them.
class LoveGiftSheet extends StatefulWidget {
  const LoveGiftSheet({super.key, required this.requestId});

  static const amounts = [100, 300, 500, 1000];

  final String requestId;

  @override
  State<LoveGiftSheet> createState() => _LoveGiftSheetState();
}

class _LoveGiftSheetState extends State<LoveGiftSheet> {
  int _amount = 300;

  /// Each person's share once sent.
  int? _share;

  Future<void> _give(int recipients) async {
    final share = await services.points.sendLoveGift(amount: _amount, recipients: recipients);
    if (share == null) return;
    services.prayers.markGifted(widget.requestId);
    if (mounted) setState(() => _share = share);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: services.points,
      builder: (context, _) {
        final target = services.prayers.giftTarget(widget.requestId);
        final people = target.people;
        if (_share case final share?) {
          return SheetBody(
            children: [
              SuccessView(
                title: 'Thank you sent',
                body:
                    '$people people just received $share points each, with a note that their prayer for '
                    '“${target.title}” was answered.',
              ),
            ],
          );
        }
        final balance = services.points.balance;
        final affordable = _amount <= balance;
        return SheetBody(
          children: [
            SheetHeader(kicker: 'Love gift · ${target.title}', title: 'Thank the $people people who prayed'),
            Row(
              children: gapped(
                [
                  for (final a in LoveGiftSheet.amounts)
                    Expanded(
                      child: _AmountButton(
                        key: Key('gift-$a'),
                        amount: a,
                        selected: a == _amount,
                        onTap: a <= balance ? () => setState(() => _amount = a) : null,
                      ),
                    ),
                ],
                8,
                axis: Axis.horizontal,
              ),
            ),
            Panel(
              gap: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                SummaryRow(label: 'You give', value: '$_amount points'),
                SummaryRow(
                  label: 'Split evenly, each gets',
                  value: '${PointsStore.sharePerPerson(amount: _amount, recipients: people)} points',
                ),
                SummaryRow(label: 'Your balance after', value: formatCount(balance - _amount), last: true),
              ],
            ),
            KeepNote(
              'Everyone who prayed${target.rounds > 1 ? ', in all ${target.rounds} rounds,' : ''} gets the same '
              'share. Their voices were deleted after 24 hours, but their names were kept so they can be thanked, '
              'with a note that this prayer was answered.',
            ),
            AppButton(
              label: 'Send $_amount points',
              icon: LucideIcons.gift,
              expand: true,
              onPressed: affordable ? () => _give(people) : null,
            ),
          ],
        );
      },
    );
  }
}

class _AmountButton extends StatelessWidget {
  const _AmountButton({super.key, required this.amount, required this.selected, required this.onTap});

  final int amount;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      enabled: onTap != null,
      child: Opacity(
        opacity: onTap == null ? .35 : 1,
        child: Material(
          color: selected ? AppColors.espresso : AppColors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: selected ? AppColors.espresso : AppColors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 13),
              child: Text(
                '$amount',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w600, color: selected ? AppColors.card : AppColors.ink),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
