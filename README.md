# BibleNPrayer

The Bible read aloud by all of us, and prayer you can hear. Every verse has one voice, first come,
first served, so the whole Bible becomes one audio Bible in thousands of voices; when someone asks
for prayer, strangers answer with short voice prayers (up to 100 per request).

This is the Flutter app (iOS, Android and web) built from the BibleNPrayer V3 prototype. **Sign-in
is real**: email accounts come from [bible-and-pray-api](../bible-and-pray-api). **Everything else
is mock data** for now, and **audio is simulated**: playback runs on timers and recording shows a
live waveform without touching the microphone.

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

The Apple, Google and Facebook buttons still sign in as the example reader without the API.

Requires Flutter 3.50+ (Dart 3.14). Material comes from the `material_ui` package.

## What's in it

| Screen | What you can do |
| --- | --- |
| Welcome | Create an account or sign in with email (real); social buttons sign in as the example reader |
| Home | Verse of the day, today's journey, your level (books voiced, of 66), language race, church race, admin queue button |
| Bible | Switch language (each has its own translation, round and Bibles finished), see progress per book, open Genesis 1 |
| Genesis 1 | One voice per verse, text size, "next open verse", play the chapter, open a verse |
| Verse sheet | Hear the verse's one reading and report it, or read an open verse yourself: record, listen back, upload (one verse per book) |
| Admin queue | Reported recordings by report count; remove (the verse reopens) or keep |
| Prayers · Wall | Requests by voice or text, who prayed out of 100 (playable), pray with a 20-second recording; full requests stay listenable |
| Prayers · For me | Your open requests (up to 3), new prayers first; each has its own page with every voice, God answered and a love gift |
| Prayers · History | Past requests with status, rounds and everyone who prayed; Pray again (once a day), love gift |
| Points | Buy packs (demo, nothing charged), download books for 10 points, activity |

Only Genesis 1:1–14 has text; other books say so. English text is the NIV (Genesis 1:1–14 and
Psalm 23:1, © Biblica), as in the prototype, which is within Biblica's free quotation allowance.

## How it's built

```
lib/
  app/          app widget, router (go_router), shell, theme, services.dart
  features/     auth, home, bible, admin, prayers, points
                  models/  api/ (repository interface + mock)  stores/  views/  components/  sheets/
  shared/       people, audio (playback + recorder), components (landscape, pill, panel, …)
```

- **Repositories** (`BibleRepository`, `PrayerRepository`, `PointsRepository`) are interfaces.
  The `Mock…` implementations serve the prototype's example data with a 250 ms delay.
- **API**: `lib/app/api/` holds `ApiClient` (JSON, the `{message}` envelope, errors as `ApiException`,
  Bearer tokens with one refresh-and-retry on 401). `SessionStore` keeps the tokens in secure
  storage and restores the session at launch.
- **Stores** are `ChangeNotifier`s (`BibleStore`, `PrayerStore`, `PointsStore`, `PlayerStore`,
  `SessionStore`). Components read them through `Watch` / `StoreGate`, which show a spinner while
  loading and a retry button on error.
- **Audio** sits behind `PlaybackEngine` and `VoiceRecorder`; `SimulatedPlaybackEngine` and
  `SimulatedRecorder` are the stand-ins.
- **Photos** are drawn: `LandscapePainter` is a port of the prototype's scene generator.

### Moving to the real API

`lib/app/services.dart` is the only place that picks implementations. For each feature:

1. Write `ApiBibleRepository implements BibleRepository` (and so on) on the shared `ApiClient`,
   as `ApiAuthRepository` does.
2. Pass it to `Services(...)` instead of the mock.

For real audio, implement `PlaybackEngine` with a player and `VoiceRecorder` with a recorder
(for example the `record` package) and pass those in the same way. Screens and stores don't change.

## Before launch

- The NIV is owned by Biblica and its free quotation limit is 500 verses: a full audio Bible needs
  a license from Biblica, or a free translation such as KJV or WEB. Each language needs a
  translation we may use.
- Points sold in the app must go through App Store / Google Play in-app purchase, and never turn
  back into cash.
- Voice prayers are deleted after 24 hours and each request takes at most 100; only the request
  text, its status and the names of the people who prayed are kept.
- Still open: the daily limit for Pray again, who staffs the admin report queue, which existing
  voice-upload and streaming systems to reuse, and how points work with in-app purchase.

Design and plan: `docs/superpowers/specs/` and `docs/superpowers/plans/`.
Fonts: DM Sans and Newsreader, SIL Open Font License (see `assets/fonts/`).
