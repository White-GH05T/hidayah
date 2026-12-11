import 'dart:io' show Directory;

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/services/database_files.dart';
import 'core/services/database_providers.dart';
import 'core/services/preferences_service.dart';
import 'core/services/user_database.dart';
import 'features/learning/presentation/learning_providers.dart';
import 'features/recitation/presentation/controllers/recitation_providers.dart';

Future<void> main() async {
  // Clean browser URLs (quran.aruran.in/qibla instead of /#/qibla). No-op
  // on Android and iOS.
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  installErrorHandlers();
  await startApp();
}

/// Errors are logged on the device only – the app sends nothing anywhere.
/// In release builds a broken widget shows a calm placeholder instead of the
/// red error screen.
void installErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled error: $error\n$stack');
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (details) => const Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Icon(Icons.error_outline_rounded, color: Color(0xFF8A8A8A)),
          ),
        );
  }
}

Future<void> startApp() async {
  try {
    await _start();
  } catch (error, stack) {
    debugPrint('Startup failed: $error\n$stack');
    runApp(StartupErrorApp(onRetry: startApp));
  }
}

Future<void> _start() async {
  // Timezone database: prayer times are computed in the location's zone and
  // notifications are scheduled in the device's zone.
  tzdata.initializeTimeZones();
  try {
    tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
  } catch (_) {
    tz.setLocalLocation(tz.UTC);
  }
  // Runs behind the native splash. The Quran database is copied from assets
  // only on first launch or when a new content version ships.
  final (prefs, quranDb, userDb, supportDir, learning) = await (
    SharedPreferences.getInstance(),
    DatabaseFiles.openQuran(),
    DatabaseFiles.openUser(),
    // The browser has no app folder: recitation streams and word audio is
    // fetched from its URL (the service worker caches what was heard).
    kIsWeb ? Future.value(Directory('/')) : getApplicationSupportDirectory(),
    loadLearningContent(),
  ).wait;
  UserDatabase.migrate(userDb);
  // Recitation is spoken content: play through the silent switch on iOS and
  // duck/pause correctly for calls and other apps.
  try {
    await (await AudioSession.instance).configure(const AudioSessionConfiguration.speech());
  } catch (e) {
    if (!kIsWeb) rethrow;
  }
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        quranDatabaseProvider.overrideWithValue(quranDb),
        userDatabaseProvider.overrideWithValue(userDb),
        appSupportDirectoryProvider.overrideWithValue(supportDir),
        learningContentProvider.overrideWithValue(learning),
      ],
      child: const HidayahApp(),
    ),
  );
}

/// Shown when the databases cannot be opened (for example when the device is
/// out of storage), instead of hanging on the splash screen. Uses no
/// localisation or theme so it works even if those failed to load.
class StartupErrorApp extends StatelessWidget {
  const StartupErrorApp({super.key, required this.onRetry});

  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final ar = PlatformDispatcher.instance.locale.languageCode == 'ar';
    final ta = PlatformDispatcher.instance.locale.languageCode == 'ta';
    final message = ta
        ? 'ஹிதாயாவைத் திறக்க முடியவில்லை. சாதனத்தில் போதுமான இடம் உள்ளதா எனச் சரிபார்த்து மீண்டும் முயற்சிக்கவும்.'
        : ar
            ? 'تعذّر فتح تطبيق هداية. تأكد من وجود مساحة كافية على الجهاز ثم حاول مرة أخرى.'
            : 'Hidayah could not start. Please check that the device has free storage, then try again.';
    final retry = ta ? 'மீண்டும் முயற்சி' : ar ? 'حاول مرة أخرى' : 'Try again';
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFFBF8F1),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.storage_rounded, size: 48, color: Color(0xFF0E4D3B)),
                  const SizedBox(height: 16),
                  Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.5)),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: onRetry, child: Text(retry)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

