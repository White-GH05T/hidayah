import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../features/prayer_times/presentation/controllers/prayer_providers.dart';
import '../../features/prayer_times/presentation/widgets/prayer_labels.dart';
import '../../features/reminders/presentation/controllers/reminders_providers.dart';
import '../../features/settings/presentation/controllers/settings_controllers.dart';
import '../l10n/app_localizations.dart';
import 'notification_planner.dart';
import 'web_notifications_stub.dart' if (dart.library.js_interop) 'web_notifications.dart';

const _snoozeAction = 'snooze';
const _snoozeMinutes = 10;
const _androidIcon = 'ic_stat_hidayah';

/// Thin, mockable wrapper around the platform notification APIs.
abstract interface class NotificationService {
  Future<void> init({required String snoozeLabel});
  Future<bool> requestPermission({bool exactAlarms = false});
  Future<void> apply(List<PlannedNotification> plan);

  /// Routes opened by tapping a notification (also the launch notification).
  Stream<String> get taps;
  Future<String?> launchRoute();
}

class LocalNotificationService implements NotificationService {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<String>.broadcast();
  bool _ready = false;

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<void> init({required String snoozeLabel}) async {
    if (_ready) return;
    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings(_androidIcon),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
          notificationCategories: [
            for (final id in const ['prayer', 'reminder'])
              DarwinNotificationCategory(id, actions: [DarwinNotificationAction.plain(_snoozeAction, snoozeLabel)]),
          ],
        ),
      ),
      onDidReceiveNotificationResponse: _onResponse,
      onDidReceiveBackgroundNotificationResponse: notificationBackgroundHandler,
    );
    _snoozeLabel = snoozeLabel;
    _ready = true;
  }

  String _snoozeLabel = 'Snooze';

  void _onResponse(NotificationResponse r) {
    if (r.actionId == _snoozeAction) {
      unawaited(snoozeFromPayload(_plugin, r.payload));
      return;
    }
    final route = _decode(r.payload)?['route'] as String?;
    if (route != null && route.isNotEmpty) _taps.add(route);
  }

  @override
  Future<String?> launchRoute() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp != true) return null;
    final r = details!.notificationResponse;
    if (r == null || r.actionId == _snoozeAction) return null;
    return _decode(r.payload)?['route'] as String?;
  }

  @override
  Future<bool> requestPermission({bool exactAlarms = false}) async {
    if (Platform.isIOS) {
      return await _plugin
              .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
              ?.requestPermissions(alert: true, sound: true, badge: false) ??
          false;
    }
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ?? true;
    if (granted && exactAlarms && !(await android?.canScheduleExactNotifications() ?? true)) {
      // Opens the system "Alarms & reminders" screen; if declined, alerts are
      // still delivered, just possibly a few minutes late (inexact).
      await android?.requestExactAlarmsPermission();
    }
    return granted;
  }

  @override
  Future<void> apply(List<PlannedNotification> plan) async {
    if (!_ready) return;
    final pending = await _plugin.pendingNotificationRequests();
    for (final p in pending) {
      if (p.id < NotificationPlanner.snoozeIdBase) await _plugin.cancel(id: p.id);
    }
    final exact = Platform.isAndroid
        ? await _plugin
                .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
                ?.canScheduleExactNotifications() ??
            false
        : true;
    for (final n in plan) {
      await _plugin.zonedSchedule(
        id: n.id,
        scheduledDate: n.when,
        title: n.title,
        body: n.body,
        payload: jsonEncode({'route': n.route, 'title': n.title, 'body': n.body, 'channel': n.channel.name}),
        notificationDetails: notificationDetails(n.channel, _snoozeLabel),
        androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: switch (n.repeat) {
          NotificationRepeat.none => null,
          NotificationRepeat.daily => DateTimeComponents.time,
          NotificationRepeat.weekly => DateTimeComponents.dayOfWeekAndTime,
        },
      );
    }
  }
}

Map<String, dynamic>? _decode(String? payload) {
  if (payload == null || payload.isEmpty) return null;
  try {
    return jsonDecode(payload) as Map<String, dynamic>;
  } on FormatException {
    return null;
  }
}

NotificationDetails notificationDetails(NotificationChannel channel, String snoozeLabel) {
  final (id, name, sound) = switch (channel) {
    NotificationChannel.prayer => ('prayer_times', 'Prayer times', true),
    NotificationChannel.prayerSilent => ('prayer_times_silent', 'Prayer times (silent)', false),
    NotificationChannel.reminder => ('reminders', 'Reminders', true),
  };
  return NotificationDetails(
    android: AndroidNotificationDetails(
      id,
      name,
      importance: channel == NotificationChannel.reminder ? Importance.defaultImportance : Importance.high,
      priority: Priority.high,
      playSound: sound,
      category: channel == NotificationChannel.reminder ? AndroidNotificationCategory.reminder : AndroidNotificationCategory.alarm,
      actions: [AndroidNotificationAction(_snoozeAction, snoozeLabel)],
    ),
    iOS: DarwinNotificationDetails(
      presentSound: sound,
      categoryIdentifier: channel == NotificationChannel.reminder ? 'reminder' : 'prayer',
    ),
  );
}

/// Re-schedules a notification [_snoozeMinutes] later. Runs in the main
/// isolate or in a background isolate (snooze tapped while the app is closed).
Future<void> snoozeFromPayload(FlutterLocalNotificationsPlugin plugin, String? payload) async {
  final data = _decode(payload);
  if (data == null) return;
  tzdata.initializeTimeZones();
  final channel = NotificationChannel.values.firstWhere((c) => c.name == data['channel'], orElse: () => NotificationChannel.reminder);
  final id = NotificationPlanner.snoozeIdBase + DateTime.now().millisecondsSinceEpoch % 90000;
  await plugin.zonedSchedule(
    id: id,
    scheduledDate: tz.TZDateTime.now(tz.UTC).add(const Duration(minutes: _snoozeMinutes)),
    title: data['title'] as String?,
    body: data['body'] as String?,
    payload: payload,
    notificationDetails: notificationDetails(channel, 'Snooze'),
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
  );
}

@pragma('vm:entry-point')
void notificationBackgroundHandler(NotificationResponse response) {
  if (response.actionId != _snoozeAction) return;
  final plugin = FlutterLocalNotificationsPlugin();
  unawaited(() async {
    await plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_androidIcon),
        iOS: DarwinInitializationSettings(),
      ),
    );
    await snoozeFromPayload(plugin, response.payload);
  }());
}

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => kIsWeb ? createWebNotificationService() : LocalNotificationService(),
);

/// Gathers prayer settings and reminders and applies the plan.
class NotificationScheduler {
  NotificationScheduler(this._ref);

  final Ref _ref;

  AppLocalizations get _l10n {
    final chosen = _ref.read(localeProvider);
    final device = PlatformDispatcher.instance.locale;
    final code = chosen?.languageCode ?? device.languageCode;
    return lookupAppLocalizations(Locale(AppLocalizations.supportedLocales.any((l) => l.languageCode == code) ? code : 'en'));
  }

  Future<void> init() => _ref.read(notificationServiceProvider).init(snoozeLabel: _l10n.snoozeMinutes(_snoozeMinutes));

  List<PlannedNotification> currentPlan() {
    final l10n = _l10n;
    final alerts = _ref.read(prayerAlertsProvider);
    return const NotificationPlanner().plan(
      now: _ref.read(clockProvider)(),
      deviceZone: tz.local,
      texts: NotificationTexts(
        prayerName: (p) => prayerLabel(l10n, p),
        prayerTitle: l10n.notificationPrayerTitle,
        prayerBody: l10n.notificationPrayerBody,
        earlyBody: l10n.notificationPrayerSoon,
      ),
      location: _ref.read(savedLocationProvider),
      settings: _ref.read(prayerSettingsProvider),
      prayerAlerts: alerts.enabled,
      prayerSound: alerts.sound,
      minutesBefore: alerts.minutesBefore,
      reminders: _ref.read(remindersRepositoryProvider).all(),
    );
  }

  Future<void> reschedule() async {
    try {
      await _ref.read(notificationServiceProvider).apply(currentPlan());
    } catch (e, s) {
      // Scheduling must never break the screen that triggered it.
      debugPrint('Notification scheduling failed: $e\n$s');
    }
  }
}

final notificationSchedulerProvider = Provider<NotificationScheduler>(NotificationScheduler.new);
