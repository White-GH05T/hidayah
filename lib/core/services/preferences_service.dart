import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Overridden in `main()` with the real instance once it has loaded, so the
/// rest of the app can read preferences synchronously.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider must be overridden'),
);

final preferencesServiceProvider = Provider<PreferencesService>(
  (ref) => PreferencesService(ref.watch(sharedPreferencesProvider)),
);

/// Small key/value settings. Larger user data (bookmarks, notes, diary,
/// reading history) goes to the SQLite user database from Phase 2.
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  static const _onboardingCompleted = 'onboarding.completed.v1';
  static const _appearance = 'appearance.mode';
  static const _localeCode = 'locale.code';
  static const _readingPreferences = 'reading.preferences.v1';
  static const _recitationPreferences = 'recitation.preferences.v1';
  static const _fingerReadingPreferences = 'finger.preferences.v1';
  static const _prayerLocation = 'prayer.location.v1';
  static const _prayerSettings = 'prayer.settings.v1';
  static const _prayerAlerts = 'prayer.alerts.v1';
  static const _privacyLock = 'privacy.lock.v1';
  static const _hadithDisplay = 'hadith.display.v1';
  static const _pronunciationGuide = 'pronunciation.guide.v1';

  bool get onboardingCompleted => _prefs.getBool(_onboardingCompleted) ?? false;
  Future<void> setOnboardingCompleted(bool value) =>
      _prefs.setBool(_onboardingCompleted, value);

  String? get appearance => _prefs.getString(_appearance);
  Future<void> setAppearance(String value) => _prefs.setString(_appearance, value);

  String? get readingPreferences => _prefs.getString(_readingPreferences);
  Future<void> setReadingPreferences(String json) => _prefs.setString(_readingPreferences, json);

  String? get recitationPreferences => _prefs.getString(_recitationPreferences);
  Future<void> setRecitationPreferences(String json) => _prefs.setString(_recitationPreferences, json);

  String? get fingerReadingPreferences => _prefs.getString(_fingerReadingPreferences);
  Future<void> setFingerReadingPreferences(String json) => _prefs.setString(_fingerReadingPreferences, json);

  String? get prayerLocation => _prefs.getString(_prayerLocation);
  Future<void> setPrayerLocation(String json) => _prefs.setString(_prayerLocation, json);

  String? get prayerSettings => _prefs.getString(_prayerSettings);
  Future<void> setPrayerSettings(String json) => _prefs.setString(_prayerSettings, json);

  String? get prayerAlerts => _prefs.getString(_prayerAlerts);
  Future<void> setPrayerAlerts(String json) => _prefs.setString(_prayerAlerts, json);

  bool get privacyLock => _prefs.getBool(_privacyLock) ?? false;
  Future<void> setPrivacyLock(bool value) => _prefs.setBool(_privacyLock, value);

  String? get hadithDisplay => _prefs.getString(_hadithDisplay);
  Future<void> setHadithDisplay(String json) => _prefs.setString(_hadithDisplay, json);

  String? get pronunciationGuide => _prefs.getString(_pronunciationGuide);
  Future<void> setPronunciationGuide(String value) => _prefs.setString(_pronunciationGuide, value);

  String? get localeCode => _prefs.getString(_localeCode);
  Future<void> setLocaleCode(String? value) =>
      value == null ? _prefs.remove(_localeCode) : _prefs.setString(_localeCode, value);
}
