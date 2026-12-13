import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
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

enum _AmountErrorKind { empty, notWhole, notPositive }

class _LoveGiftSheetState extends State<LoveGiftSheet> {
  int _amount = 300;
  _AmountErrorKind? _amountErrorKind;

  /// Each person's share once sent.
  int? _share;

  late final _amountField = TextEditingController(text: '$_amount');

  @override
  void dispose() {
    _amountField.dispose();
    super.dispose();
  }

  /// Tapping a preset both selects it and overwrites whatever was typed in the custom field.
  void _selectPreset(int amount) {
    setState(() {
      _amount = amount;
      _amountErrorKind = null;
      _amountField.text = '$amount';
    });
  }

  /// Typing in the custom field is the other direction: it drives [_amount] and clears the
  /// preset highlight once it no longer matches one, without blocking on the balance (that only
  /// disables Send, with its own message, so a low balance is not confused with a bad amount).
  void _onAmountChanged(String text) {
    final trimmed = text.trim();
    setState(() {
      if (trimmed.isEmpty) {
        _amount = 0;
        _amountErrorKind = _AmountErrorKind.empty;
      } else {
        final parsed = int.tryParse(trimmed);
        if (parsed == null) {
          _amount = 0;
          _amountErrorKind = _AmountErrorKind.notWhole;
        } else if (parsed <= 0) {
          _amount = parsed;
          _amountErrorKind = _AmountErrorKind.notPositive;
        } else {
          _amount = parsed;
          _amountErrorKind = null;
        }
      }
    });
  }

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
        final l10n = AppLocalizations.of(context);
        final target = services.prayers.giftTarget(widget.requestId);
        final people = target.people;
        if (_share case final share?) {
          return SheetBody(
            children: [
              SuccessView(
                title: l10n.thankYouSentTitle,
                body: l10n.thankYouSentBody('$people', '$share', target.title),
              ),
            ],
          );
        }
        final amountError = switch (_amountErrorKind) {
          _AmountErrorKind.empty => l10n.giftAmountEmpty,
          _AmountErrorKind.notWhole => l10n.giftAmountNotWhole,
          _AmountErrorKind.notPositive => l10n.giftAmountNotPositive,
          null => null,
        };
        final balance = services.points.balance;
        final validAmount = amountError == null && _amount > 0;
        final overBalance = validAmount && _amount > balance;
        final affordable = validAmount && !overBalance;
        return SheetBody(
          children: [
            SheetHeader(kicker: l10n.loveGiftKicker(target.title), title: l10n.thankPeopleWhoPrayedTitle('$people')),
            Row(
              children: gapped(
                [
                  for (final a in LoveGiftSheet.amounts)
                    Expanded(
                      child: _AmountButton(
                        key: Key('gift-$a'),
                        amount: a,
                        selected: a == _amount,
                        onTap: a <= balance ? () => _selectPreset(a) : null,
                      ),
                    ),
                ],
                8,
                axis: Axis.horizontal,
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: gapped([
                TextField(
                  key: const Key('gift-custom-amount'),
                  controller: _amountField,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: _onAmountChanged,
                  style: const TextStyle(fontSize: 15, color: AppColors.ink, fontFeatures: AppText.tabular),
                  decoration: InputDecoration(
                    hintText: l10n.customAmountHint,
                    hintStyle: const TextStyle(color: AppColors.faint),
                    suffixText: l10n.pointsSuffix,
                    filled: true,
                    fillColor: AppColors.card,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                      borderSide: BorderSide(color: AppColors.line),
                    ),
                    enabledBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                      borderSide: BorderSide(color: AppColors.line),
                    ),
                    focusedBorder: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                      borderSide: BorderSide(color: AppColors.espresso),
                    ),
                  ),
                ),
                if (amountError != null)
                  Text(
                    amountError,
                    key: const Key('gift-amount-error'),
                    style: const TextStyle(color: AppColors.flag, fontSize: 13),
                  )
                else if (overBalance)
                  Text(
                    l10n.giftAmountOverBalance,
                    key: const Key('gift-amount-error'),
                    style: const TextStyle(color: AppColors.flag, fontSize: 13),
                  ),
              ], 8),
            ),
            Panel(
              gap: 0,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              children: [
                SummaryRow(label: l10n.youGiveLabel, value: l10n.sharePerPersonValue('${validAmount ? _amount : 0}')),
                SummaryRow(
                  label: l10n.splitEvenlyLabel,
                  value: l10n.sharePerPersonValue('${PointsStore.sharePerPerson(amount: validAmount ? _amount : 0, recipients: people)}'),
                ),
                SummaryRow(
                  label: l10n.balanceAfterLabel,
                  value: formatCount(balance - (validAmount ? _amount : 0)),
                  last: true,
                ),
              ],
            ),
            KeepNote(
              '${l10n.loveGiftKeepNotePrefix}'
              '${target.rounds > 1 ? l10n.loveGiftKeepNoteRoundsClause(target.rounds) : ''}'
              '${l10n.loveGiftKeepNoteSuffix}',
            ),
            AppButton(
              key: const Key('gift-send'),
              label: validAmount ? l10n.sendAmountPointsButton('$_amount') : l10n.sendPointsButton,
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
