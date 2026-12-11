import 'package:adhan/adhan.dart' as adhan;
import 'package:meta/meta.dart';
import 'package:timezone/timezone.dart' as tz;

/// Where prayer times are calculated for. Always carries an IANA timezone so
/// times are shown in that place's local time (also for a manually chosen
/// city in another country).
@immutable
class SavedLocation {
  const SavedLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.timezone,
    required this.source,
    this.region = '',
    this.countryCode = '',
    this.countryName = '',
  });

  final String name;
  final String region;
  final String countryCode;
  final String countryName;
  final double latitude;
  final double longitude;
  final String timezone;
  final LocationSource source;

  String get label => [name, if (region.isNotEmpty && region != name) region, if (countryName.isNotEmpty) countryName]
      .join(', ');

  Map<String, Object> toJson() => {
        'name': name,
        'region': region,
        'countryCode': countryCode,
        'countryName': countryName,
        'latitude': latitude,
        'longitude': longitude,
        'timezone': timezone,
        'source': source.name,
      };

  static SavedLocation? fromJson(Map<String, dynamic> j) {
    final lat = j['latitude'], lng = j['longitude'], tzName = j['timezone'];
    if (lat is! num || lng is! num || tzName is! String) return null;
    return SavedLocation(
      name: j['name'] as String? ?? '',
      region: j['region'] as String? ?? '',
      countryCode: j['countryCode'] as String? ?? '',
      countryName: j['countryName'] as String? ?? '',
      latitude: lat.toDouble(),
      longitude: lng.toDouble(),
      timezone: tzName,
      source: LocationSource.values.firstWhere((s) => s.name == j['source'], orElse: () => LocationSource.manual),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SavedLocation &&
      other.latitude == latitude &&
      other.longitude == longitude &&
      other.timezone == timezone &&
      other.name == name;

  @override
  int get hashCode => Object.hash(latitude, longitude, timezone, name);
}

enum LocationSource { gps, manual }

/// Calculation methods offered (all from the Adhan library, which implements
/// the published parameters of each authority).
enum PrayerMethod {
  muslimWorldLeague(adhan.CalculationMethod.muslim_world_league),
  karachi(adhan.CalculationMethod.karachi),
  ummAlQura(adhan.CalculationMethod.umm_al_qura),
  egyptian(adhan.CalculationMethod.egyptian),
  northAmerica(adhan.CalculationMethod.north_america),
  dubai(adhan.CalculationMethod.dubai),
  qatar(adhan.CalculationMethod.qatar),
  kuwait(adhan.CalculationMethod.kuwait),
  moonsightingCommittee(adhan.CalculationMethod.moon_sighting_committee),
  singapore(adhan.CalculationMethod.singapore),
  turkey(adhan.CalculationMethod.turkey),
  tehran(adhan.CalculationMethod.tehran);

  const PrayerMethod(this.adhanMethod);
  final adhan.CalculationMethod adhanMethod;

  /// Commonly used method for a country (ISO code); the user can change it.
  static PrayerMethod suggestedFor(String countryCode) => switch (countryCode) {
        'IN' || 'PK' || 'BD' || 'LK' || 'AF' || 'NP' => karachi,
        'SA' || 'YE' => ummAlQura,
        'AE' || 'OM' => dubai,
        'QA' || 'BH' => qatar,
        'KW' => kuwait,
        'EG' || 'SD' || 'LY' || 'SY' || 'LB' || 'IQ' || 'JO' || 'PS' => egyptian,
        'US' || 'CA' => northAmerica,
        'SG' || 'MY' || 'ID' || 'BN' => singapore,
        'TR' => turkey,
        'IR' => tehran,
        'GB' => moonsightingCommittee,
        _ => muslimWorldLeague,
      };
}

enum AsrMethod { standard, hanafi }

enum HighLatitudeMethod { middleOfTheNight, seventhOfTheNight, twilightAngle }

/// The five daily prayers plus sunrise (shown, never notified as a prayer).
enum PrayerName {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  bool get isPrayer => this != sunrise;
  static const prayers = [fajr, dhuhr, asr, maghrib, isha];
}

@immutable
class PrayerSettings {
  const PrayerSettings({
    this.method,
    this.asr = AsrMethod.standard,
    this.highLatitude = HighLatitudeMethod.middleOfTheNight,
    this.adjustments = const {},
    this.hijriAdjustment = 0,
  });

  /// Null until the user confirms a method.
  final PrayerMethod? method;
  final AsrMethod asr;
  final HighLatitudeMethod highLatitude;

  /// Minutes added to each time (local mosque timetables often differ).
  final Map<PrayerName, int> adjustments;

  /// Days added to the Umm al-Qura Hijri date to match local moon sighting.
  final int hijriAdjustment;

  PrayerSettings copyWith({
    PrayerMethod? method,
    AsrMethod? asr,
    HighLatitudeMethod? highLatitude,
    Map<PrayerName, int>? adjustments,
    int? hijriAdjustment,
  }) =>
      PrayerSettings(
        method: method ?? this.method,
        asr: asr ?? this.asr,
        highLatitude: highLatitude ?? this.highLatitude,
        adjustments: adjustments ?? this.adjustments,
        hijriAdjustment: hijriAdjustment ?? this.hijriAdjustment,
      );

  Map<String, Object?> toJson() => {
        'method': method?.name,
        'asr': asr.name,
        'highLatitude': highLatitude.name,
        'adjustments': {for (final e in adjustments.entries) e.key.name: e.value},
        'hijriAdjustment': hijriAdjustment,
      };

  factory PrayerSettings.fromJson(Map<String, dynamic> j) => PrayerSettings(
        method: PrayerMethod.values.where((m) => m.name == j['method']).firstOrNull,
        asr: AsrMethod.values.firstWhere((a) => a.name == j['asr'], orElse: () => AsrMethod.standard),
        highLatitude: HighLatitudeMethod.values
            .firstWhere((h) => h.name == j['highLatitude'], orElse: () => HighLatitudeMethod.middleOfTheNight),
        adjustments: {
          for (final e in ((j['adjustments'] as Map?) ?? const {}).entries)
            if (PrayerName.values.where((p) => p.name == e.key).firstOrNull case final p?)
              if (e.value is int) p: (e.value as int).clamp(-60, 60),
        },
        hijriAdjustment: ((j['hijriAdjustment'] as int?) ?? 0).clamp(-2, 2),
      );

  @override
  bool operator ==(Object other) =>
      other is PrayerSettings &&
      other.method == method &&
      other.asr == asr &&
      other.highLatitude == highLatitude &&
      _mapEquals(other.adjustments, adjustments) &&
      other.hijriAdjustment == hijriAdjustment;

  @override
  int get hashCode => Object.hash(method, asr, highLatitude, Object.hashAllUnordered(adjustments.entries.map((e) => (e.key, e.value))), hijriAdjustment);
}

/// One day's times, in the location's timezone.
@immutable
class PrayerDay {
  const PrayerDay(this.date, this.times);

  /// The calendar date at the location.
  final DateTime date;
  final Map<PrayerName, tz.TZDateTime> times;

  tz.TZDateTime operator [](PrayerName p) => times[p]!;
}

@immutable
class NextPrayer {
  const NextPrayer(this.prayer, this.time);
  final PrayerName prayer;
  final tz.TZDateTime time;
}

bool _mapEquals<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length && a.entries.every((e) => b.containsKey(e.key) && b[e.key] == e.value);
