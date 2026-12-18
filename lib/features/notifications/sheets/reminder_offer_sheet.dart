import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/app_button.dart';
import '../../../shared/components/sheet.dart';

/// After your first chapter, once: offers the morning and evening reading reminders. Does
/// nothing when the offer was already made or a reminder is already on.
Future<void> offerReadingReminders(BuildContext context) async {
  if (!services.notifications.shouldOfferReminders) return;
  final yes = await showAppSheet<bool>(context, (_) => const ReminderOfferSheet());
  // Closing the sheet counts as "Not now", so the offer isn't made again.
  try {
    final allowed = await services.notifications.answerReminderOffer(yes: yes ?? false);
    if (yes == true && !allowed && context.mounted) {
      services.toasts.show(AppLocalizations.of(context).notificationsBlockedOnPhone);
    }
  } on ApiException catch (error) {
    services.toasts.show(error.message);
  }
}

class ReminderOfferSheet extends StatelessWidget {
  const ReminderOfferSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SheetBody(
      children: [
        SheetHeader(kicker: l10n.notificationsTitle, title: l10n.reminderOfferTitle),
        Text(l10n.reminderOfferBody, style: AppText.muted),
        AppButton(
          key: const Key('reminder-offer-yes'),
          label: l10n.reminderOfferYes,
          expand: true,
          onPressed: () => Navigator.of(context).pop(true),
        ),
        AppButton(
          key: const Key('reminder-offer-no'),
          label: l10n.reminderOfferNo,
          variant: AppButtonVariant.white,
          expand: true,
          onPressed: () => Navigator.of(context).pop(false),
        ),
      ],
    );
  }
}
