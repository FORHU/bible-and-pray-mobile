import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/circles/views/circle_detail_view.dart';
import 'package:biblenprayer/features/prayers/views/prayers_view.dart';
import 'package:biblenprayer/features/notifications/api/notification_repository.dart';
import 'package:biblenprayer/features/notifications/models/notification_settings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_push_channel.dart';
import 'helpers.dart';

/// Signs Ruth in on a phone where push works, and starts the app.
Future<({MockNotificationRepository api, FakePushChannel phone, MockAuthRepository auth})> _start(
  WidgetTester tester, {
  bool pushWorks = true,
  bool supported = true,
  NotificationSettings settings = const NotificationSettings(),
}) async {
  final auth = MockAuthRepository()..seed(email: 'ruth@example.com', password: 'password1', displayName: 'Ruth Martin');
  final api = MockNotificationRepository()..settings = settings;
  final phone = FakePushChannel(available: pushWorks);
  final using = Services.mock(
    latency: Duration.zero,
    auth: auth,
    notificationRepository: api,
    pushChannel: phone,
    notificationsSupported: supported,
  );
  await using.session.signIn(email: 'ruth@example.com', password: 'password1');
  await startApp(tester, signedIn: false, using: using);
  await services.notifications.start();
  await settle(tester);
  return (api: api, phone: phone, auth: auth);
}

void main() {
  testWidgets('the account sheet shows the notification choices', (tester) async {
    await _start(tester);
    await tapKey(tester, 'top-bar-avatar');

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Morning reading'), findsOneWidget);
    expect(find.text('Evening reading'), findsOneWidget);
    expect(find.text('When someone prays for your request'), findsOneWidget);
    expect(tester.widget<Switch>(find.byKey(const Key('notifications-prayer'))).value, isTrue);
    expect(tester.widget<Switch>(find.byKey(const Key('notifications-morning'))).value, isFalse);
  });

  testWidgets('turning on the morning reminder asks the phone, saves, and shows its time', (tester) async {
    final setup = await _start(tester);
    await tapKey(tester, 'top-bar-avatar');
    expect(setup.phone.permissionRequests, 0, reason: 'never asked at launch');

    await tapKey(tester, 'notifications-morning');

    expect(setup.phone.permissionRequests, 1);
    expect(setup.api.changes.last, {'morningEnabled': true});
    expect(setup.api.registered.single.token, 'token-1');
    expect(find.text('Reminder at 7:00 AM'), findsOneWidget);
  });

  testWidgets('when the phone blocks notifications, the choice is kept and the sheet says so', (tester) async {
    final setup = await _start(tester);
    setup.phone.grantOnRequest = false;
    await tapKey(tester, 'top-bar-avatar');

    await tapKey(tester, 'notifications-evening');

    expect(setup.api.settings.eveningEnabled, isTrue);
    expect(find.text('Notifications are off for this app in your phone\'s settings.'), findsWidgets);
  });

  testWidgets('a build without the Firebase config says notifications are not available', (tester) async {
    await _start(tester, pushWorks: false);
    await tapKey(tester, 'top-bar-avatar');
    expect(find.byKey(const Key('notifications-unavailable')), findsOneWidget);
    expect(find.byKey(const Key('notifications-morning')), findsNothing);
  });

  testWidgets('phones without notifications and the example account show no section', (tester) async {
    await _start(tester, supported: false);
    await tapKey(tester, 'top-bar-avatar');
    expect(find.byKey(const Key('notifications-section')), findsNothing);
  });

  testWidgets('the example account has no notifications', (tester) async {
    await startApp(
      tester,
      using: Services.mock(latency: Duration.zero, pushChannel: FakePushChannel(), notificationsSupported: true),
    );
    await tapKey(tester, 'top-bar-avatar');
    expect(find.byKey(const Key('notifications-section')), findsNothing);
  });

  testWidgets('signing out tells the API to forget this phone', (tester) async {
    final setup = await _start(tester);
    setup.phone.granted = true;
    await services.notifications.syncDevice();
    await tapKey(tester, 'top-bar-avatar');

    await tapKey(tester, 'account-sign-out');

    expect(setup.api.removed, ['token-1']);
    expect(setup.phone.tokenDeletes, 1);
    expect(setup.auth.signOutCalls, 1);
  });

  testWidgets('after the first chapter, reading reminders are offered once', (tester) async {
    final setup = await _start(tester);
    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');
    await tapKey(tester, 'chapter-1');

    await tapKey(tester, 'mark-read');
    expect(find.text('Want a reminder to read?'), findsOneWidget);
    await tapKey(tester, 'reminder-offer-yes');

    expect(setup.api.settings.morningEnabled, isTrue);
    expect(setup.api.settings.eveningEnabled, isTrue);
    expect(setup.api.settings.reminderPrompted, isTrue);

    await tapKey(tester, 'mark-read'); // unmark
    await tapKey(tester, 'mark-read'); // and mark again
    expect(find.text('Want a reminder to read?'), findsNothing);
  });

  testWidgets('"Not now" also stops the offer coming back', (tester) async {
    final setup = await _start(tester);
    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');
    await tapKey(tester, 'chapter-1');

    await tapKey(tester, 'mark-read');
    await tapKey(tester, 'reminder-offer-no');

    expect(setup.api.settings.anyReminder, isFalse);
    expect(setup.api.settings.reminderPrompted, isTrue);
    expect(setup.phone.permissionRequests, 0);
  });

  testWidgets('tapping a reading reminder opens that chapter', (tester) async {
    final setup = await _start(tester);
    setup.phone.tap({'type': 'reading', 'book': 'genesis', 'chapter': '2'});
    await settle(tester);
    expect(find.byKey(const Key('mark-read')), findsOneWidget);
    expect(find.textContaining('Genesis'), findsWidgets);
  });

  testWidgets('tapping a circle prayer opens that circle on Prayers', (tester) async {
    final setup = await _start(tester);
    setup.phone.tap({'type': 'circle_prayer', 'circleId': 'c1', 'requestId': 'x'});
    await settle(tester);
    final view = tester.widget<CircleDetailView>(find.byType(CircleDetailView));
    expect(view.circleId, 'c1');
    expect(view.openPrayers, isTrue);
    expect(find.byKey(const Key('circle-prayer-search')), findsOneWidget);
  });

  testWidgets('tapping a prayer notification opens the Prayer Wall', (tester) async {
    final setup = await _start(tester);
    setup.phone.tap({'type': 'prayer', 'requestId': 'r1'});
    await settle(tester);
    expect(find.byType(PrayersView), findsOneWidget);
  });
}
