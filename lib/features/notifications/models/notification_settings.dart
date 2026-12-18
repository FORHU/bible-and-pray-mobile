/// Your push notification choices, as the API keeps them (`/v1/notifications/settings`).
///
/// Times are local "HH:mm" in [timeZone], which the app sends from the phone. Reading reminders
/// start off; prayer notifications start on. [reminderPrompted] is true once the app has asked,
/// after your first chapter, whether you want reading reminders, so it asks only once.
class NotificationSettings {
  const NotificationSettings({
    this.timeZone = 'UTC',
    this.morningEnabled = false,
    this.morningTime = '07:00',
    this.eveningEnabled = false,
    this.eveningTime = '20:00',
    this.prayerEnabled = true,
    this.reminderPrompted = false,
  });

  factory NotificationSettings.fromJson(Map<String, Object?> json) {
    const defaults = NotificationSettings();
    String text(String key, String fallback) => json[key] is String ? json[key] as String : fallback;
    bool flag(String key, bool fallback) => json[key] is bool ? json[key] as bool : fallback;
    return NotificationSettings(
      timeZone: text('timeZone', defaults.timeZone),
      morningEnabled: flag('morningEnabled', defaults.morningEnabled),
      morningTime: text('morningTime', defaults.morningTime),
      eveningEnabled: flag('eveningEnabled', defaults.eveningEnabled),
      eveningTime: text('eveningTime', defaults.eveningTime),
      prayerEnabled: flag('prayerEnabled', defaults.prayerEnabled),
      reminderPrompted: flag('reminderPrompted', defaults.reminderPrompted),
    );
  }

  final String timeZone;
  final bool morningEnabled;
  final String morningTime;
  final bool eveningEnabled;
  final String eveningTime;
  final bool prayerEnabled;
  final bool reminderPrompted;

  bool get anyReminder => morningEnabled || eveningEnabled;

  NotificationSettings apply(NotificationChange change) => NotificationSettings(
    timeZone: change.timeZone ?? timeZone,
    morningEnabled: change.morningEnabled ?? morningEnabled,
    morningTime: change.morningTime ?? morningTime,
    eveningEnabled: change.eveningEnabled ?? eveningEnabled,
    eveningTime: change.eveningTime ?? eveningTime,
    prayerEnabled: change.prayerEnabled ?? prayerEnabled,
    reminderPrompted: (change.reminderPrompted ?? false) || reminderPrompted,
  );
}

/// Some of [NotificationSettings] to change; null fields stay as they are.
class NotificationChange {
  const NotificationChange({
    this.timeZone,
    this.morningEnabled,
    this.morningTime,
    this.eveningEnabled,
    this.eveningTime,
    this.prayerEnabled,
    this.reminderPrompted,
  });

  final String? timeZone;
  final bool? morningEnabled;
  final String? morningTime;
  final bool? eveningEnabled;
  final String? eveningTime;
  final bool? prayerEnabled;

  /// Only true is sent: once asked, the app never asks again.
  final bool? reminderPrompted;

  /// Turns a reminder or prayer notifications on, which needs the phone's permission.
  bool get turnsSomethingOn => morningEnabled == true || eveningEnabled == true || prayerEnabled == true;

  Map<String, Object?> toJson() => {
    'timeZone': ?timeZone,
    'morningEnabled': ?morningEnabled,
    'morningTime': ?morningTime,
    'eveningEnabled': ?eveningEnabled,
    'eveningTime': ?eveningTime,
    'prayerEnabled': ?prayerEnabled,
    if (reminderPrompted == true) 'reminderPrompted': true,
  };
}

/// "07:00" → (7, 0). Falls back to [fallback] when the text is not a time.
(int, int) parseTimeOfDay(String text, (int, int) fallback) {
  final match = RegExp(r'^([01]\d|2[0-3]):([0-5]\d)$').firstMatch(text);
  if (match == null) return fallback;
  return (int.parse(match.group(1)!), int.parse(match.group(2)!));
}

/// (7, 5) → "07:05", the form the API takes.
String formatTimeOfDay(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
