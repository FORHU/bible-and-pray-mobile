import 'package:biblenprayer/app/api/api_exception.dart';
import 'package:biblenprayer/features/auth/api/mock_auth_repository.dart';
import 'package:biblenprayer/features/auth/api/token_store.dart';
import 'package:biblenprayer/features/auth/models/account.dart';
import 'package:biblenprayer/features/auth/stores/session_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MockAuthRepository repo;
  late MemoryTokenStore store;
  late SessionStore session;

  setUp(() {
    repo = MockAuthRepository();
    store = MemoryTokenStore();
    session = SessionStore(auth: repo, tokens: store);
  });

  group('restore', () {
    test('with nothing saved, signs out without calling the API', () async {
      await session.restore();
      expect(session.status, SessionStatus.signedOut);
      expect(repo.refreshCalls, 0);
    });

    test('is restoring until the API answers', () async {
      repo = MockAuthRepository(latency: const Duration(milliseconds: 20));
      session = SessionStore(
        auth: repo,
        tokens: store
          ..saved = repo.seed(email: 'ruth@example.com', password: 'p'),
      );
      final done = session.restore();
      expect(session.status, SessionStatus.restoring);
      await done;
      expect(session.status, SessionStatus.signedIn);
    });

    test(
      'with saved tokens, refreshes, loads the account and signs in',
      () async {
        final saved = repo.seed(
          email: 'ruth@example.com',
          password: 'password1',
          displayName: 'Ruth Martin',
        );
        store.saved = saved;

        await session.restore();

        expect(session.status, SessionStatus.signedIn);
        expect(session.account?.email, 'ruth@example.com');
        expect(
          store.saved?.refresh,
          isNot(saved.refresh),
          reason: 'the rotated pair is saved',
        );
        expect(session.accessToken, store.saved?.access);
      },
    );

    test(
      'with a revoked refresh token, signs out and forgets the tokens',
      () async {
        store.saved = const TokenPair(access: 'a', refresh: 'revoked');
        await session.restore();
        expect(session.status, SessionStatus.signedOut);
        expect(store.saved, isNull);
      },
    );

    test('when the API is unreachable, signs out but keeps the tokens for next launch', () async {
      final saved = repo.seed(email: 'ruth@example.com', password: 'password1');
      store.saved = saved;
      repo.failNext = const NetworkError('down');

      await session.restore();

      expect(session.status, SessionStatus.signedOut);
      expect(store.saved?.refresh, saved.refresh);
    });
  });

  group('offline launch', () {
    test('with a remembered account, signs in from the device and keeps the tokens', () async {
      final saved = repo.seed(
        email: 'ruth@example.com',
        password: 'password1',
        displayName: 'Ruth Martin',
      );
      store.saved = saved;
      store.savedAccount = const Account(
        id: 'user-1',
        email: 'ruth@example.com',
        displayName: 'Ruth Martin',
      );
      repo.failNext = const NetworkError('down');

      await session.restore();

      expect(session.status, SessionStatus.signedIn);
      expect(session.isOffline, isTrue);
      expect(session.user.name, 'Ruth Martin');
      expect(
        store.saved?.refresh,
        saved.refresh,
        reason: 'the tokens wait for the connection',
      );
    });

    test('signing in remembers the account; signing out forgets it', () async {
      repo.seed(
        email: 'ruth@example.com',
        password: 'password1',
        displayName: 'Ruth Martin',
      );

      await session.signIn(email: 'ruth@example.com', password: 'password1');
      expect(store.savedAccount?.email, 'ruth@example.com');
      expect(session.isOffline, isFalse);

      await session.signOut();
      expect(store.savedAccount, isNull);
    });

    test('an account round-trips through storage with its roles', () {
      const account = Account(
        id: 'u1',
        email: 'mod@example.com',
        displayName: 'Mo',
        city: 'Davao',
        country: 'Philippines',
        churchId: 'c1',
        churchName: 'Davao Victory Church',
        roles: ['moderator'],
      );
      final back = Account.fromJson(account.toJson());
      expect(
        [
          back.id,
          back.email,
          back.displayName,
          back.city,
          back.country,
          back.churchId,
          back.churchName,
          back.roles,
        ],
        [
          'u1',
          'mod@example.com',
          'Mo',
          'Davao',
          'Philippines',
          'c1',
          'Davao Victory Church',
          ['moderator'],
        ],
      );
    });
  });

  test('signUp signs in, saves the tokens and names the user', () async {
    await session.signUp(
      email: ' ruth@example.com ',
      password: 'password1',
      name: 'Ruth Martin',
    );

    expect(session.status, SessionStatus.signedIn);
    expect(store.saved, isNotNull);
    expect(session.user.name, 'Ruth Martin');
    expect(session.user.initials, 'RM');
    expect(session.isExample, isFalse);
  });

  test(
    'signUp with a taken email throws Conflict and stays signed out',
    () async {
      repo.seed(email: 'ruth@example.com', password: 'password1');
      await expectLater(
        session.signUp(email: 'ruth@example.com', password: 'password1'),
        throwsA(isA<Conflict>()),
      );
      expect(session.status, SessionStatus.signedOut);
    },
  );

  test('signIn with the wrong password throws Unauthorized', () async {
    repo.seed(email: 'ruth@example.com', password: 'password1');
    await expectLater(
      session.signIn(email: 'ruth@example.com', password: 'nope'),
      throwsA(isA<Unauthorized>()),
    );
    expect(session.signedIn, isFalse);
  });

  test('signOut revokes the token, clears storage and signs out', () async {
    repo.seed(email: 'ruth@example.com', password: 'password1');
    await session.signIn(email: 'ruth@example.com', password: 'password1');

    await session.signOut();

    expect(repo.signOutCalls, 1);
    expect(store.saved, isNull);
    expect(session.status, SessionStatus.signedOut);
    expect(session.account, isNull);
  });

  test('signOut still signs out when logout fails', () async {
    repo.seed(email: 'ruth@example.com', password: 'password1');
    await session.signIn(email: 'ruth@example.com', password: 'password1');
    repo.failNext = const NetworkError('down');

    await session.signOut();

    expect(session.status, SessionStatus.signedOut);
    expect(store.saved, isNull);
  });

  test(
    'the example account signs in without the API and signs out without it',
    () async {
      session.signInAsExample();
      expect(session.status, SessionStatus.signedIn);
      expect(session.isExample, isTrue);
      expect(session.user.name, mockCurrentUser.name);

      await session.signOut();
      expect(repo.signOutCalls, 0);
      expect(session.signedIn, isFalse);
    },
  );

  test('simultaneous refreshes share one API call', () async {
    repo = MockAuthRepository(latency: const Duration(milliseconds: 20));
    session = SessionStore(auth: repo, tokens: store);
    repo.seed(email: 'ruth@example.com', password: 'password1');
    await session.signIn(email: 'ruth@example.com', password: 'password1');

    final results = await Future.wait([
      session.refreshTokens(),
      session.refreshTokens(),
    ]);

    expect(results, [true, true]);
    expect(repo.refreshCalls, 1);
  });

  test('a refresh the API rejects ends the session', () async {
    repo.seed(email: 'ruth@example.com', password: 'password1');
    await session.signIn(email: 'ruth@example.com', password: 'password1');
    repo.failNext = const Unauthorized('revoked');

    expect(await session.refreshTokens(), isFalse);
    expect(session.status, SessionStatus.signedOut);
    expect(store.saved, isNull);
  });

  group('staff', () {
    test('roles come from /me: a moderator signing in is staff', () async {
      repo.seed(
        email: 'mod@example.com',
        password: 'password1',
        roles: const ['moderator'],
      );

      await session.signIn(email: 'mod@example.com', password: 'password1');

      expect(session.account!.roles, ['moderator']);
      expect(session.isStaff, isTrue);
    });

    test('a reader without roles is not staff', () async {
      await session.signUp(email: 'ruth@example.com', password: 'password1');
      expect(session.isStaff, isFalse);
    });

    test('a restored session knows its roles', () async {
      store.saved = repo.seed(
        email: 'admin@example.com',
        password: 'p',
        roles: const ['admin'],
      );
      await session.restore();
      expect(session.isStaff, isTrue);
    });

    test('the example reader is staff only in the prototype demo', () {
      session.signInAsExample();
      expect(session.isStaff, isFalse);

      final demo = SessionStore(auth: repo, tokens: store, exampleIsStaff: true)
        ..signInAsExample();
      expect(demo.isStaff, isTrue);
    });

    test('Account reads roles from the API', () {
      final account = Account.fromJson({
        'id': 'u1',
        'email': 'a@example.com',
        'roles': ['admin'],
      });
      expect(account.roles, ['admin']);
      expect(
        Account.fromJson({'id': 'u1', 'email': 'a@example.com'}).roles,
        isEmpty,
      );
    });
  });

  group('CurrentUser.forAccount', () {
    test('uses the display name', () {
      final user = CurrentUser.forAccount(
        const Account(id: '1', email: 'j@x.com', displayName: 'Joel Diaz Cruz'),
      );
      expect(user.id, '1');
      expect(user.email, 'j@x.com');
      expect(user.name, 'Joel Diaz Cruz');
      expect(user.initials, 'JD');
    });

    test('falls back to the start of the email', () {
      final user = CurrentUser.forAccount(
        const Account(id: '1', email: 'joel@x.com', displayName: '  '),
      );
      expect(user.name, 'joel');
      expect(user.initials, 'J');
    });

    test('city, country and church are empty until the account sets them, not the example’s', () {
      final user = CurrentUser.forAccount(
        const Account(id: '1', email: 'j@x.com'),
      );
      expect(user.city, '');
      expect(user.country, '');
      expect(user.church, '');
      expect(user.churchId, isNull);
      expect(user.place, '');
    });

    test('maps city, country and the church object, keeping its id', () {
      final user = CurrentUser.forAccount(
        const Account(
          id: '1',
          email: 'j@x.com',
          city: 'Davao',
          country: 'Philippines',
          churchId: 'c1',
          churchName: 'Davao Victory Church',
        ),
      );
      expect(user.city, 'Davao');
      expect(user.country, 'Philippines');
      expect(user.place, 'Davao, Philippines');
      expect(user.church, 'Davao Victory Church');
      expect(user.churchId, 'c1');
    });

    test('place falls back to whichever of city or country is set', () {
      expect(
        CurrentUser.forAccount(
          const Account(id: '1', email: 'j@x.com', city: 'Davao'),
        ).place,
        'Davao',
      );
      expect(
        CurrentUser.forAccount(
          const Account(id: '1', email: 'j@x.com', country: 'Philippines'),
        ).place,
        'Philippines',
      );
    });
  });

  group('updateProfile', () {
    test(
      'sends the fields and updates the session’s account and user',
      () async {
        repo.seed(email: 'ruth@example.com', password: 'password1');
        await session.signIn(email: 'ruth@example.com', password: 'password1');

        await session.updateProfile(
          city: 'Davao',
          country: 'Philippines',
          church: 'Davao Victory Church',
        );

        expect(session.user.city, 'Davao');
        expect(session.user.country, 'Philippines');
        expect(session.user.church, 'Davao Victory Church');
        expect(session.account?.city, 'Davao');
      },
    );

    test('throws when no real account is signed in', () async {
      session.signInAsExample();
      await expectLater(
        session.updateProfile(city: 'Davao'),
        throwsA(isA<Unauthorized>()),
      );
    });

    test('throws when signed out entirely', () async {
      await expectLater(
        session.updateProfile(city: 'Davao'),
        throwsA(isA<Unauthorized>()),
      );
    });

    test('a validation error from the API passes through', () async {
      repo.seed(email: 'ruth@example.com', password: 'password1');
      await session.signIn(email: 'ruth@example.com', password: 'password1');
      repo.failNext = const BadRequest('"value" must have at least 1 key');

      await expectLater(session.updateProfile(), throwsA(isA<BadRequest>()));
    });
  });
}
