// Visual regression for Phase 5 screens with real fonts.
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

  Future<void> open(WidgetTester tester, String location, {Map<String, Object> prefs = const {}}) async {
    final (app, _, _) = await buildTestApp(
      now: DateTime(2026, 11, 10, 9),
      prefs: {'onboarding.completed.v1': true, ...prefs},
    );
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push(location);
    await tester.pumpAndSettle();
  }

  Future<void> shot(WidgetTester tester, String name) =>
      expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));

  testWidgets('hadith home', (tester) async {
    await open(tester, '/hadith');
    await shot(tester, 'hadith_home');
  });

  testWidgets('hadith book (Tamil)', (tester) async {
    await open(tester, '/hadith/c/bukhari/1', prefs: {'locale.code': 'ta'});
    await shot(tester, 'hadith_book_ta');
  });

  testWidgets('tajweed lesson – noon sakinah', (tester) async {
    await open(tester, '/tajweed/lesson/noon_sakinah');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await tester.pumpAndSettle();
    await shot(tester, 'tajweed_lesson');
  });

  testWidgets('tajweed home (Tamil, dark)', (tester) async {
    await open(tester, '/tajweed', prefs: {'locale.code': 'ta', 'appearance.mode': 'dark'});
    await shot(tester, 'tajweed_home_ta_dark');
  });

  testWidgets('arabic coach alphabet', (tester) async {
    await open(tester, '/coach/alphabet');
    await shot(tester, 'coach_alphabet');
  });

  testWidgets('arabic coach letter sheet', (tester) async {
    await open(tester, '/coach/alphabet');
    await tester.tap(find.text('Jīm'));
    await tester.pumpAndSettle();
    await shot(tester, 'coach_letter');
  });

  testWidgets('arabic coach vocabulary (Tamil)', (tester) async {
    await open(tester, '/coach/vocabulary/beginner', prefs: {'locale.code': 'ta'});
    await shot(tester, 'coach_vocab_ta');
  });

  testWidgets('bayan home', (tester) async {
    await open(tester, '/bayan');
    await shot(tester, 'bayan_home');
  });
}
