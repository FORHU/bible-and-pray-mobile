# Real sign-in against bible-and-pray-api — design

**Date:** 2026-12-02 · **Branch:** `feat/api-auth` · **Scope:** authentication only.

## Goal

Replace the mock sign-in with real email and password accounts from `bible-and-pray-api`
(`/api/v1/auth/*`). Bible text, readings, races, prayers and points stay on their mock
repositories. They will move to the API later on the same `ApiClient`.

## Decisions

| Question | Decision |
| --- | --- |
| Scope | Auth only |
| Social buttons (Apple / Google / Facebook) | Keep the mock sign-in as the example account, with no server call |
| Email form | Bottom sheet over the welcome screen, with a create-account mode and a sign-in mode |
| Sign-out | Tap the avatar in the top bar to open an account sheet with a Sign out button |
| Session across restarts | Yes. Tokens go in `flutter_secure_storage` (Keychain / Keystore; browser storage on web) |
| HTTP stack | `package:http` behind a small `ApiClient` (not dio) |

## The API contract (as built)

Base URL: `http://<host>:3001/api`. Every route is under `/api`. Responses wrap their body as
`{ "message": … }`. On errors, `message` is a string.

| Call | Body | Success | Errors |
| --- | --- | --- | --- |
| `POST /v1/auth/signup` | `{email, password (8–128), displayName? (≤100)}` | 201 `{accessToken, refreshToken, user}` | 400 Joi text, 409 email taken |
| `POST /v1/auth/login` | `{email, password}` | 200 same shape | 400, 401 |
| `POST /v1/auth/refresh` | `{refreshToken}` | 200 `{accessToken, refreshToken}`; the old token is revoked (single-use) | 400, 401 |
| `POST /v1/auth/logout` | `{refreshToken}` | 200 | 400 |
| `GET /v1/auth/me` | Bearer access token | 200 `{id, email, displayName, createdAt, updatedAt}` | 401, 404 |

The access token lasts 15 minutes and the refresh token 30 days. Joi's email check rejects some
domains (for example `.test`), so the app must not show Joi's raw messages.

## Base URL

`ApiConfig.baseUrl` reads `String.fromEnvironment('API_BASE_URL')`. When it is empty, the default
depends on the platform: `http://10.0.2.2:3001/api` on Android and `http://localhost:3001/api`
everywhere else (web, iOS simulator, desktop).

Debug builds allow plain HTTP:

- **Android:** `android:usesCleartextTraffic="true"` in `android/app/src/debug/AndroidManifest.xml` only.
- **iOS:** `NSAppTransportSecurity → NSAllowsLocalNetworking = true` in `ios/Runner/Info.plist`.
- **Web:** needs nothing. The API's CORS (`origin: *`) already passes the browser's preflight check for `Authorization` and `Content-Type`.

## Components

```
lib/app/api/
  api_config.dart        ApiConfig.baseUrl
  api_exception.dart     sealed ApiException: BadRequest, Unauthorized, Conflict, NotFound,
                         ServerError, NetworkError
  api_client.dart        ApiClient(http.Client, baseUrl, {TokenAccess? auth})
                         getJson / postJson → the unwrapped `message`; 10 s timeout;
                         maps status codes and SocketException/TimeoutException/ClientException
                         to ApiException. With `auth: true`, adds the Bearer token, and on a
                         401 asks TokenAccess to refresh once and retries; if that fails, it
                         rethrows Unauthorized.
lib/features/auth/
  models/account.dart    Account {id, email, displayName?} + fromJson
                         AuthResult {account, tokens}; TokenPair {access, refresh} + fromJson
  api/token_store.dart   TokenStore interface: read() → TokenPair?, write(TokenPair), clear()
                         SecureTokenStore (flutter_secure_storage), MemoryTokenStore (tests)
  api/auth_repository.dart      interface: signUp, signIn, refresh, signOut, me
  api/api_auth_repository.dart  /v1/auth/* over ApiClient
  api/mock_auth_repository.dart in-memory accounts, for tests and Services.mock()
  stores/session_store.dart     SessionStatus {restoring, signedOut, signedIn}
                                restore(), signUp(), signIn(), signInAsExample(), signOut()
                                user (CurrentUser), account (Account?), status
                                implements TokenAccess: accessToken (getter), refreshTokens()
  sheets/auth_sheet.dart        AuthMode {create, signIn}; name/email/password fields
  sheets/account_sheet.dart     avatar, name, email, Sign out
lib/app/views/loading_view.dart welcome-sky screen with a small spinner while restoring
```

`TokenAccess` is defined in `api_client.dart`, so the client does not depend on the auth
feature. `SessionStore` implements it.

### The signed-in user

`CurrentUser` keeps its fields. For a real account:

- `name` is `displayName`, or the part of the email before the `@` when there is no display name.
- `initials` are the first letters of the first two words of the name, upper-cased, so
  "Joel Diaz" becomes "JD" and "joel" becomes "J".
- `church`, `city` and `country` take the example values (`Davao Victory Church`, `Davao`,
  `Philippines`) until the API stores a profile.

The example account (from the social buttons) stays `mockCurrentUser`.

## Data flow

**Startup.** `main()` builds `Services.live()`, which has `ApiAuthRepository` and
`SecureTokenStore`; everything else stays mock. It then calls `session.restore()`. The status
starts at `restoring`, and the router sends every location to `/loading` until the status changes.

- There are no saved tokens: the session becomes `signedOut`.
- A refresh token is saved: the app calls `refresh`, saves the new pair, then calls `me`, and
  the session becomes `signedIn`.
- The refresh returns `Unauthorized`: the app clears the tokens and becomes `signedOut`.
- `NetworkError` or `ServerError`: the session becomes `signedOut` and **keeps** the tokens, so
  the next launch tries again.

**Router.** The redirect works like this:

- While `restoring`, every location goes to `/loading`.
- While `signedOut`, every location goes to `/welcome`.
- While `signedIn`, `/welcome` and `/loading` go to `/home`.

**Sign up / sign in.** The sheet validates the fields, then calls `session.signUp(name, email,
password)` or `session.signIn(email, password)`. The store saves the tokens, sets the account and
becomes `signedIn`. The sheet closes and the router moves to `/home`.

**Authenticated calls.** `ApiClient` reads `TokenAccess.accessToken`. On a 401 it calls
`refreshTokens()` once and retries.

`SessionStore.refreshTokens()` is serialized: while one refresh is running, other callers await
that same future instead of starting their own, because a second call would present a revoked
token. If the refresh fails with `Unauthorized`, the store clears the tokens, becomes `signedOut`
and returns false.

In this scope the only authenticated call is `/me` at restore. The mechanism is built and tested
now so the next features can use it.

**Sign out.** Tapping the avatar opens the account sheet. "Sign out" calls `session.signOut()`.
If tokens exist, it calls `logout` as best effort and ignores any error. Either way it clears the
tokens and the account and becomes `signedOut`, and the router moves to `/welcome`.

**Example account.** `signInAsExample()` makes the session `signedIn` with no account and no
tokens, synchronously. The account sheet shows "Example account" in place of an email.

## The auth sheet

- **Create account:** the kicker reads "BibleNPrayer" and the title "Create your account". Fields:
  Name (optional), Email, Password (hint "Password (at least 8 characters)"). The button reads
  "Create account". The footer link reads "Have an account? Sign in".
- **Sign in:** the kicker reads "BibleNPrayer" and the title "Welcome back". Fields: Email,
  Password. The button reads "Sign in". The footer link reads "New here? Create an account".
- UI copy uses typographic apostrophes (’), as elsewhere in the app.
- **Checks before sending:**
  - Email must be non-empty, match `^[^@\s]+@[^@\s]+\.[^@\s]+$` and be trimmed.
  - Password must be at least 8 characters when creating an account, and non-empty when signing in.
  - Name is at most 100 characters.
  - Each failed check shows its own message under its field.
- **While sending:** the button is disabled and shows "Please wait…", and the fields are read-only.

| Result | Shown under the button |
| --- | --- |
| `BadRequest` | "Check your email and password." |
| `Unauthorized` (sign in) | "Wrong email or password." |
| `Conflict` (create) | "That email already has an account." plus a "Sign in instead" link that switches mode and keeps the email |
| `NetworkError` | "Can’t reach BibleNPrayer. Check your connection." |
| `ServerError` / other | "Something went wrong. Try again." |

## Testing

- `api_client_test.dart` uses `http/testing` `MockClient` to cover:
  - envelope unwrapping;
  - the status-code → exception mapping;
  - network-failure mapping;
  - the Bearer header;
  - 401 → one refresh → retry;
  - a failed refresh rethrows `Unauthorized`.
- `api_auth_repository_test.dart` checks the request paths, bodies and parsing for all five calls.
- `session_store_test.dart`, with `MockAuthRepository` and `MemoryTokenStore`, covers:
  - every restore path;
  - sign up and sign in;
  - the error passthrough;
  - sign out (with and without tokens, and with logout failing);
  - two simultaneous `refreshTokens()` calls causing one repository refresh;
  - the `CurrentUser` mapping.
- `auth_flow_test.dart` (widget) covers:
  - creating an account through the sheet;
  - the field checks;
  - the 409 → "Sign in instead" path;
  - signing in;
  - signing out from the avatar;
  - the `/loading` screen while restoring.
- Existing tests keep `Services.mock()` with `MockAuthRepository`. `startApp(signedIn: true)` uses
  `signInAsExample()`.
- Manual: `flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3001/api` against
  the local API. Create an account, restart the app (still signed in), sign out, sign back in.

## Out of scope

- Social sign-in on the server.
- Profile fields (church, city, country).
- Password reset.
- Email verification.
- Moving any other repository to the API.
- Production HTTPS and a stricter CORS setting.
