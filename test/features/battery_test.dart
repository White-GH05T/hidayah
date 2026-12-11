import 'dart:convert';

import 'package:hidayah/features/home/presentation/screens/home_screen.dart';
import 'package:hidayah/features/prayer_times/presentation/widgets/next_prayer_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('prayer countdown stops ticking when covered or in the background', (tester) async {
    final (app, _, _) = await buildTestApp(
      now: DateTime.utc(2026, 11, 10, 4, 30),
      prefs: {
        'onboarding.completed.v1': true,
        'prayer.location.v1':
            '{"name":"Chennai","region":"Tamil Nadu","countryCode":"IN","countryName":"India","latitude":13.0878,'
            '"longitude":80.2785,"timezone":"Asia/Kolkata","source":"manual"}',
        'prayer.settings.v1': jsonEncode({'method': 'karachi'}),
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    bool ticking() => (tester.state(find.byType(NextPrayerCard, skipOffstage: false)) as dynamic).isTicking as bool;
    expect(ticking(), isTrue);

    GoRouter.of(tester.element(find.byType(HomeScreen))).push('/quran');
    await tester.pumpAndSettle();
    expect(ticking(), isFalse, reason: 'dashboard is covered by the Quran index');

    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    expect(ticking(), isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(ticking(), isFalse, reason: 'app in background');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(ticking(), isTrue);
  });
}
