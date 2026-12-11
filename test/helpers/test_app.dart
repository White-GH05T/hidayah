import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:hidayah/app.dart';
import 'package:hidayah/core/services/database_files.dart';
import 'package:hidayah/core/services/database_providers.dart';
import 'package:hidayah/core/services/share_service.dart';
import 'package:hidayah/features/arabic_coach/presentation/pronunciation.dart';
import 'package:hidayah/features/hadith/presentation/hadith_providers.dart';
import 'package:hidayah/features/learning/domain/learning_content.dart';
import 'package:hidayah/features/learning/presentation/learning_providers.dart';
import 'package:hidayah/features/learning/presentation/pronunciation_guide.dart';
import 'package:hidayah/features/tajweed/presentation/tajweed_screens.dart';
import 'package:hidayah/core/services/preferences_service.dart';
import 'package:hidayah/core/services/notification_planner.dart';
import 'package:hidayah/core/services/notification_service.dart';
import 'package:hidayah/core/services/user_database.dart';
import 'package:hidayah/features/prayer_times/presentation/controllers/prayer_providers.dart';
import 'package:hidayah/features/privacy/presentation/private_gate.dart';
import 'package:hidayah/features/qibla/domain/compass_source.dart';
import 'package:hidayah/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:hidayah/core/constants/app_constants.dart';
import 'package:hidayah/features/onboarding/data/repositories/asset_intro_content_repository.dart';
import 'package:hidayah/features/onboarding/domain/entities/intro_content.dart';
import 'package:hidayah/features/onboarding/domain/repositories/intro_content_repository.dart';
import 'package:hidayah/features/recitation/domain/recitation_player.dart';
import 'package:hidayah/features/onboarding/presentation/controllers/intro_providers.dart';
import 'package:hidayah/features/recitation/presentation/controllers/recitation_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

/// The real shipped Quran database, opened once per test run.
final Database testQuranDb = sqlite3.open('assets/db/quran.db', mode: OpenMode.readOnly);

/// The real shipped Hadith database: the bundled gzip asset, unpacked once
/// per test run (as the app does on first use).
final Database testHadithDb = () {
  final dir = Directory.systemTemp.createTempSync('hidayah_hadith');
  final file = File('${dir.path}/hadith.db')
    ..writeAsBytesSync(GZipCodec().decode(File(DatabaseFiles.hadithAsset).readAsBytesSync()));
  return sqlite3.open(file.path, mode: OpenMode.readOnly);
}();

/// The bundled learning content, read synchronously from disk.
final LearningContent testLearningContent = LearningContent.fromJson(
  tajweed: jsonDecode(File(LearningContent.tajweedAsset).readAsStringSync()) as Map<String, dynamic>,
  coach: jsonDecode(File(LearningContent.coachAsset).readAsStringSync()) as Map<String, dynamic>,
  bayan: jsonDecode(File(LearningContent.bayanAsset).readAsStringSync()) as Map<String, dynamic>,
  daily: jsonDecode(File(LearningContent.dailyAsset).readAsStringSync()) as Map<String, dynamic>,
  wordAudio: jsonDecode(File(LearningContent.wordAudioAsset).readAsStringSync()) as Map<String, dynamic>,
);

class FakeShareService implements ShareService {
  final shared = <String>[];
  final opened = <Uri>[];

  @override
  Future<void> shareText(String text, {String? subject}) async => shared.add(text);

  @override
  Future<bool> openExternal(Uri uri) async {
    opened.add(uri);
    return true;
  }
}

late FakeShareService testShare;

/// Word transliteration, read synchronously from disk.
final TransliterationIndex testTransliteration =
    TransliterationIndex.parse(File(transliterationAsset).readAsStringSync());

class FakeLetterVoice implements LetterVoice {
  final spoken = <String>[];
  bool available = true;

  @override
  Future<bool> speak(String arabic) async {
    if (available) spoken.add(arabic);
    return available;
  }
}

late FakeLetterVoice testLetterVoice;

/// Word recordings "downloaded" in tests (no network).
final testFetchedWords = <Uri>[];

/// Fresh, migrated in-memory user database.
Database newTestUserDb() {
  final db = sqlite3.openInMemory();
  UserDatabase.migrate(db);
  return db;
}

/// Reads the real bundled JSON synchronously from disk. Platform asset
/// channels resolve outside the widget tester's fake clock, which makes
/// async asset loads flaky across tests.
class FileIntroContentRepository implements IntroContentRepository {
  @override
  Future<IntroContent> load() async => parseIntroContent(
        jsonDecode(File(ContentAssets.onboardingIntro).readAsStringSync()) as Map<String, dynamic>,
      );
}

/// Records the notification plans the app applies.
class FakeNotificationService implements NotificationService {
  final plans = <List<PlannedNotification>>[];
  bool grant = true;
  final _taps = StreamController<String>.broadcast();

  List<PlannedNotification> get lastPlan => plans.isEmpty ? const [] : plans.last;

  @override
  Future<void> init({required String snoozeLabel}) async {}

  @override
  Future<bool> requestPermission({bool exactAlarms = false}) async => grant;

  @override
  Future<void> apply(List<PlannedNotification> plan) async => plans.add(plan);

  @override
  Stream<String> get taps => _taps.stream;

  void tap(String route) => _taps.add(route);

  @override
  Future<String?> launchRoute() async => null;
}

class FakeCompass implements CompassSource {
  FakeCompass({this.hasSensor = true});

  @override
  final bool hasSensor;
  final controller = StreamController<CompassReading?>.broadcast();

  @override
  Stream<CompassReading?> readings({required double latitude, required double longitude}) => controller.stream;
}

class FakeAuthenticator implements DeviceAuthenticator {
  bool available = true;
  bool succeed = true;
  int prompts = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<bool> authenticate(String reason) async {
    prompts++;
    return succeed;
  }
}

/// Fakes shared by the most recent [buildTestApp] call.
late FakeNotificationService testNotifications;
late FakeCompass testCompass;
late FakeAuthenticator testAuthenticator;

/// In-memory [RecitationPlayer] that records calls and simulates playback.
class FakeRecitationPlayer implements RecitationPlayer {
  final _controller = StreamController<RecitationPlaybackState>.broadcast();
  var _state = const RecitationPlaybackState();
  final calls = <String>[];
  List<String> loaded = const [];

  void _emit(RecitationPlaybackState s) {
    _state = s;
    _controller.add(s);
  }

  @override
  Stream<RecitationPlaybackState> get states => _controller.stream;

  @override
  Future<void> load(List<AudioTrack> tracks, {int initialIndex = 0}) async {
    loaded = [
      for (final t in tracks)
        switch (t) {
          AssetTrack(:final path) => path,
          FileTrack(:final path) => path,
          UrlTrack(:final uri) => uri.toString(),
        },
    ];
    calls.add('load');
    // Like just_audio: the current index is the initial index after loading.
    _emit(_state.copyWith(isReady: true, currentTrack: initialIndex, hasCompleted: false));
  }

  @override
  Future<void> play() async {
    calls.add('play');
    _emit(_state.copyWith(isPlaying: true, currentTrack: _state.currentTrack ?? 0));
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    _emit(_state.copyWith(isPlaying: false));
  }

  @override
  Future<void> playFrom(int index) async {
    calls.add('playFrom:$index');
    _emit(_state.copyWith(isPlaying: true, currentTrack: index));
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
    _emit(_state.copyWith(isPlaying: false, clearTrack: true));
  }

  @override
  Future<void> setSpeed(double speed) async => calls.add('speed:$speed');

  @override
  Future<void> setLoop(RecitationLoop loop) async => calls.add('loop:${loop.name}');

  /// Simulates the player reaching the end of the playlist.
  void complete() => _emit(_state.copyWith(isPlaying: false, hasCompleted: true, clearTrack: true));

  /// Simulates the player moving on to [index].
  void advanceTo(int index) => _emit(_state.copyWith(currentTrack: index));

  @override
  Future<void> dispose() async {
    calls.add('dispose');
    await _controller.close();
  }
}

Future<(Widget, SharedPreferences, List<FakeRecitationPlayer>)> buildTestApp({
  Map<String, Object> prefs = const {},
  Database? userDb,
  DateTime? now,
  bool compassSensor = true,
}) async {
  tzdata.initializeTimeZones();
  testNotifications = FakeNotificationService();
  testCompass = FakeCompass(hasSensor: compassSensor);
  testAuthenticator = FakeAuthenticator();
  testShare = FakeShareService();
  testLetterVoice = FakeLetterVoice();
  SharedPreferences.setMockInitialValues(prefs);
  final instance = await SharedPreferences.getInstance();
  final players = <FakeRecitationPlayer>[];
  final app = ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(instance),
      introContentRepositoryProvider.overrideWithValue(FileIntroContentRepository()),
      quranDatabaseProvider.overrideWithValue(testQuranDb),
      userDatabaseProvider.overrideWithValue(userDb ?? newTestUserDb()),
      appSupportDirectoryProvider.overrideWithValue(Directory.systemTemp.createTempSync('hidayah_test')),
      notificationServiceProvider.overrideWithValue(testNotifications),
      compassSourceProvider.overrideWithValue(testCompass),
      deviceAuthenticatorProvider.overrideWithValue(testAuthenticator),
      learningContentProvider.overrideWithValue(testLearningContent),
      hadithDatabaseProvider.overrideWith((ref) => testHadithDb),
      shareServiceProvider.overrideWithValue(testShare),
      transliterationProvider.overrideWith((ref) => testTransliteration),
      letterVoiceProvider.overrideWithValue(testLetterVoice),
      practiceSeedProvider.overrideWithValue(7),
      wordAudioFetcherProvider.overrideWithValue((uri, file) async {
        testFetchedWords.add(uri);
        // Synchronous: async file IO does not complete under the test clock.
        file.parent.createSync(recursive: true);
        file.writeAsBytesSync(const [0]);
      }),
      if (now != null) clockProvider.overrideWithValue(() => now),
      recitationPlayerFactoryProvider.overrideWithValue(() {
        final p = FakeRecitationPlayer();
        players.add(p);
        return p;
      }),
    ],
    child: const HidayahApp(),
  );
  return (app, instance, players);
}
