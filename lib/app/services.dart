import 'package:http/http.dart' as http;

import '../features/auth/api/api_auth_repository.dart';
import '../features/auth/api/mock_auth_repository.dart';
import '../features/auth/api/token_store.dart';
import '../features/auth/stores/session_store.dart';
import '../features/bible/api/mock_bible_repository.dart';
import '../features/bible/stores/bible_store.dart';
import '../features/points/api/mock_points_repository.dart';
import '../features/points/stores/points_store.dart';
import '../features/prayers/api/mock_prayer_repository.dart';
import '../features/prayers/stores/prayer_store.dart';
import '../shared/audio/playback.dart';
import '../shared/audio/player_store.dart';
import '../shared/audio/recorder.dart';
import '../shared/components/toast.dart';
import 'api/api_client.dart';
import 'api/api_config.dart';

/// The composition root: the one place that decides which implementations the app uses.
///
/// To move a feature onto the real API, write `ApiBibleRepository implements BibleRepository`
/// (and so on) on the shared [ApiClient] and pass it here instead of the mock. Screens and
/// stores do not change.
class Services {
  Services({
    required AuthRepository authRepository,
    required TokenStore tokenStore,
    required BibleRepository bibleRepository,
    required PrayerRepository prayerRepository,
    required PointsRepository pointsRepository,
    required PlaybackEngine playback,
    required this.newRecorder,
  }) : session = SessionStore(auth: authRepository, tokens: tokenStore),
       bible = BibleStore(bibleRepository),
       prayers = PrayerStore(prayerRepository),
       points = PointsStore(pointsRepository),
       player = PlayerStore(playback);

  /// Everything on mock data with simulated audio. Tests pass their own [auth] or [tokens] to
  /// control sign-in.
  factory Services.mock({
    Duration latency = const Duration(milliseconds: 250),
    AuthRepository? auth,
    TokenStore? tokens,
  }) => Services(
    authRepository: auth ?? MockAuthRepository(latency: latency),
    tokenStore: tokens ?? MemoryTokenStore(),
    bibleRepository: MockBibleRepository(latency: latency),
    prayerRepository: MockPrayerRepository(latency: latency),
    pointsRepository: MockPointsRepository(latency: latency),
    playback: SimulatedPlaybackEngine(),
    newRecorder: SimulatedRecorder.new,
  );

  /// The app as shipped: real accounts from the API at [ApiConfig.baseUrl]; everything else is
  /// still mock data until its API exists.
  factory Services.live() {
    final client = ApiClient(http.Client(), baseUrl: ApiConfig.baseUrl);
    final live = Services(
      authRepository: ApiAuthRepository(client),
      tokenStore: SecureTokenStore(),
      bibleRepository: MockBibleRepository(),
      prayerRepository: MockPrayerRepository(),
      pointsRepository: MockPointsRepository(),
      playback: SimulatedPlaybackEngine(),
      newRecorder: SimulatedRecorder.new,
    );
    client.tokens = live.session;
    return live;
  }

  final SessionStore session;
  final toasts = ToastController();
  final BibleStore bible;
  final PrayerStore prayers;
  final PointsStore points;
  final PlayerStore player;

  /// A fresh recorder for each recording sheet.
  final VoiceRecorder Function() newRecorder;

  void loadAll() {
    bible.load();
    prayers.load();
    points.load();
  }
}

/// The app's services. `main()` swaps in `Services.live()`; tests use
/// `Services.mock(latency: Duration.zero)`.
Services services = Services.mock();
