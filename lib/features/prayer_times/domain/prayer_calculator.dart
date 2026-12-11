import 'dart:math' as math;

import 'package:adhan/adhan.dart' as adhan;
import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

import 'prayer_models.dart';

/// Pure prayer-time maths on top of the Adhan library. Every result depends
/// only on the given location and settings – nothing is assumed.
class PrayerCalculator {
  const PrayerCalculator();

  adhan.CalculationParameters _parameters(PrayerSettings s) {
    final params = s.method!.adhanMethod.getParameters()
      ..madhab = s.asr == AsrMethod.hanafi ? adhan.Madhab.hanafi : adhan.Madhab.shafi
      ..highLatitudeRule = switch (s.highLatitude) {
        HighLatitudeMethod.middleOfTheNight => adhan.HighLatitudeRule.middle_of_the_night,
        HighLatitudeMethod.seventhOfTheNight => adhan.HighLatitudeRule.seventh_of_the_night,
        HighLatitudeMethod.twilightAngle => adhan.HighLatitudeRule.twilight_angle,
      };
    final a = s.adjustments;
    params.adjustments = adhan.PrayerAdjustments(
      fajr: a[PrayerName.fajr] ?? 0,
      sunrise: a[PrayerName.sunrise] ?? 0,
      dhuhr: a[PrayerName.dhuhr] ?? 0,
      asr: a[PrayerName.asr] ?? 0,
      maghrib: a[PrayerName.maghrib] ?? 0,
      isha: a[PrayerName.isha] ?? 0,
    );
    return params;
  }

  /// Times for [date] (a calendar date at the location).
  PrayerDay day(DateTime date, SavedLocation location, PrayerSettings settings) {
    if (settings.method == null) throw StateError('No calculation method configured');
    final zone = tz.getLocation(location.timezone);
    final times = adhan.PrayerTimes.utc(
      adhan.Coordinates(location.latitude, location.longitude),
      adhan.DateComponents(date.year, date.month, date.day),
      _parameters(settings),
    );
    tz.TZDateTime local(DateTime utc) => tz.TZDateTime.from(utc, zone);
    return PrayerDay(DateTime(date.year, date.month, date.day), {
      PrayerName.fajr: local(times.fajr),
      PrayerName.sunrise: local(times.sunrise),
      PrayerName.dhuhr: local(times.dhuhr),
      PrayerName.asr: local(times.asr),
      PrayerName.maghrib: local(times.maghrib),
      PrayerName.isha: local(times.isha),
    });
  }

  /// "Today" at the location, which may differ from the device's date.
  DateTime localDate(DateTime now, SavedLocation location) {
    final t = tz.TZDateTime.from(now, tz.getLocation(location.timezone));
    return DateTime(t.year, t.month, t.day);
  }

  /// The next of the five prayers after [now] (sunrise is skipped).
  NextPrayer next(DateTime now, SavedLocation location, PrayerSettings settings) {
    final today = localDate(now, location);
    for (final d in [today, today.add(const Duration(days: 1))]) {
      final day = this.day(d, location, settings);
      for (final p in PrayerName.prayers) {
        if (day[p].isAfter(now)) return NextPrayer(p, day[p]);
      }
    }
    throw StateError('No next prayer found');
  }

  /// The prayer whose time has started and not yet ended, if any.
  PrayerName? current(DateTime now, PrayerDay today) {
    PrayerName? current;
    for (final p in PrayerName.values) {
      if (!today[p].isAfter(now)) current = p;
    }
    return current == PrayerName.sunrise ? null : current;
  }
}

/// Hijri (Umm al-Qura) date with a user adjustment for local moon sighting.
class HijriDate {
  HijriDate._(this.day, this.month, this.year);

  factory HijriDate.from(DateTime date, {int adjustment = 0}) {
    final h = HijriCalendar.fromDate(date.add(Duration(days: adjustment)));
    return HijriDate._(h.hDay, h.hMonth, h.hYear);
  }

  final int day;
  final int month;
  final int year;

  static const monthsEn = [
    'Muharram', 'Safar', 'Rabiʿ al-Awwal', 'Rabiʿ al-Thani', 'Jumada al-Ula', 'Jumada al-Akhirah',
    'Rajab', 'Shaʿban', 'Ramadan', 'Shawwal', 'Dhu al-Qaʿdah', 'Dhu al-Hijjah',
  ];
  static const monthsTa = [
    'முஹர்ரம்', 'ஸஃபர்', 'ரபீஉல் அவ்வல்', 'ரபீஉல் ஆகிர்', 'ஜுமாதல் ஊலா', 'ஜுமாதல் ஆகிரா',
    'ரஜப்', 'ஷஃபான்', 'ரமழான்', 'ஷவ்வால்', 'துல் கஃதா', 'துல் ஹஜ்',
  ];
  static const monthsAr = [
    'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة',
    'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة',
  ];

  String monthName(String languageCode) => switch (languageCode) {
        'ta' => monthsTa[month - 1],
        'ar' => monthsAr[month - 1],
        _ => monthsEn[month - 1],
      };

  String format(String languageCode) => languageCode == 'ar'
      ? '$day ${monthName('ar')} $year هـ'
      : '$day ${monthName(languageCode)} $year AH';
}

/// Great-circle bearing and distance to the Kaaba.
abstract final class QiblaMath {
  static const kaabaLatitude = 21.4225;
  static const kaabaLongitude = 39.8262;
  static const _earthRadiusKm = 6371.0088;

  static double _rad(double d) => d * math.pi / 180;
  static double _deg(double r) => r * 180 / math.pi;

  /// Initial bearing from the given point to the Kaaba, degrees clockwise
  /// from true north (0–360).
  static double bearing(double latitude, double longitude) {
    final p1 = _rad(latitude), p2 = _rad(kaabaLatitude);
    final dl = _rad(kaabaLongitude - longitude);
    final y = math.sin(dl) * math.cos(p2);
    final x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
    return (_deg(math.atan2(y, x)) + 360) % 360;
  }

  /// Haversine distance to the Kaaba in kilometres.
  static double distanceKm(double latitude, double longitude) => haversineKm(latitude, longitude, kaabaLatitude, kaabaLongitude);

  static double haversineKm(double lat1, double lng1, double lat2, double lng2) {
    final dp = _rad(lat2 - lat1), dl = _rad(lng2 - lng1);
    final a = math.pow(math.sin(dp / 2), 2) + math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.pow(math.sin(dl / 2), 2);
    return 2 * _earthRadiusKm * math.asin(math.sqrt(a));
  }

  /// Signed smallest difference between two headings (-180, 180].
  static double angleDelta(double from, double to) {
    var d = (to - from) % 360;
    if (d > 180) d -= 360;
    if (d <= -180) d += 360;
    return d;
  }
}
