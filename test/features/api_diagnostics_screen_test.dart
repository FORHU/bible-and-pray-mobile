import 'package:biblenprayer/app/api/api_diagnostics.dart';
import 'package:biblenprayer/features/auth/sheets/api_diagnostics_screen.dart';
import 'package:biblenprayer/l10n/gen/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('diagnostics action is absent outside diagnostic builds', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ApiDiagnosticsAction(enabled: false, onPressed: () {}),
        ),
      ),
    );

    expect(find.text('Diagnostics'), findsNothing);
  });

  testWidgets('diagnostics action is visible in diagnostic builds', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ApiDiagnosticsAction(enabled: true, onPressed: () {}),
        ),
      ),
    );

    expect(find.text('Diagnostics'), findsOneWidget);
  });

  testWidgets('diagnostic screen is unavailable outside diagnostic builds', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: ApiDiagnosticsScreen(enabled: false)),
    );

    expect(
      find.text('Diagnostics are unavailable in this build.'),
      findsOneWidget,
    );
    expect(find.text('Share Diagnostics'), findsNothing);
  });

  testWidgets('view, copy, share and clear use only sanitized entries', (
    tester,
  ) async {
    final diagnostics = ApiDiagnosticCollector()
      ..recordResponse(
        method: 'POST',
        url: 'https://api.biblenpray.com/api/v1/prayers/requests/voice?title=private+prayer&category=health',
        statusCode: 404,
      );
    String? copied;
    String? shared;

    await tester.pumpWidget(
      MaterialApp(
        home: ApiDiagnosticsScreen(
          collector: diagnostics,
          enabled: true,
          onCopy: (text) async => copied = text,
          onShare: (text) async => shared = text,
        ),
      ),
    );

    await tester.tap(find.text('View captured entries'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('/api/v1/prayers/requests/voice'),
      findsOneWidget,
    );
    expect(find.textContaining('-> 404'), findsOneWidget);

    await tester.tap(find.text('Copy Diagnostics'));
    await tester.pump();
    await tester.tap(find.text('Share Diagnostics'));
    await tester.pump();

    for (final text in [copied, shared]) {
      expect(text, contains('POST'));
      expect(text, contains('-> 404'));
      expect(text, isNot(contains('private prayer')));
      expect(text, isNot(contains('health')));
    }

    await tester.tap(find.text('Clear History'));
    await tester.pump();
    expect(diagnostics.entries, isEmpty);
    expect(find.text('No requests captured yet.'), findsOneWidget);
  });
}
