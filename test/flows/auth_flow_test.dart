import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/app/services.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/sheets/edit_profile_sheet.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/auth/sheets/account_sheet.dart';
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

  Future<MockAuthRepository> startSignedOut(WidgetTester tester) async {
    final repo = MockAuthRepository();
    await startApp(tester, signedIn: false, using: Services.mock(latency: Duration.zero, auth: repo));
    return repo;
  }

  testWidgets('the sheet checks the fields before sending', (tester) async {
    await startSignedOut(tester);
    await tapText(tester, 'Create new account');

    await tapKey(tester, 'auth-submit');
    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await enterField(tester, 'auth-email', 'ruth@');
    await enterField(tester, 'auth-password', 'short');
    await tapKey(tester, 'auth-submit');
    expect(find.text('That doesn’t look like an email.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(find.text('Read the Word together'), findsOneWidget);
  });

  testWidgets('a taken email offers to sign in instead, keeping the email', (tester) async {
    final repo = await startSignedOut(tester);
    repo.seed(email: 'ruth@example.com', password: 'password1');

    await tapText(tester, 'Create new account');
    await enterField(tester, 'auth-email', 'ruth@example.com');
    await enterField(tester, 'auth-password', 'password1');
    await tapKey(tester, 'auth-submit');
    expect(find.text('That email already has an account.'), findsOneWidget);

    await tapText(tester, 'Sign in instead');
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('ruth@example.com'), findsOneWidget);

    await tapKey(tester, 'auth-submit');
    expect(find.text('Today’s journey'), findsOneWidget);
  });

  testWidgets('a wrong password says so and stays on the sheet', (tester) async {
    final repo = await startSignedOut(tester);
    repo.seed(email: 'ruth@example.com', password: 'password1');

    await tapText(tester, 'I already have an account');
    await enterField(tester, 'auth-email', 'ruth@example.com');
    await enterField(tester, 'auth-password', 'wrong-password');
    await tapKey(tester, 'auth-submit');

    expect(find.text('Wrong email or password.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('an unreachable server says so', (tester) async {
    final repo = await startSignedOut(tester);
    repo.failNext = const NetworkError('Connection refused');

    await tapText(tester, 'I already have an account');
    await enterField(tester, 'auth-email', 'ruth@example.com');
    await enterField(tester, 'auth-password', 'password1');
    await tapKey(tester, 'auth-submit');

    expect(find.text('Can’t reach BibleNPrayer. Check your connection.'), findsOneWidget);
  });

  testWidgets('the footer link switches between creating an account and signing in', (tester) async {
    await startSignedOut(tester);
    await tapText(tester, 'Create new account');
    expect(find.text('Create your account'), findsOneWidget);

    await tapText(tester, 'Have an account? Sign in');
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const Key('auth-name')), findsNothing);

    await tapText(tester, 'New here? Create an account');
    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('tapping the avatar shows the account and signs out', (tester) async {
    final repo = MockAuthRepository()..seed(email: 'ruth@example.com', password: 'password1', displayName: 'Ruth Martin');
    final using = Services.mock(latency: Duration.zero, auth: repo);
    await using.session.signIn(email: 'ruth@example.com', password: 'password1');
    await startApp(tester, signedIn: false, using: using);

    await tapKey(tester, 'top-bar-avatar');
    final sheet = find.byType(AccountSheet);
    expect(find.descendant(of: sheet, matching: find.text('Ruth Martin')), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text('ruth@example.com')), findsOneWidget);

    await tapKey(tester, 'account-sign-out');
    expect(find.text('Read the Word together'), findsOneWidget);
    expect(repo.signOutCalls, 1);
  });

  testWidgets('the example account can sign out too', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'top-bar-avatar');
    expect(find.text('Example account'), findsOneWidget);

    await tapKey(tester, 'account-sign-out');
    expect(find.text('Read the Word together'), findsOneWidget);
  });

  testWidgets('the example account has no edit-profile option', (tester) async {
    await startApp(tester);
    await tapKey(tester, 'top-bar-avatar');
    expect(find.byKey(const Key('account-edit-profile')), findsNothing);
  });

  testWidgets('editing the profile updates what the account sheet shows', (tester) async {
    final repo = MockAuthRepository()..seed(email: 'ruth@example.com', password: 'password1', displayName: 'Ruth Martin');
    final using = Services.mock(latency: Duration.zero, auth: repo);
    await using.session.signIn(email: 'ruth@example.com', password: 'password1');
    await startApp(tester, signedIn: false, using: using);

    await tapKey(tester, 'top-bar-avatar');
    await tapKey(tester, 'account-edit-profile');
    expect(
      find.descendant(
        of: find.byType(EditProfileSheet),
        matching: find.text('Edit profile'),
      ),
      findsOneWidget,
    );

    await enterField(tester, 'profile-city', 'Davao');
    await enterField(tester, 'profile-country', 'Philippines');
    await enterField(tester, 'profile-church', 'Davao Victory Church');
    await tapKey(tester, 'profile-save');

    expect(find.text('Profile updated.'), findsOneWidget);
    expect(find.text('Davao, Philippines · Davao Victory Church'), findsOneWidget, reason: 'the account sheet below refreshes');
  });

  testWidgets('an empty profile form is rejected before sending', (tester) async {
    final repo = MockAuthRepository()..seed(email: 'ruth@example.com', password: 'password1');
    final using = Services.mock(latency: Duration.zero, auth: repo);
    await using.session.signIn(email: 'ruth@example.com', password: 'password1');
    await startApp(tester, signedIn: false, using: using);

    await tapKey(tester, 'top-bar-avatar');
    await tapKey(tester, 'account-edit-profile');
    await enterField(tester, 'profile-name', '');
    await tapKey(tester, 'profile-save');

    expect(find.text('Fill in at least one field.'), findsOneWidget);
  });
}
