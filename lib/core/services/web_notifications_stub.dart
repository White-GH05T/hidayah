import 'notification_service.dart';

/// Not used outside the browser; see `web_notifications.dart`.
NotificationService createWebNotificationService() => throw UnsupportedError('Web notifications are browser-only');
