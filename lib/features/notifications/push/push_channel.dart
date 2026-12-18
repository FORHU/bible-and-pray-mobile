import 'dart:async';

/// Whether this phone lets the app show notifications.
enum PushPermission { granted, denied }

/// The phone's side of push notifications: Firebase Cloud Messaging plus the two Android
/// notification channels. An interface so the store can be tested without a phone.
abstract interface class PushChannel {
  /// Sets push up on this phone. False when it can't work here: not Android, or a build without
  /// the Firebase config (`android/app/google-services.json`).
  Future<bool> start();

  /// This phone's push token, or null when push is not available.
  Future<String?> token();

  /// A new token, when Firebase replaces the old one.
  Stream<String> get tokenRefreshes;

  /// Forgets this phone's token, so pushes for the account that signed out stop reaching it.
  Future<void> deleteToken();

  Future<PushPermission> permission();

  /// Shows Android's "Allow notifications?" (Android 13 and later). Earlier Androids allow them.
  Future<PushPermission> requestPermission();

  /// The data of the notification that opened the app from closed, once; null when there was none.
  Future<Map<String, String>?> takeLaunchNotification();

  /// The data of a notification tapped while the app was running.
  Stream<Map<String, String>> get taps;

  /// The phone's time zone, like "Asia/Manila", or null when it can't be read.
  Future<String?> timeZone();

  /// Renames the notification channels after the app's language changed.
  Future<void> renameChannels();
}

/// Push that never works: tests, the web build and iPhone (a later phase).
class NoPushChannel implements PushChannel {
  @override
  Future<bool> start() async => false;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenRefreshes => const Stream.empty();

  @override
  Future<void> deleteToken() async {}

  @override
  Future<PushPermission> permission() async => PushPermission.denied;

  @override
  Future<PushPermission> requestPermission() async => PushPermission.denied;

  @override
  Future<Map<String, String>?> takeLaunchNotification() async => null;

  @override
  Stream<Map<String, String>> get taps => const Stream.empty();

  @override
  Future<String?> timeZone() async => null;

  @override
  Future<void> renameChannels() async {}
}

/// The two Android notification channels' names (reading, prayer) in the app's language. Plain
/// Dart, outside any screen, so kept in step with the ARB catalogs by hand, like the API client's
/// own few messages.
(String, String) notificationChannelNames(String localeCode) => switch (localeCode) {
  'es' => ('Recordatorios de lectura', 'Novedades de oración'),
  'ja' => ('聖書を読むリマインダー', '祈りのお知らせ'),
  'ko' => ('성경 읽기 알림', '기도 소식'),
  'tl' => ('Mga paalala sa pagbasa', 'Balita sa panalangin'),
  _ => ('Reading reminders', 'Prayer updates'),
};
