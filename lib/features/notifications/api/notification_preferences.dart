import 'package:shared_preferences/shared_preferences.dart';

/// What this phone remembers about asking for notification permission.
abstract interface class NotificationPreferences {
  /// True once the app asked for permission after the reader's first prayer request.
  Future<bool> askedAfterPrayerRequest();

  Future<void> rememberAskedAfterPrayerRequest();
}

class MemoryNotificationPreferences implements NotificationPreferences {
  bool _asked = false;

  @override
  Future<bool> askedAfterPrayerRequest() async => _asked;

  @override
  Future<void> rememberAskedAfterPrayerRequest() async => _asked = true;
}

/// On the device (shared preferences).
class DeviceNotificationPreferences implements NotificationPreferences {
  static const _key = 'notifications.askedAfterPrayerRequest';

  @override
  Future<bool> askedAfterPrayerRequest() async => (await SharedPreferences.getInstance()).getBool(_key) ?? false;

  @override
  Future<void> rememberAskedAfterPrayerRequest() async => (await SharedPreferences.getInstance()).setBool(_key, true);
}
