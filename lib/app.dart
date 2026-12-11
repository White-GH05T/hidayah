import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_constants.dart';
import 'core/l10n/app_localizations.dart';
import 'core/routing/app_router.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'features/settings/presentation/controllers/settings_controllers.dart';

class HidayahApp extends ConsumerStatefulWidget {
  const HidayahApp({super.key});

  @override
  ConsumerState<HidayahApp> createState() => _HidayahAppState();
}

class _HidayahAppState extends ConsumerState<HidayahApp> with WidgetsBindingObserver {
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startNotifications());
  }

  Future<void> _startNotifications() async {
    final scheduler = ref.read(notificationSchedulerProvider);
    final service = ref.read(notificationServiceProvider);
    try {
      await scheduler.init();
      _taps = service.taps.listen(_open);
      final launch = await service.launchRoute();
      if (launch != null) _open(launch);
      // Rolls the prayer-alert window forward (iOS keeps at most 64 pending).
      await scheduler.reschedule();
    } catch (e) {
      debugPrint('Notifications unavailable: $e');
    }
  }

  void _open(String route) {
    if (route.startsWith('/')) ref.read(appRouterProvider).push(route);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) ref.read(notificationSchedulerProvider).reschedule();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _taps?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final appearance = ref.watch(appearanceProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: AppInfo.fullName,
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: appearance == AppAppearance.sepia ? AppTheme.sepia : AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (appearance) {
        AppAppearance.system => ThemeMode.system,
        AppAppearance.dark => ThemeMode.dark,
        AppAppearance.light || AppAppearance.sepia => ThemeMode.light,
      },
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => ReadableWidth(child: child ?? const SizedBox.shrink()),
    );
  }
}

/// On tablets and wide windows the app is laid out in a centred column, so
/// lines of Arabic and translation stay at a comfortable reading length and
/// lists don't stretch edge to edge. Phones are unaffected.
class ReadableWidth extends StatelessWidget {
  const ReadableWidth({super.key, required this.child});

  static const maxWidth = 900.0;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width <= maxWidth) return child;
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: ClipRect(
          child: SizedBox(
            width: maxWidth,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(size: Size(maxWidth, size.height)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
