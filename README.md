# BibleNPrayer

The Bible read aloud by all of us, and prayer you can hear. Every verse has one voice, first come,
first served, so the whole Bible becomes one audio Bible in thousands of voices; when someone asks
for prayer, strangers answer with short voice prayers (up to 100 per request).

This is the Flutter app (iOS, Android and web) built from the BibleNPrayer V3 prototype. Against
[bible-and-pray-api](../bible-and-pray-api) these are **real**: email accounts, **the Bible**
(scripture from wldeh/bible-api in eight languages, Arabic right to left, community voice-overs
recorded with the microphone and streamed, reports and the moderators' queue, and the chapters you
mark as read) and **offline books** (bought through
the API's payment flow, downloaded, readable without internet). The **Prayer Wall** also uses the
API for requests, search and filters, saved requests, daily prayer recordings, and new text or voice
requests. Points remain example data.

## Run it

```sh
flutter pub get
flutter run -d chrome  # or on a connected device or emulator
flutter test           # unit and widget tests (no API needed)
flutter analyze
```

Sign-in needs the API running (see its README: `docker compose up -d`, then `yarn dev`). The app
looks for it at `http://localhost:3001/api`, or `http://10.0.2.2:3001/api` on the Android
emulator. Point it elsewhere with `--dart-define=API_BASE_URL=https://…/api`. A real phone on
Wi-Fi needs your computer's LAN address; over USB, `adb reverse tcp:3001 tcp:3001` makes
`localhost` work.

### Offline web preview

Build the web reader with the pinned Flutter SDK. Replace `<test-api-base>` with the verified API URL ending in `/api`.

```sh
flutter build web --release --web-content-hash --no-web-resources-cdn "--dart-define=API_BASE_URL=<test-api-base>"
```

Serve the complete `build/web` directory over HTTPS or loopback HTTP. Use revalidation for `index.html`, `flutter_bootstrap.js`, `offline-worker.js`, `precache_manifest.json` and the unversioned `canvaskit/` files. The browser uses the Flutter asset manifest to cache the application and its renderer. The existing authenticated Download action saves each owned book separately in that browser profile.

To verify a fresh profile, open the preview online, sign in, and choose **Bible → Numbers → Download ASV**. Wait for **Downloaded**, close the browser, disconnect networking and reopen the same preview in that profile. Open **Bible → Your downloaded books → Numbers → Chapter 36** and scroll to verse 13.

To automate this check with local test data, build against the local API and serve `build/web` with `python -m http.server 32242 --bind 127.0.0.1 --directory build/web`. With Chrome and Python Playwright installed, set `NUMBERS_QA_LOGIN` and `NUMBERS_QA_PASSWORD` in your environment for a disposable reader who owns Numbers. Run `python tool/check_numbers_web.py` from the repository root. It uses a temporary browser profile and starts a second Chrome process offline.

The Apple, Google and Facebook buttons still sign in as the example reader without the API (that
reader can browse and listen, but recording, reporting and buying need an email account).

**Buying books in development.** No real payment provider is connected yet. Start the API with
`PAYMENT_PROVIDER=sandbox` and the purchase sheet shows a test payment step (pay, decline or
cancel; no money moves). Without it, buying answers "Payments are not available yet."

**Moderators.** The report queue on Home appears only for staff accounts. Make an account one with
`yarn role:grant reader@example.com moderator` in the API folder, then sign in again.

**Microphone.** Android asks for `RECORD_AUDIO` and iOS shows `NSMicrophoneUsageDescription` the
first time you tap the mic; on the web the browser asks (it needs `localhost` or HTTPS). A refused
microphone is explained under the recorder.

Requires Flutter 3.50+ (Dart 3.14). Material comes from the `material_ui` package.

## What's in it

| Screen | What you can do |
| --- | --- |
| Welcome | Create an account or sign in with email (real); social buttons sign in as the example reader |
| Home | Verse of the day, today's journey, your level (books voiced, of 66), language race, church race, admin queue button |
| Bible | Choose a language (English by default, remembered), the translation's voice-over round, all 66 books with how many of their chapters you have read; offline, your downloaded books |
| Book | How far you have read it (chapters read) and how much of it is voiced, your voiced verse (one per book), the chapters with the ones you read ticked, buy it for offline reading, download it, remove the copy |
| Chapter | Every verse with its one voice or "open", text size, next open verse, play the chapter, **Mark as read** (tap again to unmark; offline it waits on the device), previous / next chapter, reads offline when downloaded |
| Verse sheet | Hear the verse's voice-over (with its reader and review status) and report it once (five reasons, a note with Other), or record an open verse: record, listen back, record again, upload. Refusals are explained (taken first, one per book) |
| Purchase sheet | The server's price, a test payment (sandbox), the server's confirmation; owned books download again free |
| Admin queue | Moderators only: voice-overs with six or more reports, reasons and notes; start review, keep, or remove (the verse reopens) |
| Prayers · Wall | Search and filter requests; save them; listen to request audio and today's prayer recordings; submit one 20-second prayer per request each day; full requests stay listenable |
| Prayers · For me | Your open requests (up to 3), with today's prayer recordings |
| Prayers · History | Completed and answered rounds; mark a round answered and pray again |
| Points | Buy packs (demo, nothing charged), your offline books, activity |

Scripture is English (ASV) by default, plus Arabic, Chichewa, Czech, Ewe, German, Serbian and
Spanish, each public domain or CC BY-SA 4.0 and credited under its books and chapters. Arabic
verses read right to left. The example data (`Services.mock`, tests) offers English, Arabic and
German, with real text for Genesis 1 (Arabic: its first five verses) and Psalm 23 and placeholder
lines elsewhere.

## How it's built

```
lib/
  app/          app widget, router (go_router), shell, theme, services.dart
  features/     auth, home, bible, library (offline books), admin, prayers, points
                  models/  api/ (repository interface + mock)  stores/  views/  components/  sheets/
  shared/       people, audio (playback + recorder), components (landscape, pill, panel, …)
```

- **Repositories** (`BibleRepository`, `LibraryRepository`, `PrayerRepository`,
  `PointsRepository`) are interfaces. `ApiBibleRepository`, `ApiLibraryRepository` and
  `ApiPrayerRepository` talk to the API; mock implementations serve example data with a 250 ms
  delay, so flow tests mean something.
- **Reading and voicing are different things.** A book's percentage is the chapters you marked
  read (the button after each chapter) of its chapters, per translation, saved on the API. The
  voice-over numbers (round, verses voiced, books you voiced) are about the shared audio Bible.
- **Stores**: `BibleStore` (translations, books, your voice-overs, moderation queue),
  `ReadChaptersStore` (the chapters you marked read; shows a mark at once, keeps it on the device
  per account and sends it when online),
  `ChapterStore` (one chapter on screen: verses, voices, upload, report; reads a downloaded copy
  first) and `LibraryStore` (prices, ownership, downloads). The server decides every rule; stores
  show its answer.
- **Offline books** live in an `OfflineLibrary`: JSON files in the app's support folder on phones,
  browser storage on the web. The signed-in account is remembered next to the tokens, so the app
  opens offline and the downloads still read.
- **API**: `lib/app/api/` holds `ApiClient` (JSON, the `{message}` envelope, errors as `ApiException`,
  Bearer tokens with one refresh-and-retry on 401). `SessionStore` keeps the tokens in secure
  storage and restores the session at launch.
- **Stores** are `ChangeNotifier`s (`BibleStore`, `PrayerStore`, `PointsStore`, `PlayerStore`,
  `SessionStore`). Components read them through `Watch` / `StoreGate`, which show a spinner while
  loading and a retry button on error.
- **Audio** sits behind `PlaybackEngine` and `VoiceRecorder`. Live: `DevicePlaybackEngine`
  (audioplayers; streams voice-overs, plays your take before upload) and `MicRecorder` (record;
  16 kHz mono WAV, about 1 MB for the 30-second limit). Tests and the example use the simulated ones.
- **Photos** are drawn: `LandscapePainter` is a port of the prototype's scene generator.

### Live services

`lib/app/services.dart` is the only place that picks implementations. Auth, the Bible, the library
and the Prayer Wall use the API in `Services.live()`. `Services.mock()` keeps prayer and points
example data for previews and tests; points have no live repository yet.

The API's scripture routes (`/v1/bible/versions`, `/books`, `/chapters`) answer with bare JSON;
read them with `client.get(path, envelope: false)`. Everything else is `{message}`.

### Prayer History API contract

The live API exposes authenticated, paginated `GET /v1/prayers/history?page&pageSize` for owned
requests and their rounds, plus operations to mark a round answered and start another round. The
mobile History tab displays completed and answered rounds; active rounds remain under For me.
Expired audio is not playable, while request and response metadata remains available for History.
Mock history remains available in `Services.mock()`.

The Prayer Wall's `new` prayer count is a temporary, session-local approximation based on recordings
returned by the API. It clears an individual indication only after playback starts and is not
persisted as read/unread state.

## Android internal testing

### Try a no-charge offline download over USB

Start the staging API locally against a disposable development database using its normal setup, with `NODE_ENV=development`, `PAYMENT_PROVIDER=sandbox`, and `PORT=32123`. The host needs internet access for the first scripture download. Enable USB debugging, connect the Android device, and accept its debugging prompt. From this mobile checkout run the following, replacing `PHONE_SERIAL` with the identifier printed by `adb devices -l`.

```sh
flutter build apk --debug --dart-define=OFFLINE_SANDBOX=true --dart-define=API_BASE_URL=http://127.0.0.1:32123/api
adb devices -l
adb -s PHONE_SERIAL reverse tcp:32123 tcp:32123
adb -s PHONE_SERIAL install -r build/app/outputs/flutter-apk/app-debug.apk
```

Open **Bible Offline Test** and create an email account on the local API. Tap **Bible**, choose a book, scroll to **Read offline**, and tap **Buy for … → Test download (no charge)**. Wait for **Downloaded**. Unplug the phone, turn on airplane mode with Wi-Fi off, force-stop **Bible Offline Test**, and reopen it. Under **Bible → Your downloaded books**, open the saved book and a chapter. Repeat `adb reverse` after reconnecting for another download.

The test APK installs alongside the ordinary app. The test action requires a debug build, the explicit flag and a `127.0.0.1` API URL. The API must return a sandbox checkout and confirm ownership before the authenticated download succeeds. Run the focused widget check with the same build settings:

```sh
flutter test --dart-define=OFFLINE_SANDBOX=true --dart-define=API_BASE_URL=http://127.0.0.1:32123/api test/flows/library_flow_test.dart --plain-name "offline sandbox action"
```

### Play internal track

GitHub Actions runs Flutter analysis and tests on pull requests and pushes to `staging` and `main`.
Once the workflows are on `main`, open **Actions → Deploy to Play internal testing → Run workflow** and choose `main`.
The build produces a signed AAB for `com.forhu.biblenprayer`, assigns a new version code, and verifies the package and upload certificate. The publish job checks the artifact checksum and uploads the same bundle to the internal track.

Configure these GitHub environment settings for this app:

| Environment | Kind | Name | Value |
| --- | --- | --- | --- |
| `android-signing` | Secret | `ANDROID_KEYSTORE_BASE64` | Base64 encoding of the binary upload keystore |
| `android-signing` | Secrets | `ANDROID_UPLOAD_STORE_PASSWORD`, `ANDROID_UPLOAD_KEY_ALIAS`, `ANDROID_UPLOAD_KEY_PASSWORD` | The passwords and alias from your local `android/key.properties` |
| `android-signing` | Variable | `ANDROID_UPLOAD_CERT_SHA256` | Upload certificate SHA-256 fingerprint in uppercase hex without colons |
| `android-signing` | Variable | `API_BASE_URL` | Optional full HTTPS URL ending in `/api`. Until set, the Android build uses the emulator endpoint. |
| `play-internal` | Secret | `PLAY_SERVICE_ACCOUNT_JSON` | Google Play publisher service account JSON with internal release access for this package |

For a new Play app, complete its initial setup and first bundle upload in Play Console before using automated publishing.

## Before launch

- Each language needs a translation we may use, with clean verses. Eight pass; most other
  wldeh/bible-api texts have translator notes glued into the verses, merge verses, lack books, or
  forbid commercial use. Korean, Tagalog and Japanese are not in wldeh at all.
- Points and offline books sold in the app must go through App Store / Google Play in-app
  purchase. The API's payment gateway is shaped for it (a receipt is sent as `proof` when
  confirming), but only the development sandbox exists so far.
- The API can store verse voice-overs in a private S3 bucket. Configure the bucket and region on the API server.
- Request and prayer recordings are deleted when their 24-hour request day expires, and each
  request takes at most 100 prayers. The request text, status and names of the people who prayed
  are retained.
- Still open: the daily limit for Pray again, who staffs the moderation queue, which existing
  voice-upload and streaming systems to reuse, whether books are sold for money or for points, and
  a source for Korean, Tagalog and Japanese texts.

Design and plan: `docs/superpowers/specs/` and `docs/superpowers/plans/`.
Fonts: DM Sans and Newsreader, SIL Open Font License (see `assets/fonts/`).
