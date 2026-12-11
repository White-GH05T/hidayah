import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/preferences_service.dart';
import '../../data/city_repository.dart';
import '../../data/location_service.dart';
import '../../domain/prayer_calculator.dart';
import '../../domain/prayer_models.dart';

/// Current time source; overridden in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final prayerCalculatorProvider = Provider<PrayerCalculator>((ref) => const PrayerCalculator());

final cityRepositoryProvider = Provider<CityRepository>((ref) => CityRepository(rootBundle));

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(ref.watch(cityRepositoryProvider)),
);

class SavedLocationController extends Notifier<SavedLocation?> {
  @override
  SavedLocation? build() {
    final raw = ref.read(preferencesServiceProvider).prayerLocation;
    if (raw == null) return null;
    try {
      return SavedLocation.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    }
  }

  Future<void> set(SavedLocation location) async {
    state = location;
    await ref.read(preferencesServiceProvider).setPrayerLocation(jsonEncode(location.toJson()));
    // First location: suggest the method commonly used in that country.
    final settings = ref.read(prayerSettingsProvider);
    if (settings.method == null && location.countryCode.isNotEmpty) {
      await ref
          .read(prayerSettingsProvider.notifier)
          .update((s) => s.copyWith(method: PrayerMethod.suggestedFor(location.countryCode)));
    }
  }
}

final savedLocationProvider = NotifierProvider<SavedLocationController, SavedLocation?>(SavedLocationController.new);

class PrayerSettingsController extends Notifier<PrayerSettings> {
  @override
  PrayerSettings build() {
    final raw = ref.read(preferencesServiceProvider).prayerSettings;
    if (raw == null) return const PrayerSettings();
    try {
      return PrayerSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return const PrayerSettings();
    }
  }

  Future<void> update(PrayerSettings Function(PrayerSettings) change) async {
    state = change(state);
    await ref.read(preferencesServiceProvider).setPrayerSettings(jsonEncode(state.toJson()));
  }
}

final prayerSettingsProvider = NotifierProvider<PrayerSettingsController, PrayerSettings>(PrayerSettingsController.new);

/// Location + method, only when both are configured. Prayer times are never
/// shown without them.
final prayerConfigProvider = Provider<(SavedLocation, PrayerSettings)?>((ref) {
  final location = ref.watch(savedLocationProvider);
  final settings = ref.watch(prayerSettingsProvider);
  if (location == null || settings.method == null) return null;
  return (location, settings);
});

/// Times for a calendar date at the configured location.
final prayerDayProvider = Provider.family<PrayerDay?, DateTime>((ref, date) {
  final config = ref.watch(prayerConfigProvider);
  if (config == null) return null;
  return ref.watch(prayerCalculatorProvider).day(date, config.$1, config.$2);
});

/// Per-prayer notification switches.
class PrayerAlertsController extends Notifier<PrayerAlertSettings> {
  @override
  PrayerAlertSettings build() {
    final raw = ref.read(preferencesServiceProvider).prayerAlerts;
    if (raw == null) return const PrayerAlertSettings();
    try {
      return PrayerAlertSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return const PrayerAlertSettings();
    }
  }

  Future<void> update(PrayerAlertSettings Function(PrayerAlertSettings) change) async {
    state = change(state);
    await ref.read(preferencesServiceProvider).setPrayerAlerts(jsonEncode(state.toJson()));
  }
}

final prayerAlertsProvider = NotifierProvider<PrayerAlertsController, PrayerAlertSettings>(PrayerAlertsController.new);

class PrayerAlertSettings {
  const PrayerAlertSettings({this.enabled = const {}, this.sound = true, this.minutesBefore = 0});

  final Set<PrayerName> enabled;

  /// Play the default notification sound (otherwise silent / vibrate).
  final bool sound;

  /// Optional early reminder (0 = at the prayer time).
  final int minutesBefore;

  bool isOn(PrayerName p) => enabled.contains(p);

  PrayerAlertSettings copyWith({Set<PrayerName>? enabled, bool? sound, int? minutesBefore}) => PrayerAlertSettings(
        enabled: enabled ?? this.enabled,
        sound: sound ?? this.sound,
        minutesBefore: minutesBefore ?? this.minutesBefore,
      );

  Map<String, Object> toJson() =>
      {'enabled': [for (final p in enabled) p.name], 'sound': sound, 'minutesBefore': minutesBefore};

  factory PrayerAlertSettings.fromJson(Map<String, dynamic> j) => PrayerAlertSettings(
        enabled: {
          for (final n in (j['enabled'] as List? ?? const []))
            ?PrayerName.values.where((p) => p.name == n && p.isPrayer).firstOrNull,
        },
        sound: j['sound'] as bool? ?? true,
        minutesBefore: ((j['minutesBefore'] as int?) ?? 0).clamp(0, 60),
      );
}
