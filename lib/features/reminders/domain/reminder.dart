import 'package:meta/meta.dart';

enum ReminderKind { quranReading, dua, memorization, verse, custom }

/// A user reminder. [weekdays] uses DateTime.weekday numbering (1 = Monday);
/// empty means every day. A non-null [date] makes it a one-time reminder.
@immutable
class Reminder {
  const Reminder({
    required this.id,
    required this.kind,
    required this.title,
    required this.hour,
    required this.minute,
    this.body,
    this.weekdays = const {},
    this.date,
    this.enabled = true,
    this.route,
  });

  final int id;
  final ReminderKind kind;
  final String title;
  final String? body;
  final int hour;
  final int minute;
  final Set<int> weekdays;
  final DateTime? date;
  final bool enabled;

  /// In-app location opened from the notification (e.g. a verse).
  final String? route;

  bool get isOnce => date != null;
  bool get isDaily => date == null && (weekdays.isEmpty || weekdays.length == 7);

  Reminder copyWith({
    ReminderKind? kind,
    String? title,
    String? body,
    int? hour,
    int? minute,
    Set<int>? weekdays,
    DateTime? date,
    bool clearDate = false,
    bool? enabled,
    String? route,
  }) =>
      Reminder(
        id: id,
        kind: kind ?? this.kind,
        title: title ?? this.title,
        body: body ?? this.body,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        weekdays: weekdays ?? this.weekdays,
        date: clearDate ? null : date ?? this.date,
        enabled: enabled ?? this.enabled,
        route: route ?? this.route,
      );
}
