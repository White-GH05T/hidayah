// Visual regression for Phase 4 screens with real fonts.
//   flutter test --update-goldens test/goldens
@Tags(['golden'])
library;

import 'dart:convert';

import 'package:hidayah/core/services/database_providers.dart';
import 'package:hidayah/features/dua_diary/data/dua_repository.dart';
import 'package:hidayah/features/dua_diary/domain/dua.dart';
import 'package:hidayah/features/qibla/domain/compass_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/fonts.dart';
import '../helpers/test_app.dart';

const _chennai =
    '{"name":"Chennai","region":"Tamil Nadu","countryCode":"IN","countryName":"India","latitude":13.0878,'
    '"longitude":80.2785,"timezone":"Asia/Kolkata","source":"manual"}';
final _now = DateTime.utc(2026, 11, 10, 9, 0); // 14:30 in Chennai

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  Future<void> open(WidgetTester tester, String location, {Map<String, Object> prefs = const {}}) async {
    final (app, _, _) = await buildTestApp(
      now: _now,
      prefs: {
        'onboarding.completed.v1': true,
        'prayer.location.v1': _chennai,
        'prayer.settings.v1': jsonEncode({'method': 'karachi'}),
        'prayer.alerts.v1': jsonEncode({'enabled': ['fajr', 'maghrib']}),
        ...prefs,
      },
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    if (location != '/') {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(location);
    }
    await tester.pumpAndSettle();
  }

  testWidgets('prayer times', (tester) async {
    await open(tester, '/prayer');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/prayer_times.png'));
  });

  testWidgets('home with prayer card (Tamil)', (tester) async {
    await open(tester, '/', prefs: {'locale.code': 'ta'});
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home_prayer_ta.png'));
  });

  testWidgets('monthly timetable (dark)', (tester) async {
    await open(tester, '/prayer/month', prefs: {'appearance.mode': 'dark'});
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/prayer_month_dark.png'));
  });

  testWidgets('qibla compass (dark)', (tester) async {
    await open(tester, '/qibla', prefs: {'appearance.mode': 'dark'});
    testCompass.controller.add(const CompassReading(heading: 250, accuracy: 15));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/qibla_dark.png'));
  });

  testWidgets('dua diary', (tester) async {
    await open(tester, '/');
    final container = ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));
    final repo = DuaRepository(container.read(userDatabaseProvider));
    repo.save(Dua(id: 0, title: 'Shifa for my mother', body: 'O Allah, grant her complete healing.', category: DuaCategory.health, date: DateTime(2026, 10, 2), important: true));
    repo.save(Dua(id: 0, title: 'Success in exams', category: DuaCategory.knowledge, date: DateTime(2026, 6, 1), answered: true, answeredAt: DateTime(2026, 8, 20)));
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/duas');
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dua_diary.png'));
  });
}
