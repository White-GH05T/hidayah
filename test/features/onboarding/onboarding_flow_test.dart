import 'package:hidayah/features/home/presentation/screens/home_screen.dart';
import 'package:hidayah/features/onboarding/domain/entities/intro_content.dart';
import 'package:hidayah/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:hidayah/features/onboarding/presentation/widgets/verse_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  testWidgets('first launch: Al-Alaq with recitation → dua → home', (tester) async {
    final (app, prefs, players) = await buildTestApp();
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    // The introduction opens directly on Al-Alaq 1–5, not the dashboard.
    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
    expect(find.text('Assalamu Alaikum'), findsNothing);
    expect(find.text('Al-ʿAlaq · The Clinging Substance'), findsOneWidget);
    expect(find.byType(VerseCard), findsWidgets);

    // Tapping verse 2 recites from verse 2 and highlights it.
    final verse2 = find.byWidgetPredicate((w) => w is VerseCard && w.verse.ayah == 2);
    await tester.scrollUntilVisible(
      verse2,
      300,
      scrollable: find.descendant(of: find.byType(ListView), matching: find.byType(Scrollable)).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: verse2, matching: find.byType(InkWell)));
    await tester.pumpAndSettle();
    expect(players, hasLength(1));
    expect(players.single.loaded, hasLength(6));
    expect(players.single.calls, contains('playFrom:2'));
    expect(tester.widget<VerseCard>(verse2).isActive, isTrue);

    // Play / pause from the recitation bar.
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(players.single.calls.last, 'pause');

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(players.single.calls, contains('stop'), reason: 'audio stops when leaving the page');

    // Dua page.
    expect(find.text(IntroDua.arabic), findsOneWidget);
    expect(find.text(IntroDua.transliteration), findsOneWidget);
    expect(find.text(IntroDua.tamil), findsOneWidget);
    await tester.ensureVisible(find.text('Show the full verse'));
    await tester.tap(find.text('Show the full verse'));
    await tester.pumpAndSettle();
    expect(find.text('20:114'), findsOneWidget);

    await tester.tap(find.text('Begin Your Quran Journey'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(prefs.getBool('onboarding.completed.v1'), isTrue);
  });

  testWidgets('later launches open the dashboard directly', (tester) async {
    final (app, _, _) = await buildTestApp(prefs: {'onboarding.completed.v1': true});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(OnboardingScreen), findsNothing);
  });

  testWidgets('introduction can be revisited from Settings and closed', (tester) async {
    final (app, prefs, _) = await buildTestApp(prefs: {'onboarding.completed.v1': true});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('The first revelation'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('The first revelation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('The first revelation'));
    await tester.pumpAndSettle();
    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(prefs.getBool('onboarding.completed.v1'), isTrue);
  });

  testWidgets('appearance and language settings persist', (tester) async {
    final (app, prefs, _) = await buildTestApp(prefs: {'onboarding.completed.v1': true});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sepia'));
    await tester.pumpAndSettle();
    expect(prefs.getString('appearance.mode'), 'sepia');

    await tester.scrollUntilVisible(find.text('தமிழ்'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('தமிழ்').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('தமிழ்'));
    await tester.pumpAndSettle();
    expect(prefs.getString('locale.code'), 'ta');
    expect(find.text('அமைப்புகள்'), findsOneWidget);
  });
}
