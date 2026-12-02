import 'package:flutter_test/flutter_test.dart';

import 'flows/helpers.dart';

void main() {
  testWidgets('the app starts on the welcome screen when signed out', (tester) async {
    await startApp(tester, signedIn: false);

    expect(find.text('Read the Word together'), findsOneWidget);
    expect(find.text('One verse, one voice. Prayer you can hear.'), findsOneWidget);
  });
}
