import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../features/auth/api/api_auth_repository.dart';
import '../features/auth/api/mock_auth_repository.dart';
import '../features/auth/api/token_store.dart';
import '../features/auth/stores/session_store.dart';
import '../features/bible/api/api_bible_repository.dart';
import '../features/bible/api/bible_preferences.dart';
import '../features/bible/api/mock_bible_repository.dart';
import '../features/bible/api/read_chapters_journal.dart';
import '../features/bible/stores/bible_store.dart';
import '../features/bible/stores/read_chapters_store.dart';
import '../features/circles/api/api_circle_repository.dart';
import '../features/circles/api/mock_circle_repository.dart';
import '../features/circles/stores/circle_store.dart';
import '../features/library/api/api_library_repository.dart';
import '../features/library/api/mock_library_repository.dart';
import '../features/library/offline/device_offline_library.dart';
import '../features/library/offline/device_voice_pack_storage.dart';
import '../features/library/offline/offline_library.dart';
import '../features/library/offline/voice_pack_storage.dart';
import '../features/library/stores/library_store.dart';
import '../features/library/stores/offline_voices_store.dart';
import '../features/notifications/api/api_notification_repository.dart';
import '../features/notifications/api/notification_preferences.dart';
import '../features/notifications/api/notification_repository.dart';
import '../features/notifications/push/firebase_push_channel.dart';
import '../features/notifications/push/push_channel.dart';
import '../features/notifications/stores/notification_store.dart';
import '../features/home/api/api_home_repository.dart';
import '../features/home/api/home_repository.dart';
import '../features/home/api/mock_home_repository.dart';
import '../features/home/stores/home_stats_store.dart';
import '../features/points/api/mock_points_repository.dart';
import '../features/points/stores/points_store.dart';
import '../features/prayers/api/mock_prayer_repository.dart';
import '../features/prayers/api/api_prayer_repository.dart';
import '../features/prayers/stores/prayer_store.dart';
import '../shared/audio/device_audio.dart';
import '../shared/audio/playback.dart';
import '../shared/audio/player_store.dart';
import '../shared/audio/recorder.dart';
import '../shared/components/toast.dart';
import '../shared/locale/app_locale_preferences.dart';
import '../shared/locale/app_locale_store.dart';
import '../shared/region/region_preferences.dart';
import '../shared/region/region_store.dart';
import 'api/api_client.dart';
import 'api/api_config.dart';

/// Build-time switch for the hybrid browser demo:
/// `flutter run -d chrome --dart-define=BIBLE_N_PRAYER_DEMO=true`.
///
/// Deliberately not [Services.mock]: accounts, the Bible and the library stay on the real API and
/// `isMockMode` stays false, so the example/staff sign-in shortcut on the welcome screen stays
/// hidden and the Bible keeps serving real scripture. The Prayer API is live in [Services.live];
/// this opt-in browser demo keeps Prayer on example data.
const bool kHybridDemo = bool.fromEnvironment('BIBLE_N_PRAYER_DEMO');

/// Which Prayer implementation a mode uses. A plain function so the choice can be asserted on its
/// own, without building the platform-backed stores that [Services] wires around it.
PrayerRepository selectPrayerRepository({
  required bool demo,
  required ApiClient client,
}) => demo ? MockPrayerRepository() : ApiPrayerRepository(client);

/// Circles are always live API-backed in [Services.live] and [Services.demo], like the Bible and
/// library; only [Services.mock] uses the example repository. A plain function for the same reason
/// as [selectPrayerRepository].
CircleRepository selectCircleRepository({required ApiClient client}) => ApiCircleRepository(client);

/// The composition root: the one place that decides which implementations the app uses.
///
/// Each feature's selected repository is passed here, so screens and stores do not depend on the
/// live or example implementation.
class Services {
  Services({
    required AuthRepository authRepository,
    required TokenStore tokenStore,
    required BibleRepository bibleRepository,
    required LibraryRepository libraryRepository,
    required OfflineLibrary offlineLibrary,
    VoicePackStorage? voicePacks,
    required PrayerRepository prayerRepository,
    required CircleRepository circleRepository,
    required PointsRepository pointsRepository,
    HomeRepository? homeRepository,
    required PlaybackEngine playback,
    required this.newRecorder,
    BiblePreferences? biblePreferences,
    ReadChaptersJournal? readChaptersJournal,
    RegionPreferences? regionPreferences,
    AppLocalePreferences? localePreferences,
    NotificationRepository? notificationRepository,
    PushChannel? pushChannel,
    NotificationPreferences? notificationPreferences,
    bool notificationsSupported = false,
    bool exampleIsStaff = false,
    this.isMockMode = false,
  }) : session = SessionStore(
         auth: authRepository,
         tokens: tokenStore,
         exampleIsStaff: exampleIsStaff,
       ),
       library = LibraryStore(libraryRepository, offlineLibrary),
       prayers = PrayerStore(
         prayerRepository,
         refreshOnTabChange: prayerRepository is ApiPrayerRepository,
       ),
       circles = CircleStore(circleRepository),
       points = PointsStore(pointsRepository, localeCode: () => services.locale.language.code),
       homeStats = HomeStatsStore(homeRepository ?? MockHomeRepository()),
       region = RegionStore(preferences: regionPreferences),
       locale = AppLocaleStore(preferences: localePreferences),
       player = PlayerStore(playback) {
    bible = BibleStore(
      bibleRepository,
      preferences: biblePreferences,
      isStaff: () => session.isStaff,
      reading: ReadChaptersStore(
        bibleRepository,
        journal: readChaptersJournal,
        account: () => session.account?.id,
      ),
    );
    notifications = NotificationStore(
      repository: notificationRepository ?? MockNotificationRepository(),
      channel: pushChannel ?? NoPushChannel(),
      preferences: notificationPreferences,
      supported: notificationsSupported,
      // The example reader has no account on the server, so nothing to notify.
      account: () => session.signedIn && !session.isExample ? session.account?.id : null,
      localeCode: () => locale.language.code,
    );
    locale.addListener(_onLanguageChanged);
    voices = OfflineVoicesStore(
      libraryRepository,
      voicePacks ?? MemoryVoicePackStorage(),
      account: () => offlineAccount,
    );
    session.addListener(_onSessionChanged);
  }

  /// Whose downloads (books and voices) this device shows: the signed-in account, the example
  /// reader, or no one. Each account keeps its own, and signing out hides them.
  String? get offlineAccount {
    if (!session.signedIn) return null;
    return session.account?.id ?? (session.isExample ? 'example' : null);
  }

  /// Who the Bible and library stores were loaded for.
  String? _signedInAs;

  /// Your voice-overs, chapters read, books and staff access belong to an account: another account
  /// signing in reloads them.
  void _onSessionChanged() {
    unawaited(notifications.accountChanged());
    if (!session.signedIn) {
      prayers.setAccountIdentity(
        session.isExample ? 'example' : 'signed-out',
        displayName: null,
      );
      _signedInAs = null;
      // Signed out: this account's downloads are hidden until it signs in again.
      library.refreshDownloads();
      voices.load();
      return;
    }
    final who = session.account?.id ?? 'example';
    prayers.setAccountIdentity(who, displayName: session.account?.displayName);
    if (who == _signedInAs) return;
    final switched = _signedInAs != null;
    _signedInAs = who;
    // Downloads belong to an account: list this account's, and bring its voices up to date.
    library.refreshDownloads();
    voices.syncAll();
    prayers.load(force: true);
    // "Happening today" is the one line on Home meant to be current. The store otherwise loads
    // once per process, which would leave the numbers frozen at launch across a sign-out and
    // sign-in, so ask again for whoever has just signed in.
    homeStats.load(force: true);
    if (!switched) return;
    for (final store in [bible, library, circles]) {
      if (store.isLoaded || store.error != null) store.load(force: true);
    }
  }

  String? _language;

  /// Notifications follow the app's language: their text (chosen by the API) and channel names.
  void _onLanguageChanged() {
    final code = locale.language.code;
    if (code == _language) return;
    final first = _language == null;
    _language = code;
    if (!first) unawaited(notifications.languageChanged());
  }

  /// Signs out, first telling the API to stop sending this account's notifications here.
  Future<void> signOut() async {
    await notifications.beforeSignOut();
    await session.signOut();
  }

  /// Everything on example data with simulated audio. The example reader sees the moderation
  /// queue, as in the prototype. Tests pass their own [auth] or [tokens] to control sign-in, and a
  /// [pushChannel] with [notificationsSupported] to try notifications.
  factory Services.mock({
    Duration latency = const Duration(milliseconds: 250),
    AuthRepository? auth,
    TokenStore? tokens,
    OfflineLibrary? offline,
    NotificationRepository? notificationRepository,
    PushChannel? pushChannel,
    bool notificationsSupported = false,
  }) {
    final bible = MockBibleRepository(latency: latency);
    return Services(
      authRepository: auth ?? MockAuthRepository(latency: latency),
      tokenStore: tokens ?? MemoryTokenStore(),
      bibleRepository: bible,
      libraryRepository: MockLibraryRepository(
        latency: latency,
        bible: MockBibleRepository(latency: Duration.zero),
      ),
      offlineLibrary: offline ?? MemoryOfflineLibrary(),
      prayerRepository: MockPrayerRepository(latency: latency),
      circleRepository: MockCircleRepository(latency: latency),
      pointsRepository: MockPointsRepository(latency: latency),
      homeRepository: MockHomeRepository(latency: latency),
      playback: SimulatedPlaybackEngine(),
      newRecorder: SimulatedRecorder.new,
      notificationRepository: notificationRepository,
      pushChannel: pushChannel,
      notificationsSupported: notificationsSupported,
      exampleIsStaff: true,
      isMockMode: true,
    );
  }

  /// The app as shipped: accounts, the Bible, offline books and Prayer Wall use [ApiConfig.baseUrl].
  /// Points remain example data.
  factory Services.live() => Services._api(demo: false);

  /// The hybrid browser demo: real accounts, Bible and library, with Prayer on example data.
  /// Identical to [Services.live] in every other respect, real signup, login and session handling
  /// included. Chosen by [kHybridDemo] in main().
  factory Services.demo() => Services._api(demo: true);

  /// The API-backed app. [demo] swaps only the Prayer repository; see [selectPrayerRepository].
  factory Services._api({required bool demo}) {
    final client = ApiClient(http.Client(), baseUrl: ApiConfig.baseUrl, localeCode: () => services.locale.language.code);
    late final Services instance;
    final playback = DevicePlaybackEngine(apiClient: client);
    instance = Services(
      authRepository: ApiAuthRepository(client),
      tokenStore: SecureTokenStore(),
      bibleRepository: ApiBibleRepository(client),
      libraryRepository: ApiLibraryRepository(client),
      offlineLibrary: createDeviceOfflineLibrary(account: () => instance.offlineAccount),
      voicePacks: createDeviceVoicePackStorage(),
      biblePreferences: DeviceBiblePreferences(),
      readChaptersJournal: DeviceReadChaptersJournal(),
      regionPreferences: DeviceRegionPreferences(),
      localePreferences: DeviceAppLocalePreferences(),
      prayerRepository: selectPrayerRepository(demo: demo, client: client),
      circleRepository: selectCircleRepository(client: client),
      pointsRepository: MockPointsRepository(),
      homeRepository: ApiHomeRepository(client),
      playback: playback,
      newRecorder: MicRecorder.new,
      notificationRepository: ApiNotificationRepository(client),
      pushChannel: FirebasePushChannel(channelNames: () => notificationChannelNames(instance.locale.language.code)),
      notificationPreferences: DeviceNotificationPreferences(),
      // Android first; iPhone push is a later phase.
      notificationsSupported: !kIsWeb && defaultTargetPlatform == TargetPlatform.android,
    );
    client.tokens = instance.session;
    return instance;
  }

  final SessionStore session;
  final bool isMockMode;
  final toasts = ToastController();
  late final BibleStore bible;
  final LibraryStore library;

  /// Readers' voices downloaded with a book, for listening offline.
  late final OfflineVoicesStore voices;

  /// Reading reminders and prayer notifications.
  late final NotificationStore notifications;
  final PrayerStore prayers;
  final CircleStore circles;
  final PointsStore points;
  final HomeStatsStore homeStats;
  final RegionStore region;
  final AppLocaleStore locale;
  final PlayerStore player;

  /// A fresh recorder for each recording sheet.
  final VoiceRecorder Function() newRecorder;

  void loadAll() {
    bible.load();
    library.load();
    // Brings downloaded voices up to date (a few bytes when nothing changed). Never throws.
    voices.syncAll();
    prayers.load();
    circles.load();
    points.load();
    homeStats.load();
    region.load();
    locale.load();
  }
}

/// The app's services. `main()` swaps in `Services.live()`; tests use
/// `Services.mock(latency: Duration.zero)`.
Services services = Services.mock();
