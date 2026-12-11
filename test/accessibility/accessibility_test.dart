// Accessibility checks on every main screen: tap-target size (Android 48dp,
// iOS 44pt), labels on tappable controls, text contrast, and layout at 2×
// text size.
@Tags(['accessibility'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/fonts.dart';
import '../helpers/test_app.dart';

const _screens = [
  '/',
  '/quran',
  '/quran/1',
  '/search?q=mercy',
  '/bookmarks',
  '/prayer',
  '/qibla',
  '/reminders',
  '/duas',
  '/notes',
  '/settings',
  '/settings/about',
  '/hadith',
  '/hadith/c/bukhari',
  '/hadith/c/bukhari/1',
  '/tajweed',
  '/tajweed/lesson/qalqalah',
  '/coach',
  '/coach/alphabet',
  '/coach/vocabulary/beginner',
  '/bayan',
  '/bayan/topic/sabr',
];

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
  });
  tearDown(() {
    final view = TestWidgetsFlutterBinding.instance.platformDispatcher;
    view.views.first.reset();
    view.clearTextScaleFactorTestValue();
  });

  Future<void> open(WidgetTester tester, String location, {String? locale, String? appearance}) async {
    final (app, _, _) = await buildTestApp(
      now: DateTime(2026, 11, 10, 9),
      prefs: {'onboarding.completed.v1': true, 'locale.code': ?locale, 'appearance.mode': ?appearance},
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    if (location != '/') {
      GoRouter.of(tester.element(find.byType(Scaffold).first)).push(location);
      await tester.pumpAndSettle();
    }
  }

  for (final location in _screens) {
    testWidgets('guidelines: $location', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester, location);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }

  for (final appearance in ['dark', 'sepia']) {
    for (final location in ['/', '/quran/1', '/hadith/c/bukhari/1', '/tajweed/lesson/qalqalah', '/coach', '/prayer']) {
      testWidgets('contrast ($appearance): $location', (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, location, appearance: appearance);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }
  }

  for (final locale in ['en', 'ta']) {
    for (final location in _screens) {
      testWidgets('2× text ($locale): $location', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        await open(tester, location, locale: locale);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
