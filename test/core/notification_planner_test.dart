import 'package:hidayah/core/services/notification_planner.dart';
import 'package:hidayah/features/prayer_times/domain/prayer_models.dart';
import 'package:hidayah/features/reminders/domain/reminder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(tzdata.initializeTimeZones);

  const chennai = SavedLocation(
    name: 'Chennai', latitude: 13.0878, longitude: 80.2785, timezone: 'Asia/Kolkata', source: LocationSource.manual);
  const settings = PrayerSettings(method: PrayerMethod.karachi);
  final texts = NotificationTexts(
    prayerName: (p) => p.name,
    prayerTitle: (p) => 'Time for $p',
    prayerBody: (p, place) => '$p in $place',
    earlyBody: (p, m) => '$p in $m min',
  );
  // 10 Nov 2026, 10:00 in Chennai.
  tz.Location zone() => tz.getLocation('Asia/Kolkata');
  DateTime now() => tz.TZDateTime(zone(), 2026, 11, 10, 10);

  List<PlannedNotification> plan({Set<PrayerName> alerts = const {}, List<Reminder> reminders = const [], int before = 0}) =>
      const NotificationPlanner().plan(
        now: now(),
        deviceZone: zone(),
        texts: texts,
        location: chennai,
        settings: settings,
        prayerAlerts: alerts,
        minutesBefore: before,
        reminders: reminders,
      );

  test('nothing is scheduled without alerts or reminders', () {
    expect(plan(), isEmpty);
  });

  test('prayer alerts: only future times, 7 days, unique ids, sorted', () {
    final p = plan(alerts: {PrayerName.fajr, PrayerName.isha});
    // Today's Fajr has passed at 10:00: 1 (Isha today) + 6 days × 2.
    expect(p, hasLength(13));
    expect(p.every((n) => n.when.isAfter(now())), isTrue);
    expect(p.map((n) => n.id).toSet(), hasLength(p.length));
    expect(p.first.title, 'Time for isha');
    for (var i = 1; i < p.length; i++) {
      expect(p[i].when.isAfter(p[i - 1].when), isTrue);
    }
    expect(p.first.route, '/prayer');
  });

  test('stays within the iOS pending limit when reminders are many', () {
    final reminders = [
      for (var i = 1; i <= 40; i++) Reminder(id: i, kind: ReminderKind.custom, title: 'r$i', hour: 7, minute: 0),
    ];
    final p = plan(alerts: PrayerName.prayers.toSet(), reminders: reminders);
    expect(p.length, lessThanOrEqualTo(60));
    expect(p.where((n) => n.channel == NotificationChannel.reminder), hasLength(40));
  });

  test('reminders: daily, weekly per weekday, one-off in the future only', () {
    final p = plan(reminders: [
      const Reminder(id: 1, kind: ReminderKind.quranReading, title: 'Read', hour: 20, minute: 30),
      const Reminder(id: 2, kind: ReminderKind.memorization, title: 'Hifz', hour: 6, minute: 0, weekdays: {1, 5}),
      Reminder(id: 3, kind: ReminderKind.custom, title: 'Past', hour: 9, minute: 0, date: DateTime(2026, 11, 10)),
      Reminder(id: 4, kind: ReminderKind.custom, title: 'Later', hour: 9, minute: 0, date: DateTime(2026, 11, 12)),
      const Reminder(id: 5, kind: ReminderKind.dua, title: 'Off', hour: 9, minute: 0, enabled: false),
    ]);
    final daily = p.singleWhere((n) => n.title == 'Read');
    expect(daily.repeat, NotificationRepeat.daily);
    expect([daily.when.day, daily.when.hour, daily.when.minute], [10, 20, 30]);

    final weekly = p.where((n) => n.title == 'Hifz').toList();
    expect(weekly, hasLength(2));
    expect(weekly.every((n) => n.repeat == NotificationRepeat.weekly), isTrue);
    expect(weekly.map((n) => n.when.weekday).toSet(), {1, 5});

    expect(p.where((n) => n.title == 'Past'), isEmpty);
    expect(p.singleWhere((n) => n.title == 'Later').when.day, 12);
    expect(p.where((n) => n.title == 'Off'), isEmpty);
  });

  test('early alerts are shifted and worded accordingly', () {
    final at = plan(alerts: {PrayerName.dhuhr});
    final early = plan(alerts: {PrayerName.dhuhr}, before: 10);
    expect(at.first.when.difference(early.first.when), const Duration(minutes: 10));
    expect(early.first.body, 'dhuhr in 10 min');
  });

  test('snoozed notifications are outside the managed id range', () {
    final p = plan(alerts: PrayerName.prayers.toSet(), reminders: [
      const Reminder(id: 9999, kind: ReminderKind.custom, title: 'x', hour: 8, minute: 0, weekdays: {7}),
    ]);
    expect(p.every((n) => n.id < NotificationPlanner.snoozeIdBase), isTrue);
  });
}
