import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  testWidgets('a saved session shows the loading screen, then Home', (tester) async {
    final repo = MockAuthRepository(latency: const Duration(seconds: 3));
    final tokens = MemoryTokenStore(repo.seed(email: 'ruth@example.com', password: 'password1'));
    final using = Services.mock(latency: Duration.zero, auth: repo, tokens: tokens);
    using.session.restore();

    await startApp(tester, signedIn: false, using: using);
    expect(find.byKey(const Key('loading-view')), findsOneWidget);
    expect(find.text('Read the Word together'), findsNothing);

    await settle(tester, const Duration(seconds: 7));
    expect(find.text('Today’s journey'), findsOneWidget);
  });
}
