// Development check: compares our prayer times with the AlAdhan.com API for
// a few cities and methods. Run: dart run tool/checks/verify_prayer_times.dart
import 'dart:convert';
import 'dart:io';

import 'package:hidayah/features/prayer_times/domain/prayer_calculator.dart';
import 'package:hidayah/features/prayer_times/domain/prayer_models.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

Future<void> main() async {
  tzdata.initializeTimeZones();
  const calc = PrayerCalculator();
  final cases = [
    ('Chennai', 13.0878, 80.2785, 'Asia/Kolkata', PrayerMethod.karachi, 1, AsrMethod.standard, 0),
    ('Chennai Hanafi', 13.0878, 80.2785, 'Asia/Kolkata', PrayerMethod.karachi, 1, AsrMethod.hanafi, 1),
    ('Makkah', 21.4266, 39.8256, 'Asia/Riyadh', PrayerMethod.ummAlQura, 4, AsrMethod.standard, 0),
    ('London', 51.5085, -0.1257, 'Europe/London', PrayerMethod.muslimWorldLeague, 3, AsrMethod.standard, 0),
    ('New York', 40.7143, -74.006, 'America/New_York', PrayerMethod.northAmerica, 2, AsrMethod.standard, 0),
    ('Colombo', 6.9355, 79.8487, 'Asia/Colombo', PrayerMethod.karachi, 1, AsrMethod.standard, 0),
  ];
  final client = HttpClient();
  var worst = 0;
  for (final (name, lat, lng, zone, method, apiMethod, asr, school) in cases) {
    final date = DateTime(2026, 11, 10);
    final loc = SavedLocation(name: name, latitude: lat, longitude: lng, timezone: zone, source: LocationSource.manual);
    final day = calc.day(date, loc, PrayerSettings(method: method, asr: asr));
    final url = 'https://api.aladhan.com/v1/timings/10-11-2026?latitude=$lat&longitude=$lng&method=$apiMethod&school=$school&timezonestring=$zone';
    final res = await (await client.getUrl(Uri.parse(url))).close();
    final t = jsonDecode(await utf8.decodeStream(res))['data']['timings'] as Map<String, dynamic>;
    final parts = <String>[];
    for (final (p, key) in [(PrayerName.fajr, 'Fajr'), (PrayerName.sunrise, 'Sunrise'), (PrayerName.dhuhr, 'Dhuhr'), (PrayerName.asr, 'Asr'), (PrayerName.maghrib, 'Maghrib'), (PrayerName.isha, 'Isha')]) {
      final ours = day[p];
      final hm = (t[key] as String).substring(0, 5).split(':');
      final api = int.parse(hm[0]) * 60 + int.parse(hm[1]);
      final diff = (ours.hour * 60 + ours.minute) - api;
      if (diff.abs() > worst) worst = diff.abs();
      parts.add('$key ${ours.hour.toString().padLeft(2, '0')}:${ours.minute.toString().padLeft(2, '0')}/${t[key]} (${diff >= 0 ? '+' : ''}$diff)');
    }
    stdout.writeln('$name: ${parts.join('  ')}');
  }
  client.close();
  stdout.writeln('Largest difference: $worst min');
}
