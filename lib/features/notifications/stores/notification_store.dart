import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../app/api/api_exception.dart';
import '../api/notification_preferences.dart';
import '../api/notification_repository.dart';
import '../models/notification_settings.dart';
import '../push/push_channel.dart';

/// Push notifications on this phone: reading reminders and "someone prayed for your request".
///
/// The API decides what to send and when; this store registers the phone for the signed-in
/// account, keeps your choices, asks Android for permission at the right moments (turning a
/// notification on, after your first prayer request, never at launch), and hands a tapped
/// notification to the app to open.
class NotificationStore extends ChangeNotifier {
  NotificationStore({
    required this._repository,
    required this._channel,
    required this._account,
    required this._localeCode,
    required this.supported,
    NotificationPreferences? preferences,
  }) : _preferences = preferences ?? MemoryNotificationPreferences();

  final NotificationRepository _repository;
  final PushChannel _channel;
  final NotificationPreferences _preferences;

  /// The signed-in account's id; null when signed out or on the example reader.
  final String? Function() _account;
  final String Function() _localeCode;

  /// Whether this kind of phone gets notifications at all (Android for now).
  final bool supported;

  bool _pushWorks = false;
  PushPermission _permission = PushPermission.denied;
  NotificationSettings? _settings;
  bool _loading = false;
  Object? _error;

  /// Whose settings these are, and which token the API has for this phone.
  String? _loadedFor;
  String? _registeredToken;

  Future<void>? _starting;
  final _subscriptions = <StreamSubscription<Object?>>[];

  void Function(Map<String, String> data)? _opener;
  Map<String, String>? _pendingOpen;

  /// The Notifications section shows for a signed-in account on a supported phone.
  bool get offered => supported && _account() != null;

  /// Push is set up on this phone (a build with the Firebase config, on Android).
  bool get pushWorks => _pushWorks;

  /// Android lets the app show notifications.
  bool get allowedOnPhone => _permission == PushPermission.granted;

  NotificationSettings? get settings => _settings;
  bool get loading => _loading;
  Object? get error => _error;

  /// Once, at launch: sets push up and catches the notification that opened the app, if any.
  Future<void> start() => _starting ??= _start();

  Future<void> _start() async {
    _pushWorks = await _channel.start();
    if (!_pushWorks) return;
    _permission = await _channel.permission();
    _subscriptions
      ..add(_channel.tokenRefreshes.listen((_) => unawaited(syncDevice())))
      ..add(_channel.taps.listen(_open));
    final launch = await _channel.takeLaunchNotification();
    if (launch != null) _open(launch);
    notifyListeners();
    await syncDevice();
  }

  /// The app's way to open a tapped notification. Taps wait here until it is set and someone
  /// is signed in.
  void attachOpener(void Function(Map<String, String> data) opener) {
    _opener = opener;
    _flushOpen();
  }

  void _open(Map<String, String> data) {
    _pendingOpen = data;
    _flushOpen();
  }

  void _flushOpen() {
    final data = _pendingOpen;
    final opener = _opener;
    if (data == null || opener == null || _account() == null) return;
    _pendingOpen = null;
    opener(data);
  }

  /// Called whenever the session changes: another account loads its own settings and registers
  /// this phone for itself; signing out forgets the settings.
  Future<void> accountChanged() async {
    final who = _account();
    if (who == _loadedFor) {
      _flushOpen();
      return;
    }
    _loadedFor = who;
    _settings = null;
    _error = null;
    _registeredToken = null;
    _registeredAs = null;
    notifyListeners();
    if (who == null) return;
    await start();
    _flushOpen();
    await Future.wait([load(), syncDevice()]);
  }

  Future<void> load() async {
    final who = _account();
    if (who == null || !supported) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final settings = await _repository.fetchSettings();
      if (_account() == who) _settings = settings;
    } catch (error) {
      if (_account() == who) _error = error;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Tells the API which account this phone belongs to, in which language and time zone. Only
  /// when Android allows notifications: otherwise nothing would arrive anyway. Calls run one at a
  /// time, and nothing is sent when the API already has the same details. Never throws.
  Future<void> syncDevice() => _syncing = _syncing.then((_) => _syncNow());

  Future<void> _syncing = Future.value();

  /// Account, token, language and time zone as last registered.
  String? _registeredAs;

  Future<void> _syncNow() async {
    final who = _account();
    if (!_pushWorks || who == null) return;
    try {
      _permission = await _channel.permission();
      if (_permission != PushPermission.granted) return;
      final token = await _channel.token();
      if (token == null) return;
      final locale = _localeCode();
      final timeZone = await _channel.timeZone();
      final details = [who, token, locale, timeZone].join('|');
      if (details == _registeredAs) return;
      await _repository.registerDevice(token: token, locale: locale, timeZone: timeZone);
      if (_account() != who) return;
      _registeredToken = token;
      _registeredAs = details;
    } on ApiException catch (error) {
      debugPrint('Could not register this phone for notifications: ${error.message}');
    } catch (error) {
      debugPrint('Could not register this phone for notifications: $error');
    }
  }

  /// Before signing out: the API forgets this phone, and Firebase gives it a new token, so the
  /// next account to sign in here doesn't get the last one's notifications. Never throws.
  Future<void> beforeSignOut() async {
    final token = _registeredToken;
    _registeredToken = null;
    _registeredAs = null;
    if (token != null) {
      try {
        await _repository.removeDevice(token);
      } on ApiException {
        // Best effort: deleting the token below stops the pushes anyway.
      }
    }
    if (_pushWorks) await _channel.deleteToken();
  }

  /// The app's language changed: notifications follow it.
  Future<void> languageChanged() async {
    await _channel.renameChannels();
    await syncDevice();
  }

  /// Changes your choices. Turning something on asks Android for permission first if needed.
  /// Returns false when Android still blocks notifications for the app, so the caller can say
  /// so; the choice is saved either way. Throws the API's refusal.
  Future<bool> change(NotificationChange change) async {
    var allowed = true;
    if (change.turnsSomethingOn && _pushWorks) {
      _permission = await _channel.permission();
      if (_permission != PushPermission.granted) _permission = await _channel.requestPermission();
      allowed = _permission == PushPermission.granted;
      if (allowed) await syncDevice();
    }
    final who = _account();
    final saved = await _repository.updateSettings(change);
    if (_account() == who) {
      _settings = saved;
      notifyListeners();
    }
    return allowed;
  }

  /// After your first chapter: offer reading reminders, once, if none is on.
  bool get shouldOfferReminders {
    final settings = _settings;
    return offered && settings != null && !settings.reminderPrompted && !settings.anyReminder;
  }

  /// Your answer to that offer. Yes turns on both reminders at their usual times.
  Future<bool> answerReminderOffer({required bool yes}) => change(
    NotificationChange(morningEnabled: yes ? true : null, eveningEnabled: yes ? true : null, reminderPrompted: true),
  );

  /// After you post your first prayer request: prayer notifications are on by default, so this
  /// is the moment to ask Android, once per phone.
  Future<void> askAfterPrayerRequest() async {
    if (!_pushWorks || _account() == null) return;
    _permission = await _channel.permission();
    if (_permission == PushPermission.granted) return;
    if (await _preferences.askedAfterPrayerRequest()) return;
    await _preferences.rememberAskedAfterPrayerRequest();
    _permission = await _channel.requestPermission();
    notifyListeners();
    await syncDevice();
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }
}
