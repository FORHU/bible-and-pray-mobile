import 'package:biblenprayer/app/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../flows/helpers.dart';

void main() {
  setUp(() {
    services = Services.mock(latency: Duration.zero);
  });

  testWidgets('a chapter number sits on a tight line height, not an inflated one', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'nav-bible');
    await tapKey(tester, 'book-genesis');

    final text = tester.widget<Text>(
      find.descendant(of: find.byKey(const Key('chapter-1')), matching: find.text('1')),
    );

    // A paragraph line height (the ambient default) reserves far more than the font size; a
    // digit meant to sit dead-center in its tile needs a line height close to 1.
    expect(text.style?.height, 1, reason: 'an inflated line height pushes the digit off-center in its tile');
  });
}
