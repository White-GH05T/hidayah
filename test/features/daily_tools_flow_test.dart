import 'dart:convert';

import 'package:hidayah/core/services/notification_planner.dart';
import 'package:hidayah/features/dua_diary/presentation/screens/dua_diary_screen.dart';
import 'package:hidayah/features/home/presentation/screens/home_screen.dart';
import 'package:hidayah/features/notes/presentation/screens/notes_screen.dart';
import 'package:hidayah/features/prayer_times/presentation/widgets/next_prayer_card.dart';
import 'package:hidayah/features/qibla/domain/compass_source.dart';
import 'package:hidayah/features/qibla/presentation/screens/qibla_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:timezone/timezone.dart' as tz;

import '../helpers/test_app.dart';

const _chennaiJson =
    '{"name":"Chennai","region":"Tamil Nadu","countryCode":"IN","countryName":"India","latitude":13.0878,'
    '"longitude":80.2785,"timezone":"Asia/Kolkata","source":"manual"}';

Map<String, Object> _configured([Map<String, Object> extra = const {}]) => {
      'onboarding.completed.v1': true,
      'prayer.location.v1': _chennaiJson,
      'prayer.settings.v1': jsonEncode({'method': 'karachi'}),
      ...extra,
    };

/// 10 Nov 2026, 10:00 in Chennai (UTC+5:30).
final _now = DateTime.utc(2026, 11, 10, 4, 30);

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  Future<void> open(WidgetTester tester, String location, Map<String, Object> prefs, {bool compass = true}) async {
    final (app, _, _) = await buildTestApp(prefs: prefs, now: _now, compassSensor: compass);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    if (location != '/') {
      GoRouter.of(tester.element(find.byType(HomeScreen))).push(location);
      await tester.pumpAndSettle();
    }
  }

  testWidgets('prayer times: nothing shown until a city is chosen; method suggested; alerts scheduled', (tester) async {
    await tester.runAsync(() async {
      // Warm the asset cache for the city list outside fake time.
      await rootBundle.load('assets/data/cities.tsv');
    });
    await open(tester, '/prayer', {'onboarding.completed.v1': true});
    expect(find.text('Set up prayer times'), findsOneWidget);
    expect(find.byType(NextPrayerCard), findsNothing);

    await tester.tap(find.text('Choose a city'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'chennai');
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 400)));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chennai').first);
    await tester.pumpAndSettle();

    expect(find.byType(NextPrayerCard), findsOneWidget);
    expect(find.textContaining('University of Islamic Sciences, Karachi'), findsOneWidget);
    expect(find.text('Dhuhr'), findsWidgets);

    await tester.tap(find.byTooltip('Asr notification off'));
    await tester.pumpAndSettle();
    final plan = testNotifications.lastPlan;
    expect(plan, isNotEmpty);
    expect(plan.first.title, 'Time for Asr');
    expect(plan.first.channel, NotificationChannel.prayer);
    expect(plan.every((n) => n.title == 'Time for Asr'), isTrue);
    final firstLocal = tz.TZDateTime.from(plan.first.when, tz.getLocation('Asia/Kolkata'));
    expect([firstLocal.day, firstLocal.hour], [10, 15], reason: 'today’s Asr, still ahead at 10:00');
  });

  testWidgets('monthly timetable lists every day of the month', (tester) async {
    await open(tester, '/prayer/month', _configured());
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.textContaining('10 Tue'), findsOneWidget);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
  });

  testWidgets('qibla: guidance follows the heading; aligned at the bearing', (tester) async {
    await open(tester, '/qibla', _configured());
    expect(find.textContaining('Qibla 287.9° from true north'), findsOneWidget);
    testCompass.controller.add(const CompassReading(heading: 0, accuracy: 15));
    await tester.pumpAndSettle();
    expect(find.textContaining('Turn left 72°'), findsOneWidget);

    for (var i = 0; i < 40; i++) {
      testCompass.controller.add(const CompassReading(heading: 287.9, accuracy: 15));
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pumpAndSettle();
    expect(find.text('You are facing the Qibla'), findsOneWidget);

    testCompass.controller.add(const CompassReading(heading: 287.9, accuracy: 45));
    await tester.pumpAndSettle();
    expect(find.text('Compass accuracy is low.'), findsOneWidget);
  });

  testWidgets('qibla without a compass sensor shows the bearing instead of fake readings', (tester) async {
    await open(tester, '/qibla', _configured(), compass: false);
    expect(find.textContaining('This device has no compass sensor'), findsOneWidget);
    expect(find.byType(QiblaScreen), findsOneWidget);
  });

  testWidgets('home shows the next prayer, today’s times and the Hijri date', (tester) async {
    await open(tester, '/', _configured());
    expect(find.byType(NextPrayerCard), findsOneWidget);
    expect(find.text('Maghrib'), findsOneWidget);
    expect(find.textContaining('AH'), findsOneWidget);
  });

  testWidgets('dua diary: write, answer, filter', (tester) async {
    await open(tester, '/duas', _configured());
    await tester.tap(find.text('New dua'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'For my parents');
    await tester.enterText(find.widgetWithText(TextField, 'Your dua'), 'Rabbi irhamhuma');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('For my parents'), findsOneWidget);

    await tester.tap(find.text('For my parents'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SwitchListTile, 'Answered'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Active'));
    await tester.pumpAndSettle();
    expect(find.text('For my parents'), findsNothing);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Answered'));
    await tester.pumpAndSettle();
    expect(find.text('For my parents'), findsOneWidget);
  });

  testWidgets('privacy lock hides the diary until the device authenticates', (tester) async {
    final (app, _, _) = await buildTestApp(prefs: _configured({'privacy.lock.v1': true}), now: _now);
    testAuthenticator.succeed = false;
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('/duas');
    await tester.pumpAndSettle();
    expect(find.text('Your Dua Diary and Notes are locked.'), findsOneWidget);
    expect(find.byType(DuaDiaryScreen), findsOneWidget);
    expect(find.text('New dua'), findsNothing);

    testAuthenticator.succeed = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();
    expect(find.text('New dua'), findsOneWidget);
  });

  testWidgets('questions & notes: record a question; disclaimer shown', (tester) async {
    await open(tester, '/notes', _configured());
    expect(find.textContaining('never generates religious answers'), findsOneWidget);
    await tester.tap(find.text('New'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Your question'), 'Qasr prayer distance?');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.byType(NotesScreen), findsOneWidget);
    expect(find.text('Qasr prayer distance?'), findsOneWidget);
    expect(find.textContaining('Daily learning · Unanswered'), findsOneWidget);
  });

  testWidgets('reminders: a daily reminder is scheduled; notification taps open their route', (tester) async {
    await open(tester, '/reminders', _configured());
    await tester.tap(find.text('New reminder'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Quran reading'), findsWidgets);
    final reminder = testNotifications.lastPlan.singleWhere((n) => n.channel == NotificationChannel.reminder);
    expect(reminder.repeat, NotificationRepeat.daily);
    expect(reminder.when.hour, 20);

    testNotifications.tap('/qibla');
    await tester.pumpAndSettle();
    expect(find.byType(QiblaScreen), findsOneWidget);
  });
}
