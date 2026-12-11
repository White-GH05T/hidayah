import 'package:hidayah/features/finger_reading/presentation/widgets/highlightable_arabic_text.dart';
import 'package:hidayah/features/home/presentation/screens/home_screen.dart';
import 'package:hidayah/features/quran/presentation/widgets/verse_view.dart';
import 'package:hidayah/features/recitation/presentation/widgets/recitation_player_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/test_app.dart';

const _done = {'onboarding.completed.v1': true};

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first
      // Tall enough that the verses used below sit above the bottom controls.
      ..physicalSize = const Size(1170, 5400)
      ..devicePixelRatio = 3;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  Finder verse(int ayah) => find.byWidgetPredicate((w) => w is VerseView && w.verse.ayah == ayah);
  VerseView view(WidgetTester t, int ayah) => t.widget<VerseView>(verse(ayah));
  Finder arabicOf(int ayah) => find.descendant(
        of: find.descendant(of: verse(ayah), matching: find.byType(HighlightableArabicText)),
        matching: find.byType(RichText),
      );

  Future<void> openReader(WidgetTester tester, String location, Map<String, Object> prefs) async {
    final (app, _, players) = await buildTestApp(prefs: {..._done, ...prefs});
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push(location);
    await tester.pumpAndSettle();
    _players = players;
  }

  testWidgets('finger highlights the verse and word under it and recites on touch', (tester) async {
    await openReader(tester, '/quran/1', {'finger.preferences.v1': '{"action":"highlightAndRecite"}'});
    await tester.tap(find.byTooltip('Finger Reading Mode'));
    await tester.pumpAndSettle();
    expect(find.text('ENGLISH'), findsNothing, reason: 'finger mode shows the Arabic surface');

    final gesture = await tester.startGesture(tester.getCenter(arabicOf(3)));
    await tester.pump();
    expect(view(tester, 3).highlightColor, isNotNull);
    expect(view(tester, 3).wordHighlight, isNotNull);
    expect(view(tester, 2).highlightColor, isNull);
    expect(_players.single.loaded, ['https://everyayah.com/data/Alafasy_128kbps/001003.mp3']);

    // Sliding onto the next verse moves the highlight and recites it.
    await gesture.moveTo(tester.getCenter(arabicOf(4)));
    await tester.pump();
    expect(view(tester, 3).highlightColor, isNull);
    expect(view(tester, 4).highlightColor, isNotNull);
    expect(_players.single.loaded.single, endsWith('001004.mp3'));
    await gesture.up();
    await tester.pump();
    expect(view(tester, 4).highlightColor, isNotNull, reason: 'the highlight stays after lifting');

    // Large buttons move forward/backward too.
    await tester.tap(find.byTooltip('Next verse'));
    await tester.pumpAndSettle();
    expect(view(tester, 5).highlightColor, isNotNull);

    await tester.tap(find.byTooltip('Exit Finger Reading'));
    await tester.pumpAndSettle();
    expect(find.byWidgetPredicate((w) => w is VerseView && w.highlightColor != null), findsNothing);
    expect(find.text('ENGLISH'), findsWidgets);
  });

  testWidgets('one finger does not scroll; two fingers do', (tester) async {
    await openReader(tester, '/quran/2', const {});
    await tester.tap(find.byTooltip('Finger Reading Mode'));
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;

    final start = tester.getCenter(arabicOf(1));
    final one = await tester.startGesture(start);
    await one.moveBy(const Offset(-120, 0));
    await tester.pump();
    await one.up();
    expect(position.pixels, 0);

    final a = await tester.startGesture(start, pointer: 7);
    final b = await tester.startGesture(start + const Offset(60, 0), pointer: 8);
    for (var i = 0; i < 5; i++) {
      await a.moveBy(const Offset(0, -40));
      await b.moveBy(const Offset(0, -40));
      await tester.pump();
    }
    await a.up();
    await b.up();
    expect(position.pixels, greaterThan(100));
  });

  testWidgets('recite onward: highlight follows the recitation', (tester) async {
    await openReader(tester, '/quran/112', {'finger.preferences.v1': '{"action":"reciteAndAdvance"}'});
    await tester.tap(find.byTooltip('Finger Reading Mode'));
    await tester.pumpAndSettle();
    final g = await tester.startGesture(tester.getCenter(arabicOf(1)));
    await tester.pump();
    await g.up();
    await tester.pump();
    final player = _players.single;
    expect(player.loaded, hasLength(4), reason: 'continuous session over the surah');

    player.advanceTo(2); // verse 3
    await tester.pumpAndSettle();
    expect(view(tester, 3).highlightColor, isNotNull);
    expect(view(tester, 1).highlightColor, isNull);
  });

  testWidgets('reader recitation: player bar, verse highlight, stop on leave', (tester) async {
    await openReader(tester, '/quran/112', const {});
    await tester.tap(find.byTooltip('Listen to the recitation'));
    await tester.pumpAndSettle();
    expect(find.byType(RecitationPlayerBar), findsOneWidget);
    final player = _players.single;
    expect(player.loaded.first, endsWith('112001.mp3'));
    expect(view(tester, 1).highlightColor, isNotNull);

    player.advanceTo(1);
    await tester.pumpAndSettle();
    expect(view(tester, 2).highlightColor, isNotNull);
    expect(view(tester, 1).highlightColor, isNull);

    await tester.tap(find.byTooltip('Repeat off'));
    await tester.pump();
    expect(player.calls, contains('loop:verse'));

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(player.calls, contains('stop'));
  });
}

late List<FakeRecitationPlayer> _players;
