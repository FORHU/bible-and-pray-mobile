import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../app/api/api_exception.dart';
import '../../../app/services.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../shared/components/basics.dart';
import '../../../shared/components/layout.dart';
import '../models/notification_settings.dart';
import '../stores/notification_store.dart';

/// The Notifications part of the account sheet: the two reading reminders with their times,
/// and "When someone prays for your request". Shown only where [NotificationStore.offered].
class NotificationSettingsSection extends StatefulWidget {
  const NotificationSettingsSection({super.key});

  @override
  State<NotificationSettingsSection> createState() => _NotificationSettingsSectionState();
}

class _NotificationSettingsSectionState extends State<NotificationSettingsSection> {
  bool _saving = false;

  NotificationStore get _store => services.notifications;

  @override
  void initState() {
    super.initState();
    // Fresh settings each time the sheet opens: another phone may have changed them.
    if (_store.offered) unawaited(_store.load());
  }

  Future<void> _change(NotificationChange change) async {
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final allowed = await _store.change(change);
      if (!allowed) services.toasts.show(l10n.notificationsBlockedOnPhone);
    } on NetworkError {
      services.toasts.show(l10n.offlineConnectRetry);
    } on ApiException catch (error) {
      services.toasts.show(error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickTime(String current, NotificationChange Function(String time) changeFor) async {
    final (hour, minute) = parseTimeOfDay(current, (7, 0));
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked == null || !mounted) return;
    final time = formatTimeOfDay(picked.hour, picked.minute);
    if (time != current) await _change(changeFor(time));
  }

  @override
  Widget build(BuildContext context) => Watch([_store], builder: _build);

  Widget _build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!_store.offered) return const SizedBox.shrink();
    final settings = _store.settings;
    final children = <Widget>[Text(l10n.notificationsTitle, style: AppText.h3)];

    if (!_store.pushWorks) {
      children.add(
        Text(l10n.notificationsUnavailable, key: const Key('notifications-unavailable'), style: AppText.muted),
      );
    } else if (settings == null && _store.error != null) {
      children.addAll([
        Text(l10n.notificationsLoadFailed, style: AppText.muted),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            key: const Key('notifications-retry'),
            onPressed: () => unawaited(_store.load()),
            child: Text(l10n.notificationsRetry),
          ),
        ),
      ]);
    } else if (settings == null) {
      children.add(
        const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    } else {
      final enabled = !_saving;
      children.addAll([
        if (!_store.allowedOnPhone && (settings.anyReminder || settings.prayerEnabled))
          Text(l10n.notificationsBlockedOnPhone, key: const Key('notifications-blocked'), style: AppText.small),
        _ReminderRow(
          switchKey: const Key('notifications-morning'),
          timeKey: const Key('notifications-morning-time'),
          title: l10n.notificationsMorningReading,
          on: settings.morningEnabled,
          time: settings.morningTime,
          enabled: enabled,
          onChanged: (on) => _change(NotificationChange(morningEnabled: on)),
          onPickTime: () => _pickTime(settings.morningTime, (time) => NotificationChange(morningTime: time)),
        ),
        _ReminderRow(
          switchKey: const Key('notifications-evening'),
          timeKey: const Key('notifications-evening-time'),
          title: l10n.notificationsEveningReading,
          note: l10n.notificationsEveningNote,
          on: settings.eveningEnabled,
          time: settings.eveningTime,
          enabled: enabled,
          onChanged: (on) => _change(NotificationChange(eveningEnabled: on)),
          onPickTime: () => _pickTime(settings.eveningTime, (time) => NotificationChange(eveningTime: time)),
        ),
        _SwitchRow(
          switchKey: const Key('notifications-prayer'),
          title: l10n.notificationsPrayerUpdates,
          note: l10n.notificationsPrayerUpdatesNote,
          on: settings.prayerEnabled,
          enabled: enabled,
          onChanged: (on) => _change(NotificationChange(prayerEnabled: on)),
        ),
      ]);
    }
    return Panel(key: const Key('notifications-section'), gap: 12, children: children);
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.switchKey,
    required this.timeKey,
    required this.title,
    required this.on,
    required this.time,
    required this.enabled,
    required this.onChanged,
    required this.onPickTime,
    this.note,
  });

  final Key switchKey;
  final Key timeKey;
  final String title;
  final String? note;
  final bool on;
  final String time;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (hour, minute) = parseTimeOfDay(time, (7, 0));
    final shown = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: hour, minute: minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SwitchRow(switchKey: switchKey, title: title, note: note, on: on, enabled: enabled, onChanged: onChanged),
        if (on)
          Row(
            children: [
              Expanded(child: Text(l10n.notificationsReminderAt(shown), style: AppText.small)),
              TextButton(
                key: timeKey,
                onPressed: enabled ? onPickTime : null,
                child: Text(l10n.notificationsChangeTime),
              ),
            ],
          ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.switchKey,
    required this.title,
    required this.on,
    required this.enabled,
    required this.onChanged,
    this.note,
  });

  final Key switchKey;
  final String title;
  final String? note;
  final bool on;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppText.body),
              if (note != null) ...[const SizedBox(height: 2), Text(note!, style: AppText.small)],
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch(key: switchKey, value: on, activeTrackColor: AppColors.espresso, onChanged: enabled ? onChanged : null),
      ],
    );
  }
}
