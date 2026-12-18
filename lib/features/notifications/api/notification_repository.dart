import '../models/notification_settings.dart';

/// The API side of push notifications: which phones belong to you, and your choices.
abstract interface class NotificationRepository {
  /// Registers (or refreshes) this phone's push token for the signed-in account.
  Future<void> registerDevice({required String token, required String locale, String? timeZone});

  /// Forgets this phone's push token, e.g. before signing out.
  Future<void> removeDevice(String token);

  Future<NotificationSettings> fetchSettings();

  Future<NotificationSettings> updateSettings(NotificationChange change);
}

/// Example data, for tests and the example reader: remembers everything in memory.
class MockNotificationRepository implements NotificationRepository {
  MockNotificationRepository({this.latency = Duration.zero});

  final Duration latency;
  NotificationSettings settings = const NotificationSettings();

  /// Registered tokens, newest last, with the language and time zone they came with.
  final registered = <({String token, String locale, String? timeZone})>[];
  final removed = <String>[];
  final changes = <Map<String, Object?>>[];

  Future<void> _wait() => latency == Duration.zero ? Future.value() : Future.delayed(latency);

  @override
  Future<void> registerDevice({required String token, required String locale, String? timeZone}) async {
    await _wait();
    registered.add((token: token, locale: locale, timeZone: timeZone));
    if (timeZone != null) settings = settings.apply(NotificationChange(timeZone: timeZone));
  }

  @override
  Future<void> removeDevice(String token) async {
    await _wait();
    removed.add(token);
  }

  @override
  Future<NotificationSettings> fetchSettings() async {
    await _wait();
    return settings;
  }

  @override
  Future<NotificationSettings> updateSettings(NotificationChange change) async {
    await _wait();
    changes.add(change.toJson());
    return settings = settings.apply(change);
  }
}
