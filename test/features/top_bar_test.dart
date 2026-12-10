import 'package:biblenprayer/app/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../flows/helpers.dart';

void main() {
  setUp(() {
    services = Services.mock(latency: Duration.zero);
  });

  testWidgets('the region button badge sits outside the circular flag clip', (tester) async {
    await startApp(tester);

    final badge = find.descendant(of: find.byKey(const Key('top-bar-region')), matching: find.text('EN'));
    expect(badge, findsOneWidget, reason: 'the language badge must still be present, not clipped away');

    final outerStack = tester.widget<Stack>(find.ancestor(of: badge, matching: find.byType(Stack)).first);
    expect(
      outerStack.clipBehavior,
      Clip.none,
      reason: 'the badge sits partly outside the circular flag background; its Stack must not clip',
    );
  });
}
