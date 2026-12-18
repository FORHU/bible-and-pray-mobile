import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/notifications/api/notification_preferences.dart';
import 'package:biblenprayer/features/notifications/api/notification_repository.dart';
import 'package:biblenprayer/features/notifications/models/notification_settings.dart';
import 'package:biblenprayer/features/notifications/stores/notification_store.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_push_channel.dart';

class _FailingRepository extends MockNotificationRepository {
  bool failRegister = false;
  bool failFetch = false;

  @override
  Future<void> registerDevice({required String token, required String locale, String? timeZone}) {
    if (failRegister) throw const NetworkError('offline');
    return super.registerDevice(token: token, locale: locale, timeZone: timeZone);
  }

  @override
  Future<NotificationSettings> fetchSettings() {
    if (failFetch) throw const NetworkError('offline');
    return super.fetchSettings();
  }
}

void main() {
  late _FailingRepository repository;
  late FakePushChannel channel;
  late MemoryNotificationPreferences preferences;
  String? account;
  var language = 'en';

  NotificationStore build({bool supported = true}) => NotificationStore(
    repository: repository,
    channel: channel,
    account: () => account,
    localeCode: () => language,
    supported: supported,
    preferences: preferences,
  );

  setUp(() {
    repository = _FailingRepository();
    channel = FakePushChannel();
    preferences = MemoryNotificationPreferences();
    account = null;
    language = 'en';
  });

  test('is offered only to a signed-in account on a supported phone', () {
    final store = build();
    expect(store.offered, isFalse);
    account = 'user-1';
    expect(store.offered, isTrue);
    expect(build(supported: false).offered, isFalse);
  });

  test('never asks for permission at launch', () async {
    account = 'user-1';
    final store = build();
    await store.start();
    await store.accountChanged();
    expect(channel.permissionRequests, 0);
    expect(repository.registered, isEmpty, reason: 'nothing would arrive without permission');
    expect(store.pushWorks, isTrue);
    expect(store.settings, isNotNull);
  });

  test('registers the phone with its language and time zone once Android allows it', () async {
    channel.granted = true;
    language = 'ko';
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    expect(repository.registered.single, (token: 'token-1', locale: 'ko', timeZone: 'Asia/Manila'));
  });

  test('a new token from Firebase is registered again', () async {
    channel.granted = true;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    channel.refreshToken('token-9');
    await pumpEventQueue();
    expect(repository.registered.map((r) => r.token), ['token-1', 'token-9']);
  });

  test('a failed registration is not an error for the user', () async {
    channel.granted = true;
    repository.failRegister = true;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    expect(store.error, isNull);
  });

  test('without the Firebase config, nothing is registered and the section says so', () async {
    channel
      ..available = false
      ..granted = true;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    expect(store.pushWorks, isFalse);
    expect(repository.registered, isEmpty);
  });

  test('turning a reminder on asks Android first, then saves', () async {
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    final allowed = await store.change(const NotificationChange(morningEnabled: true));
    expect(allowed, isTrue);
    expect(channel.permissionRequests, 1);
    expect(store.settings!.morningEnabled, isTrue);
    expect(repository.registered.single.token, 'token-1');
  });

  test('when Android still says no, the choice is saved and the caller is told', () async {
    channel.grantOnRequest = false;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    final allowed = await store.change(const NotificationChange(eveningEnabled: true));
    expect(allowed, isFalse);
    expect(store.settings!.eveningEnabled, isTrue);
    expect(store.allowedOnPhone, isFalse);
  });

  test('turning something off never asks Android', () async {
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    await store.change(const NotificationChange(prayerEnabled: false));
    expect(channel.permissionRequests, 0);
    expect(store.settings!.prayerEnabled, isFalse);
  });

  test('a load failure is kept so the section can offer to try again', () async {
    repository.failFetch = true;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    expect(store.error, isA<NetworkError>());
    repository.failFetch = false;
    await store.load();
    expect(store.error, isNull);
    expect(store.settings, isNotNull);
  });

  test('reading reminders are offered once, after the first chapter', () async {
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    expect(store.shouldOfferReminders, isTrue);
    await store.answerReminderOffer(yes: false);
    expect(store.shouldOfferReminders, isFalse);
    expect(store.settings!.anyReminder, isFalse);
    expect(repository.changes.single, {'reminderPrompted': true});
  });

  test('yes to the offer turns on both reminders', () async {
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    await store.answerReminderOffer(yes: true);
    expect(store.settings!.morningEnabled, isTrue);
    expect(store.settings!.eveningEnabled, isTrue);
    expect(store.shouldOfferReminders, isFalse);
  });

  test('no offer when a reminder is already on', () async {
    repository.settings = const NotificationSettings(eveningEnabled: true);
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    expect(store.shouldOfferReminders, isFalse);
  });

  test('asks once per phone after the first prayer request', () async {
    channel.grantOnRequest = false;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    await store.askAfterPrayerRequest();
    await store.askAfterPrayerRequest();
    expect(channel.permissionRequests, 1);
    expect(await preferences.askedAfterPrayerRequest(), isTrue);
  });

  test('does not ask after a prayer request when already allowed', () async {
    channel.granted = true;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    await store.askAfterPrayerRequest();
    expect(channel.permissionRequests, 0);
  });

  test('signing out removes this phone and gets a new token for the next account', () async {
    channel.granted = true;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    await store.beforeSignOut();
    expect(repository.removed, ['token-1']);
    expect(channel.tokenDeletes, 1);

    account = 'user-2';
    await store.accountChanged();
    expect(repository.registered.last.token, 'token-2');
  });

  test('a tap waits until the app can open it and someone is signed in', () async {
    channel.launch = {'type': 'prayer', 'requestId': 'r1'};
    final store = build();
    final opened = <Map<String, String>>[];
    await store.start();
    store.attachOpener(opened.add);
    expect(opened, isEmpty, reason: 'nobody signed in yet');

    account = 'user-1';
    await store.accountChanged();
    expect(opened.single, {'type': 'prayer', 'requestId': 'r1'});

    channel.tap({'type': 'reading'});
    await pumpEventQueue();
    expect(opened.last, {'type': 'reading'});
  });

  test('a language change renames the channels and tells the API', () async {
    channel.granted = true;
    account = 'user-1';
    final store = build();
    await store.accountChanged();
    language = 'es';
    await store.languageChanged();
    expect(channel.renames, 1);
    expect(repository.registered.last.locale, 'es');
  });
}
