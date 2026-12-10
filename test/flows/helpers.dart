import 'package:biblenprayer/app/app.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Starts the app on a phone-sized screen with fresh mock services that answer instantly, or
/// with [using] when a test needs different example data.
Future<void> startApp(WidgetTester tester, {bool signedIn = true, Services? using}) async {
  services = using ?? Services.mock(latency: Duration.zero);
  if (signedIn) services.session.signInAsExample();
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const BibleNPrayerApp());
  await settle(tester);
}

/// Lets transitions and microtasks finish. (Not pumpAndSettle: the now-playing equaliser and the
/// recorder never "settle".)
Future<void> settle(WidgetTester tester, [Duration total = const Duration(milliseconds: 900)]) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < total; t += step) {
    await tester.pump(step);
  }
}

Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text).first;
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await settle(tester);
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  await tester.ensureVisible(target);
  await tester.pump();
  await tester.tap(target);
  await settle(tester);
}

/// Test-only: navigates straight to [path] through the router, for a route with no visible nav
/// entry (Points, since the V3 UI revision drops its bottom-bar shortcut but keeps the route).
Future<void> goToRoute(WidgetTester tester, String path) async {
  final context = tester.element(find.byKey(const Key('nav-home')));
  GoRouter.of(context).go(path);
  await settle(tester);
}

/// Taps the mic, "speaks" for [length], and taps it again to stop.
Future<void> recordFor(WidgetTester tester, Duration length) async {
  final mic = find.byKey(const Key('recorder-mic'));
  await tester.ensureVisible(mic);
  await tester.pump();
  await tester.tap(mic);
  await tester.pump();
  await tester.pump(length);
  await tester.tap(mic);
  await settle(tester);
}

/// Types [text] into the text field with key [key].
Future<void> enterField(WidgetTester tester, String key, String text) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}
