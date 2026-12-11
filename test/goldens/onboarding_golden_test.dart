// Visual regression for Arabic / Tamil typography and the introduction.
// Renders with the real bundled fonts (not the test "Ahem" font).
//
// Update after an intentional design change:
//   flutter test --update-goldens test/goldens
@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/fonts.dart';
import '../helpers/test_app.dart';

void main() {
  setUpAll(loadAppFonts);

  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  Future<void> precacheSvgs(WidgetTester tester) => tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });

  for (final mode in ['light', 'dark']) {
    testWidgets('introduction ($mode)', (tester) async {
      final (app, _, _) = await buildTestApp(prefs: {'appearance.mode': mode});
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await precacheSvgs(tester);
      await tester.pumpAndSettle();
      // Highlight verse 1 as during recitation.
      await tester.tap(find.byIcon(Icons.play_circle_outline_rounded).first);
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/al_alaq_$mode.png'));

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dua_$mode.png'));
    });
  }

  testWidgets('home in Tamil (sepia)', (tester) async {
    final (app, _, _) = await buildTestApp(prefs: {
      'onboarding.completed.v1': true,
      'appearance.mode': 'sepia',
      'locale.code': 'ta',
    });
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await precacheSvgs(tester);
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/home_ta_sepia.png'));
  });

  Future<void> open(WidgetTester tester, String location, {Map<String, Object> prefs = const {}}) async {
    final (app, _, _) = await buildTestApp(prefs: {'onboarding.completed.v1': true, ...prefs});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await precacheSvgs(tester);
    final context = tester.element(find.byType(Scaffold).first);
    GoRouter.of(context).push(location);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3)); // let highlight fade / position save
    await tester.pumpAndSettle();
  }

  testWidgets('reader – Ayat al-Kursi (light)', (tester) async {
    await open(tester, '/quran/2?ayah=255');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reader_2_255_light.png'));
  });

  testWidgets('reader – Al-Fatiha, Scheherazade, dark', (tester) async {
    await open(tester, '/quran/1', prefs: {
      'appearance.mode': 'dark',
      'reading.preferences.v1': '{"arabicStyle":"uthmaniScheherazade","translationMode":"english"}',
    });
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reader_1_dark.png'));
  });

  testWidgets('reader – Al-Ikhlas, Naskh, Tamil, sepia', (tester) async {
    await open(tester, '/quran/112', prefs: {
      'appearance.mode': 'sepia',
      'reading.preferences.v1': '{"arabicStyle":"naskh","translationMode":"tamil"}',
    });
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reader_112_sepia.png'));
  });

  testWidgets('quran index', (tester) async {
    await open(tester, '/quran');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/quran_index.png'));
  });

  testWidgets('search results', (tester) async {
    await open(tester, '/search?q=mercy');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/search_mercy.png'));
  });

  testWidgets('reader – tajweed colours (light)', (tester) async {
    await open(tester, '/quran/2?ayah=255', prefs: {
      'reading.preferences.v1': '{"tajweed":true,"translationMode":"arabicOnly"}',
    });
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reader_tajweed_light.png'));
  });

  testWidgets('reader – mushaf layout with tajweed (dark)', (tester) async {
    await open(tester, '/quran/67', prefs: {
      'appearance.mode': 'dark',
      'reading.preferences.v1': '{"layout":"mushaf","tajweed":true,"arabicFontSize":26}',
    });
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reader_mushaf_dark.png'));
  });

  testWidgets('reader – mushaf layout (sepia)', (tester) async {
    await open(tester, '/quran/1', prefs: {
      'appearance.mode': 'sepia',
      'reading.preferences.v1': '{"layout":"mushaf","arabicFontSize":28}',
    });
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reader_mushaf_sepia.png'));
  });

  testWidgets('reader – minimal layout', (tester) async {
    await open(tester, '/quran/103', prefs: {
      'reading.preferences.v1': '{"layout":"minimal","translationMode":"english"}',
    });
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/reader_minimal.png'));
  });

  testWidgets('finger reading – verse and word highlighted', (tester) async {
    await open(tester, '/quran/1', prefs: {'finger.preferences.v1': '{"colorIndex":1}'});
    await tester.tap(find.byTooltip('Finger Reading Mode'));
    await tester.pumpAndSettle();
    final arabic = find.descendant(
      of: find.byWidgetPredicate((w) => w.runtimeType.toString() == 'VerseView' && (w as dynamic).verse.ayah == 2),
      matching: find.byType(RichText),
    ).last;
    final rect = tester.getRect(arabic);
    final g = await tester.startGesture(Offset(rect.left + rect.width * 0.3, rect.center.dy));
    await tester.pump();
    await g.up();
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/finger_reading.png'));
  });
}
