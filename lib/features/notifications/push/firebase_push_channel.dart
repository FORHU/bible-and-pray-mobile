import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';

import 'push_channel.dart';

/// Android notification channels. The ids match what the API sends (`channel_id`); the names are
/// what Android shows in the app's notification settings, so readers can turn each off there.
class PushChannels {
  static const reading = 'reading_reminders';
  static const prayer = 'prayer_updates';
}

/// Push on Android through Firebase Cloud Messaging.
///
/// Uses FCM registration tokens (`getToken`, `onTokenRefresh`, `deleteToken`), which the API
/// sends to with the HTTP v1 `token` field. firebase_messaging 17 marks them deprecated in favour
/// of the newer registration by installation id, which is off by default and would need the API
/// to change how it addresses phones; the token API keeps working until then.
///
/// Firebase reads its config from `android/app/google-services.json` (applied by the
/// google-services Gradle plugin only when that file exists). Without it [start] returns false and
/// the app works as before, with no notifications.
///
/// Notifications that arrive while the app is closed or in the background are shown by Android
/// itself. While the app is open, Firebase shows nothing, so this shows them with
/// flutter_local_notifications in the same channel.
class FirebasePushChannel implements PushChannel {
  FirebasePushChannel({required this.channelNames});

  /// The two channels' names in the app's language: (reading, prayer).
  final (String, String) Function() channelNames;

  final _local = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<Map<String, String>>.broadcast();
  bool _started = false;
  bool _available = false;
  Map<String, String>? _launch;

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<bool> start() async {
    if (_started) return _available;
    _started = true;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      await Firebase.initializeApp();
    } catch (error) {
      debugPrint('Push notifications are off: Firebase is not configured in this build ($error).');
      return false;
    }
    try {
      await _local.initialize(
        settings: const InitializationSettings(android: AndroidInitializationSettings('ic_notification')),
        onDidReceiveNotificationResponse: (response) {
          final data = _decode(response.payload);
          if (data != null) _taps.add(data);
        },
      );
      await createChannels();
      final launchedLocal = await _local.getNotificationAppLaunchDetails();
      if (launchedLocal?.didNotificationLaunchApp ?? false) {
        _launch = _decode(launchedLocal!.notificationResponse?.payload);
      }
      final launchedPush = await _messaging.getInitialMessage();
      if (launchedPush != null) _launch = _strings(launchedPush.data);
      FirebaseMessaging.onMessageOpenedApp.listen((message) => _taps.add(_strings(message.data)));
      FirebaseMessaging.onMessage.listen(_showWhileOpen);
      _available = true;
    } catch (error) {
      debugPrint('Push notifications are off: $error');
    }
    return _available;
  }

  @override
  Future<void> renameChannels() async {
    if (_available) await createChannels();
  }

  /// Creates (or renames, after a language change) the two channels. Android keeps each
  /// channel's on/off and sound as the reader set them.
  Future<void> createChannels() async {
    final android = _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final (reading, prayer) = channelNames();
    await android?.createNotificationChannel(
      AndroidNotificationChannel(PushChannels.reading, reading, importance: Importance.defaultImportance),
    );
    await android?.createNotificationChannel(
      AndroidNotificationChannel(PushChannels.prayer, prayer, importance: Importance.high),
    );
  }

  Future<void> _showWhileOpen(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;
    final data = _strings(message.data);
    final prayer = data['type'] == 'prayer' || data['type'] == 'circle_prayer';
    final channel = notification.android?.channelId ?? (prayer ? PushChannels.prayer : PushChannels.reading);
    final (reading, prayerName) = channelNames();
    // The same tag as the API's push, so a newer summary replaces the older one.
    final tag = prayer ? 'prayer-${data['requestId']}' : 'reading-reminder';
    await _local.show(
      id: tag.hashCode,
      title: notification.title,
      body: notification.body,
      payload: jsonEncode(data),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel,
          channel == PushChannels.prayer ? prayerName : reading,
          icon: 'ic_notification',
          tag: tag,
          importance: prayer ? Importance.high : Importance.defaultImportance,
        ),
      ),
    );
  }

  @override
  Future<String?> token() async {
    if (!_available) return null;
    try {
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } catch (error) {
      debugPrint('Could not read the push token: $error');
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefreshes => _available ? _messaging.onTokenRefresh : const Stream.empty();

  @override
  Future<void> deleteToken() async {
    if (!_available) return;
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } catch (error) {
      debugPrint('Could not delete the push token: $error');
    }
  }

  @override
  Future<PushPermission> permission() async {
    if (!_available) return PushPermission.denied;
    final settings = await _messaging.getNotificationSettings();
    return _permission(settings.authorizationStatus);
  }

  @override
  Future<PushPermission> requestPermission() async {
    if (!_available) return PushPermission.denied;
    final settings = await _messaging.requestPermission();
    return _permission(settings.authorizationStatus);
  }

  PushPermission _permission(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized || status == AuthorizationStatus.provisional
      ? PushPermission.granted
      : PushPermission.denied;

  @override
  Future<Map<String, String>?> takeLaunchNotification() async {
    final data = _launch;
    _launch = null;
    return data;
  }

  @override
  Stream<Map<String, String>> get taps => _taps.stream;

  @override
  Future<String?> timeZone() async {
    try {
      return (await FlutterTimezone.getLocalTimezone()).identifier;
    } catch (_) {
      return null;
    }
  }

  static Map<String, String> _strings(Map<String, dynamic> data) => {
    for (final MapEntry(:key, :value) in data.entries)
      if (value != null) key: '$value',
  };

  static Map<String, String>? _decode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final decoded = jsonDecode(payload);
      return decoded is Map ? {for (final e in decoded.entries) '${e.key}': '${e.value}'} : null;
    } catch (_) {
      return null;
    }
  }
}
