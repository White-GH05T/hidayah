import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'notification_planner.dart';
import 'notification_service.dart';

NotificationService createWebNotificationService() => WebNotificationService();

/// Browser notifications for prayer times and reminders.
///
/// Browsers cannot schedule notifications for later, so the plan is held in
/// timers while Hidayah is open (a tab or the installed app). The notification
/// is shown through the app's service worker (`web/sw.js`), which also routes
/// a tap back to the right screen.
class WebNotificationService implements NotificationService {
  final _taps = StreamController<String>.broadcast();
  final _timers = <Timer>[];
  bool _ready = false;

  static const _launchParam = 'notification_route';

  static bool get _supported =>
      web.window.has('Notification') && web.window.navigator.has('serviceWorker');

  static bool get _granted => _supported && web.Notification.permission == 'granted';

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<void> init({required String snoozeLabel}) async {
    if (_ready || !_supported) return;
    web.window.navigator.serviceWorker.addEventListener(
      'message',
      ((web.MessageEvent event) {
        final data = event.data.dartify();
        if (data is Map && data['type'] == 'hidayah-notification') {
          final route = data['route'];
          if (route is String && route.isNotEmpty) _taps.add(route);
        }
      }).toJS,
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission({bool exactAlarms = false}) async {
    if (!_supported) return false;
    if (web.Notification.permission == 'granted') return true;
    if (web.Notification.permission == 'denied') return false;
    final result = await web.Notification.requestPermission().toDart;
    return result.toDart == 'granted';
  }

  @override
  Future<String?> launchRoute() async {
    final route = Uri.base.queryParameters[_launchParam];
    if (route == null) return null;
    // Drop the parameter so a reload does not open the screen again.
    final clean = Uri.base.replace(queryParameters: {...Uri.base.queryParameters}..remove(_launchParam));
    web.window.history.replaceState(null, '', clean.toString().replaceFirst(RegExp(r'\?$'), ''));
    return route;
  }

  @override
  Future<void> apply(List<PlannedNotification> plan) async {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    if (!_ready || !_granted) return;
    for (final n in plan) {
      _schedule(n, n.when.toUtc());
    }
  }

  void _schedule(PlannedNotification n, DateTime at) {
    final step = switch (n.repeat) {
      NotificationRepeat.none => null,
      NotificationRepeat.daily => const Duration(days: 1),
      NotificationRepeat.weekly => const Duration(days: 7),
    };
    final now = DateTime.now().toUtc();
    var next = at;
    if (step != null) {
      while (next.isBefore(now)) {
        next = next.add(step);
      }
    } else if (next.isBefore(now)) {
      return;
    }
    // setTimeout overflows after ~24.8 days; the plan is rebuilt long before.
    if (next.difference(now) > const Duration(days: 20)) return;
    _timers.add(Timer(next.difference(now), () {
      unawaited(_show(n));
      if (step != null) _schedule(n, next.add(step));
    }));
  }

  Future<void> _show(PlannedNotification n) async {
    if (!_granted) return;
    try {
      final registration = await web.window.navigator.serviceWorker.ready.toDart;
      await registration
          .showNotification(
            n.title,
            web.NotificationOptions(
              body: n.body,
              tag: 'hidayah-${n.id}',
              icon: '/icons/Icon-192.png',
              badge: '/icons/Icon-192.png',
              data: {'route': n.route ?? ''}.jsify(),
            ),
          )
          .toDart;
    } catch (e) {
      debugPrint('Web notification failed: $e');
    }
  }
}
