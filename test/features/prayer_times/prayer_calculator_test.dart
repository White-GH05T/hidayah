import 'dart:io';
import 'dart:math' as math;

import 'package:adhan/adhan.dart' as adhan;
import 'package:hidayah/features/prayer_times/data/city_repository.dart';
import 'package:hidayah/features/prayer_times/domain/prayer_calculator.dart';
import 'package:hidayah/features/prayer_times/domain/prayer_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Reads assets straight from the project directory.
class _FileBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(File(key).readAsBytesSync());
}

void main() {
  setUpAll(tzdata.initializeTimeZones);
  const calc = PrayerCalculator();
  const makkah = SavedLocation(
    name: 'Makkah', latitude: 21.4266, longitude: 39.8256, timezone: 'Asia/Riyadh', source: LocationSource.manual);
  const chennai = SavedLocation(
    name: 'Chennai', latitude: 13.0878, longitude: 80.2785, timezone: 'Asia/Kolkata', source: LocationSource.manual, countryCode: 'IN');
  String hm(tz.TZDateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  group('prayer times', () {
    // Reference values cross-checked against the AlAdhan.com API (±1 min,
    // see tool/checks/verify_prayer_times.dart).
    test('Makkah, Umm al-Qura, 10 Nov 2026', () {
      final day = calc.day(DateTime(2026, 11, 10), makkah, const PrayerSettings(method: PrayerMethod.ummAlQura));
      expect(hm(day[PrayerName.fajr]), '05:10');
      expect(hm(day[PrayerName.sunrise]), '06:29');
      expect(hm(day[PrayerName.dhuhr]), '12:05');
      expect(hm(day[PrayerName.maghrib]), '17:40');
      expect(hm(day[PrayerName.isha]), '19:10');
      expect(day[PrayerName.fajr].location.name, 'Asia/Riyadh');
    });

    test('Hanafi Asr is later than the standard Asr', () {
      final standard = calc.day(DateTime(2026, 11, 10), chennai, const PrayerSettings(method: PrayerMethod.karachi));
      final hanafi = calc.day(
          DateTime(2026, 11, 10), chennai, const PrayerSettings(method: PrayerMethod.karachi, asr: AsrMethod.hanafi));
      expect(hanafi[PrayerName.asr].isAfter(standard[PrayerName.asr]), isTrue);
      expect(hm(hanafi[PrayerName.asr]), anyOf('16:03', '16:04'));
    });

    test('times are in the location timezone, not the device timezone', () {
      final day = calc.day(DateTime(2026, 11, 10), chennai, const PrayerSettings(method: PrayerMethod.karachi));
      expect(day[PrayerName.fajr].timeZoneOffset, const Duration(hours: 5, minutes: 30));
    });

    test('per-prayer adjustments shift only that prayer', () {
      const base = PrayerSettings(method: PrayerMethod.karachi);
      final a = calc.day(DateTime(2026, 11, 10), chennai, base);
      final b = calc.day(DateTime(2026, 11, 10), chennai, base.copyWith(adjustments: {PrayerName.isha: 5}));
      expect(b[PrayerName.isha].difference(a[PrayerName.isha]), const Duration(minutes: 5));
      expect(b[PrayerName.fajr], a[PrayerName.fajr]);
    });

    test('next prayer rolls over to tomorrow’s Fajr after Isha, skipping sunrise', () {
      const s = PrayerSettings(method: PrayerMethod.karachi);
      final today = calc.day(DateTime(2026, 11, 10), chennai, s);
      final afterIsha = today[PrayerName.isha].add(const Duration(minutes: 1));
      final next = calc.next(afterIsha, chennai, s);
      expect(next.prayer, PrayerName.fajr);
      expect(next.time.day, 11);

      final afterFajr = today[PrayerName.fajr].add(const Duration(minutes: 1));
      expect(calc.next(afterFajr, chennai, s).prayer, PrayerName.dhuhr);
      expect(calc.current(afterFajr, today), PrayerName.fajr);
      expect(calc.current(today[PrayerName.sunrise].add(const Duration(minutes: 1)), today), isNull);
    });

    test('no method configured -> no times', () {
      expect(() => calc.day(DateTime(2026, 11, 10), chennai, const PrayerSettings()), throwsStateError);
    });

    test('suggested methods by country', () {
      expect(PrayerMethod.suggestedFor('IN'), PrayerMethod.karachi);
      expect(PrayerMethod.suggestedFor('LK'), PrayerMethod.karachi);
      expect(PrayerMethod.suggestedFor('SA'), PrayerMethod.ummAlQura);
      expect(PrayerMethod.suggestedFor('US'), PrayerMethod.northAmerica);
      expect(PrayerMethod.suggestedFor('FR'), PrayerMethod.muslimWorldLeague);
    });

    test('settings survive JSON round trip and clamp bad values', () {
      const s = PrayerSettings(
        method: PrayerMethod.qatar,
        asr: AsrMethod.hanafi,
        adjustments: {PrayerName.fajr: -3},
        hijriAdjustment: 1,
      );
      expect(PrayerSettings.fromJson(s.toJson()), s);
      final bad = PrayerSettings.fromJson({'method': 'nope', 'hijriAdjustment': 9, 'adjustments': {'isha': 500}});
      expect(bad.method, isNull);
      expect(bad.hijriAdjustment, 2);
      expect(bad.adjustments[PrayerName.isha], 60);
    });
  });

  group('Hijri', () {
    test('known Umm al-Qura dates', () {
      final ramadan = HijriDate.from(DateTime(2025, 3, 1));
      expect([ramadan.day, ramadan.month, ramadan.year], [1, 9, 1446]);
      final eid = HijriDate.from(DateTime(2024, 6, 16));
      expect([eid.day, eid.month, eid.year], [10, 12, 1445]);
      expect(HijriDate.from(DateTime(2025, 3, 1), adjustment: -1).day, isNot(1));
      expect(ramadan.format('en'), '1 Ramadan 1446 AH');
      expect(ramadan.format('ta'), contains('ரமழான்'));
    });
  });

  group('Qibla', () {
    test('known bearings', () {
      expect(QiblaMath.bearing(51.5074, -0.1278), closeTo(119.0, 0.3)); // London
      expect(QiblaMath.bearing(40.7128, -74.0060), closeTo(58.5, 0.3)); // New York
      expect(QiblaMath.bearing(13.0878, 80.2785), closeTo(287.9, 0.3)); // Chennai
    });

    test('matches the Adhan library’s independent Qibla implementation', () {
      final r = math.Random(7);
      for (var i = 0; i < 200; i++) {
        final lat = r.nextDouble() * 140 - 70, lng = r.nextDouble() * 360 - 180;
        final ours = QiblaMath.bearing(lat, lng);
        final theirs = adhan.Qibla(adhan.Coordinates(lat, lng)).direction;
        expect(QiblaMath.angleDelta(ours, theirs).abs(), lessThan(0.05), reason: '$lat,$lng');
      }
    });

    test('distance and heading deltas', () {
      expect(QiblaMath.haversineKm(51.5074, -0.1278, 48.8566, 2.3522), closeTo(343.6, 1.5)); // London–Paris
      expect(QiblaMath.angleDelta(350, 10), 20);
      expect(QiblaMath.angleDelta(10, 350), -20);
      expect(QiblaMath.angleDelta(0, 180), 180);
    });
  });

  group('offline cities', () {
    final cities = CityRepository(_FileBundle());

    test('search by name, most populous first', () async {
      final chennai = await cities.search('chennai');
      expect(chennai.first.countryCode, 'IN');
      expect(chennai.first.timezone, 'Asia/Kolkata');
      expect((await cities.search('makk')).first.name, 'Makkah');
      expect((await cities.search('colombo')).first.countryCode, 'LK');
      expect(await cities.search('c'), isEmpty);
    });

    test('nearest city names a GPS position and gives its timezone', () async {
      final (place, km) = (await cities.nearest(13.06, 80.25))!;
      expect(place.name, 'Chennai');
      expect(km, lessThan(10));
      expect(place.source, LocationSource.gps);
    });
  });
}
