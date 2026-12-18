import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

/// A recording that hasn't been sent is never lost by accident: every way of closing the sheet
/// (the close button, tapping outside, dragging it down, Android's back gesture) first asks
/// "Discard this recording?". With nothing recorded, or once it's sent, the sheet closes at once.
void main() {
  const request = 'Healing for my 6-year-old daughter';
  const question = 'Discard this recording?';

  Future<void> openPrayFor(WidgetTester tester, {bool tall = false}) async {
    await startApp(tester);
    // A tall screen fits the whole sheet, so a drag moves the sheet rather than scrolling it.
    if (tall) tester.view.physicalSize = const Size(1170, 6000);
    await tapKey(tester, 'nav-prayers');
    await tapText(tester, request);
    expect(find.text('Pray for them'), findsOneWidget);
  }

  Future<void> tapClose(WidgetTester tester) async {
    final close = find.bySemanticsLabel('Close').last;
    await tester.ensureVisible(close);
    await tester.pump();
    await tester.tap(close);
    await settle(tester);
  }

  void expectSheetOpenWithTake() {
    expect(find.text(question), findsNothing);
    expect(find.text('Pray for them'), findsOneWidget);
    expect(find.text('Send my prayer'), findsOneWidget);
  }

  void expectSheetClosed() {
    expect(find.text(question), findsNothing);
    expect(find.text('Pray for them'), findsNothing);
  }

  testWidgets('with nothing recorded, the close button closes at once', (tester) async {
    await openPrayFor(tester);
    await tapClose(tester);
    expectSheetClosed();
  });

  testWidgets('the close button asks first; Keep it leaves the take, Discard closes', (tester) async {
    await openPrayFor(tester);
    await recordFor(tester, const Duration(seconds: 3));

    await tapClose(tester);
    expect(find.text(question), findsOneWidget);
    await tapKey(tester, 'recording-keep');
    expectSheetOpenWithTake();

    await tapClose(tester);
    await tapKey(tester, 'recording-discard');
    expectSheetClosed();
  });

  testWidgets('Android back asks first', (tester) async {
    await openPrayFor(tester);
    await recordFor(tester, const Duration(seconds: 3));
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(question), findsOneWidget);
    await tapKey(tester, 'recording-discard');
    expectSheetClosed();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('tapping outside the sheet asks first', (tester) async {
    await openPrayFor(tester);
    await recordFor(tester, const Duration(seconds: 3));
    await tester.tapAt(const Offset(200, 20));
    await settle(tester);
    expect(find.text(question), findsOneWidget);
    await tapKey(tester, 'recording-keep');
    expectSheetOpenWithTake();
  });

  testWidgets('dragging the sheet down asks first instead of closing it', (tester) async {
    await openPrayFor(tester, tall: true);
    await recordFor(tester, const Duration(seconds: 3));
    final header = find.text('Pray for them');
    await tester.ensureVisible(header);
    await tester.pump();
    await tester.fling(header, const Offset(0, 400), 1500);
    await settle(tester);
    expect(find.text(question), findsOneWidget);
    await tapKey(tester, 'recording-keep');
    expectSheetOpenWithTake();
  });

  testWidgets('while still recording, closing asks first and discarding stops the microphone', (tester) async {
    await openPrayFor(tester);
    final mic = find.byKey(const Key('recorder-mic'));
    await tester.ensureVisible(mic);
    await tester.pump();
    await tester.tap(mic);
    await tester.pump(const Duration(seconds: 2));

    await tapClose(tester);
    expect(find.text(question), findsOneWidget);
    await tapKey(tester, 'recording-discard');
    expectSheetClosed();
  });

  testWidgets('once the prayer is sent, Done closes without asking', (tester) async {
    await openPrayFor(tester);
    await recordFor(tester, const Duration(seconds: 3));
    await tapText(tester, 'Send my prayer');
    expect(find.text('Prayer sent'), findsOneWidget);
    await tapText(tester, 'Done');
    expect(find.text(question), findsNothing);
    expect(find.text('Prayer sent'), findsNothing);
  });

  testWidgets('a verse recording asks first too', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');
    await tapKey(tester, 'chapter-1');
    await tapText(tester, 'Voice Genesis 1:12');
    await recordFor(tester, const Duration(seconds: 3));
    await tapClose(tester);
    expect(find.text(question), findsOneWidget);
    await tapKey(tester, 'recording-discard');
    expect(find.text('This verse is yours to voice.'), findsNothing);
  });
}
