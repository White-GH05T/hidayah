import 'package:meta/meta.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../features/prayer_times/domain/prayer_calculator.dart';
import '../../features/prayer_times/domain/prayer_models.dart';
import '../../features/reminders/domain/reminder.dart';

enum NotificationChannel { prayer, prayerSilent, reminder }

enum NotificationRepeat { none, daily, weekly }

@immutable
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    required this.channel,
    this.repeat = NotificationRepeat.none,
    this.route,
  });

  final int id;
  final String title;
  final String body;
  final tz.TZDateTime when;
  final NotificationChannel channel;
  final NotificationRepeat repeat;
  final String? route;

  @override
  String toString() => 'Planned($id, $title, $when, $repeat)';
}

/// Localised text the planner needs (kept out of the planner so it stays
/// pure and testable).
class NotificationTexts {
  const NotificationTexts({required this.prayerName, required this.prayerTitle, required this.prayerBody, required this.earlyBody});

  final String Function(PrayerName) prayerName;

  /// e.g. "Asr" -> "Time for Asr"
  final String Function(String prayer) prayerTitle;

  /// e.g. ("Asr", "Chennai") -> "Asr has begun in Chennai"
  final String Function(String prayer, String place) prayerBody;

  /// e.g. ("Asr", 10) -> "Asr begins in 10 minutes"
  final String Function(String prayer, int minutes) earlyBody;
}

/// Decides which notifications should be pending. Pure: given the same
/// inputs it always returns the same plan.
///
/// iOS keeps at most 64 pending local notifications, so the plan stays at or
/// under [maxPending]: reminders first (they repeat by themselves), then as
/// many days of prayer alerts as fit (up to [maxPrayerDays]). The window is
/// rolled forward each time the app opens.
class NotificationPlanner {
  const NotificationPlanner({this.maxPending = 60, this.maxPrayerDays = 7});

  final int maxPending;
  final int maxPrayerDays;

  static const prayerIdBase = 1000;
  static const reminderIdBase = 100000;

  /// IDs at or above this belong to snoozed notifications and are never
  /// cancelled by a reschedule.
  static const snoozeIdBase = 900000;

  List<PlannedNotification> plan({
    required DateTime now,
    required tz.Location deviceZone,
    required NotificationTexts texts,
    SavedLocation? location,
    PrayerSettings? settings,
    Set<PrayerName> prayerAlerts = const {},
    bool prayerSound = true,
    int minutesBefore = 0,
    List<Reminder> reminders = const [],
    PrayerCalculator calculator = const PrayerCalculator(),
  }) {
    final out = <PlannedNotification>[];
    final nowTz = tz.TZDateTime.from(now, deviceZone);

    // Reminders.
    for (final r in reminders.where((r) => r.enabled)) {
      if (r.isOnce) {
        final d = r.date!;
        final when = tz.TZDateTime(deviceZone, d.year, d.month, d.day, r.hour, r.minute);
        if (when.isAfter(nowTz)) out.add(_reminder(r, 0, when, NotificationRepeat.none));
      } else if (r.isDaily) {
        out.add(_reminder(r, 0, _nextAt(nowTz, r.hour, r.minute), NotificationRepeat.daily));
      } else {
        for (final weekday in r.weekdays) {
          var when = _nextAt(nowTz, r.hour, r.minute);
          while (when.weekday != weekday) {
            when = when.add(const Duration(days: 1));
          }
          out.add(_reminder(r, weekday, when, NotificationRepeat.weekly));
        }
      }
    }

    // Prayer alerts, as many days as fit.
    final alerts = PrayerName.prayers.where(prayerAlerts.contains).toList();
    if (location != null && settings?.method != null && alerts.isNotEmpty) {
      final room = maxPending - out.length;
      final days = (room ~/ alerts.length).clamp(0, maxPrayerDays);
      final today = calculator.localDate(now, location);
      for (var d = 0; d < days; d++) {
        final day = calculator.day(today.add(Duration(days: d)), location, settings!);
        for (final p in alerts) {
          final at = day[p].subtract(Duration(minutes: minutesBefore));
          if (!at.isAfter(now)) continue;
          final name = texts.prayerName(p);
          out.add(PlannedNotification(
            id: prayerIdBase + d * 10 + p.index,
            title: texts.prayerTitle(name),
            body: minutesBefore > 0 ? texts.earlyBody(name, minutesBefore) : texts.prayerBody(name, location.name),
            when: tz.TZDateTime.from(at, deviceZone),
            channel: prayerSound ? NotificationChannel.prayer : NotificationChannel.prayerSilent,
            route: '/prayer',
          ));
        }
      }
    }
    out.sort((a, b) => a.when.compareTo(b.when));
    return out.take(maxPending).toList();
  }

  static tz.TZDateTime _nextAt(tz.TZDateTime now, int hour, int minute) {
    var t = tz.TZDateTime(now.location, now.year, now.month, now.day, hour, minute);
    if (!t.isAfter(now)) t = t.add(const Duration(days: 1));
    return t;
  }

  static PlannedNotification _reminder(Reminder r, int weekday, tz.TZDateTime when, NotificationRepeat repeat) =>
      PlannedNotification(
        id: reminderIdBase + r.id * 10 + weekday,
        title: r.title,
        body: r.body ?? '',
        when: when,
        channel: NotificationChannel.reminder,
        repeat: repeat,
        route: r.route,
      );
}
