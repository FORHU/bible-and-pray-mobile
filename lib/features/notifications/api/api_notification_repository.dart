import '../../../app/api/api_client.dart';
import '../models/notification_settings.dart';
import 'notification_repository.dart';

/// Push notification calls backed by bible-and-pray-api (`/v1/notifications`). Android only for
/// now, so every phone registers as `android`.
class ApiNotificationRepository implements NotificationRepository {
  ApiNotificationRepository(this._client);

  final ApiClient _client;

  @override
  Future<void> registerDevice({required String token, required String locale, String? timeZone}) async {
    await _client.post(
      '/v1/notifications/devices',
      body: {'token': token, 'platform': 'android', 'locale': locale, 'timeZone': ?timeZone},
      auth: true,
    );
  }

  @override
  Future<void> removeDevice(String token) async {
    await _client.delete('/v1/notifications/devices/${Uri.encodeComponent(token)}', auth: true);
  }

  @override
  Future<NotificationSettings> fetchSettings() async =>
      _settings(await _client.get('/v1/notifications/settings', auth: true));

  @override
  Future<NotificationSettings> updateSettings(NotificationChange change) async =>
      _settings(await _client.put('/v1/notifications/settings', body: change.toJson(), auth: true));

  NotificationSettings _settings(Object? body) =>
      NotificationSettings.fromJson(body is Map<String, Object?> ? body : const {});
}
