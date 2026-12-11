import 'package:hidayah/features/hadith/presentation/widgets/hadith_card.dart';
import 'package:hidayah/features/home/presentation/screens/home_screen.dart';
import 'package:hidayah/features/learning/presentation/verse_example_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../helpers/test_app.dart';

const _done = {'onboarding.completed.v1': true};

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  Future<List<FakeRecitationPlayer>> open(WidgetTester tester, [String? location]) async {
    final (app, _, players) = await buildTestApp(prefs: _done, now: DateTime(2026, 11, 10, 9));
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    if (location != null) {
      GoRouter.of(tester.element(find.byType(HomeScreen))).push(location);
      await tester.pumpAndSettle();
    }
    return players;
  }

  Future<void> toTop(WidgetTester tester) async {
    await tester.fling(find.byType(Scrollable).first, const Offset(0, 3000), 4000);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).first;
    if (find.text(text).evaluate().isEmpty) {
      await toTop(tester);
    }
    if (find.text(text).evaluate().isEmpty) {
      await tester.scrollUntilVisible(find.text(text), 200, scrollable: find.byType(Scrollable).first);
    }
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  testWidgets('home: daily hadith and module tiles open Phase 5 modules', (tester) async {
    await open(tester);
    expect(find.text('DAILY INSPIRATION'), findsOneWidget);
    // Verse tab first: a real verse with its reference.
    expect(find.textContaining(RegExp(r'^[A-Z][\w\-’ʿ]+ \d+:\d+$')), findsWidgets);
    await tester.tap(find.text('Hadith').first);
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^Sahih (al-Bukhari|Muslim) ')), findsOneWidget);
    final tile = find.descendant(of: find.byType(SliverGrid), matching: find.text('Hadith'));
    await tester.scrollUntilVisible(tile, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(tile);
    await tester.pumpAndSettle();
    expect(find.text('Sahih al-Bukhari'), findsOneWidget);
    expect(find.text('Sahih Muslim'), findsOneWidget);
  });

  testWidgets('hadith: browse a book, bookmark, note, share with attribution, reference info', (tester) async {
    await open(tester, '/hadith');
    await tapText(tester, 'Sahih al-Bukhari');
    await tapText(tester, 'Revelation');
    expect(find.text('Sahih al-Bukhari 1'), findsOneWidget);
    expect(find.text('Book 1, Hadith 1'), findsOneWidget);
    expect(find.textContaining('ENGLISH TRANSLATION · MUHAMMAD MUHSIN KHAN'), findsWidgets);

    await tester.tap(find.byTooltip('Add bookmark').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remove bookmark'), findsOneWidget);

    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    final shared = testShare.shared.single;
    expect(shared, contains('intentions'));
    expect(shared, contains('— Sahih al-Bukhari 1 · Book 1, Hadith 1'));
    expect(shared, contains('Muhammad Muhsin Khan'));
    expect(shared, contains('fawazahmed0/hadith-api'));

    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Renew the intention');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Renew the intention'), findsOneWidget);

    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reference information'));
    await tester.pumpAndSettle();
    expect(find.textContaining('translator not named in the source'), findsWidgets);
    Navigator.of(tester.element(find.text('Reference information').last)).pop();
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(HadithCard).first)).push('/hadith/saved');
    await tester.pumpAndSettle();
    expect(find.text('Sahih al-Bukhari 1'), findsOneWidget);
    expect(find.text('Renew the intention'), findsOneWidget);
  });

  testWidgets('hadith: search by reference opens the hadith in its book', (tester) async {
    await open(tester, '/hadith/search?q=muslim%208a');
    expect(find.text('Sahih Muslim 8a'), findsOneWidget);
    await tester.tap(find.text('Sahih Muslim 8a'));
    await tester.pumpAndSettle();
    expect(find.text('The Book of Faith'), findsOneWidget);
    final card = tester.widget<HadithCard>(find.byType(HadithCard).first);
    expect(card.hadith.number, '8a');
    expect(card.highlighted, isTrue, reason: 'the hadith opened from search is marked');
  });

  testWidgets('tajweed: lesson with real examples, recitation, studied progress, practice', (tester) async {
    final players = await open(tester, '/tajweed');
    expect(find.textContaining('awaiting review by a qualified teacher'), findsOneWidget);
    expect(find.text('0 of 12 lessons studied'), findsOneWidget);
    await tapText(tester, 'Iqlab (changing into meem)');
    expect(find.byType(VerseExampleCard), findsWidgets);

    final play = find.byTooltip('Listen to the recitation').first;
    await tester.ensureVisible(play);
    await tester.pumpAndSettle();
    await tester.tap(play);
    await tester.pumpAndSettle();
    expect(players.single.loaded.single, contains('everyayah.com'));

    await tapText(tester, 'Mark as studied');
    expect(find.text('Studied'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(players.single.calls.last, 'stop', reason: 'leaving a lesson stops its recitation');
    await toTop(tester);
    expect(find.text('1 of 12 lessons studied'), findsOneWidget);

    await tapText(tester, 'Practise all rules');
    expect(find.text('Which rule applies to the highlighted letters?'), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      // The verse card (with its pronunciation guide) can push the answers
      // below the screen.
      for (var k = 0; k < 10 && find.byType(OutlinedButton).evaluate().isEmpty; k++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      final option = find.byType(OutlinedButton).first;
      await tester.ensureVisible(option);
      await tester.pumpAndSettle();
      await tester.tap(option);
      await tester.pumpAndSettle();
      expect(find.textContaining(RegExp(r'^(Correct\.|Not quite)')), findsOneWidget);
      await tapText(tester, i == 9 ? 'See score' : 'Next');
    }
    expect(find.textContaining('/ 10 correct'), findsOneWidget);
  });

  testWidgets('arabic coach: learn a letter, vocabulary from the Quran, quiz', (tester) async {
    await open(tester, '/coach');
    expect(find.text('0 of 28'), findsOneWidget);
    await tapText(tester, 'Arabic alphabet');
    await tester.tap(find.text('Bāʾ'));
    await tester.pumpAndSettle();
    expect(find.text('Sound: b'), findsOneWidget);
    expect(find.text('ba'), findsOneWidget);
    await tapText(tester, 'Mark as learned');
    expect(find.text('Learned'), findsOneWidget);
    Navigator.of(tester.element(find.text('Learned'))).pop();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1 of 28'), findsOneWidget);
    await toTop(tester);
    expect(find.text('1 item today'), findsOneWidget);

    await tapText(tester, 'Quranic vocabulary');
    expect(find.text('Lord'), findsOneWidget);
    expect(find.textContaining(RegExp(r'\d+ times in the Quran as a separate word')), findsWidgets);
    await tester.tap(find.text('Lord'));
    await tester.pumpAndSettle();
    expect(find.byType(VerseExampleCard), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapText(tester, 'Letter quiz');
    expect(find.text('Which letter is this?'), findsOneWidget);
    for (var i = 0; i < 10; i++) {
      await tester.tap(find.byType(OutlinedButton).first);
      await tester.pumpAndSettle();
      await tapText(tester, i == 9 ? 'See score' : 'Next');
    }
    expect(find.textContaining('/ 10 correct'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^Best \d+%$')), findsOneWidget);
  });

  testWidgets('arabic coach: hear letters, vowels, words and verses word by word', (tester) async {
    final players = await open(tester, '/coach');
    testFetchedWords.clear();
    await tapText(tester, 'Arabic alphabet');
    await tester.tap(find.text('Bāʾ'));
    await tester.pumpAndSettle();
    expect(find.text('HEAR IT IN A QURAN WORD'), findsOneWidget);
    // The letter's own name, spoken by the device voice.
    await tester.tap(find.byTooltip('Say "Bāʾ"'));
    await tester.pumpAndSettle();
    expect(testLetterVoice.spoken, ['باء']);
    // Pronunciation guide (English UI default: Tanglish).
    expect(find.text("Baa'"), findsOneWidget);
    expect(find.text('ba'), findsWidgets);
    final hear = find.byTooltip(RegExp('^Hear ')).first;
    await tester.ensureVisible(hear);
    await tester.pumpAndSettle();
    await tester.tap(hear);
    await tester.pumpAndSettle();
    expect(testFetchedWords.single.toString(), 'https://audio.qurancdn.com/wbw/100_005_002.mp3');
    expect(players.last.loaded.single, endsWith('word_audio/wbw/100_005_002.mp3'));
    expect(players.last.calls, containsAllInOrder(['load', 'play']));

    // Second time: played from the device, nothing downloaded.
    await tester.tap(hear);
    await tester.pumpAndSettle();
    expect(testFetchedWords, hasLength(1));
    Navigator.of(tester.element(find.text('HEAR IT IN A QURAN WORD'))).pop();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapText(tester, 'Reading practice');
    await tapText(tester, 'Al-Ikhlaas');
    await tapText(tester, 'Word by word');
    final chip = find.bySemanticsLabel(RegExp('^Hear ')).first;
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(testFetchedWords.last.toString(), 'https://audio.qurancdn.com/wbw/112_001_001.mp3');
  });

  testWidgets('bayan: topics with Quran readings, add a lecture, play and open links', (tester) async {
    final players = await open(tester, '/bayan');
    expect(find.text('Tawheed'), findsOneWidget);
    await tapText(tester, 'Sabr (patience)');
    expect(find.text('No lectures saved for this topic yet.'), findsOneWidget);
    expect(find.byType(VerseExampleCard), findsWidgets);
    await tapText(tester, 'Add lecture');

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Patience in hardship');
    await tester.enterText(find.widgetWithText(TextField, 'Link (optional)'), 'not a link');
    await tester.pumpAndSettle();
    expect(find.text('Enter a web link starting with https://'), findsOneWidget);
    expect(tester.widget<TextButton>(find.widgetWithText(TextButton, 'Save')).onPressed, isNull);
    await tester.enterText(find.widgetWithText(TextField, 'Link (optional)'), 'https://example.org/sabr.mp3');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Patience in hardship'), findsOneWidget);

    await tester.tap(find.byTooltip('Play lecture').first);
    await tester.pumpAndSettle();
    expect(players.last.loaded.single, 'https://example.org/sabr.mp3');
    expect(find.byTooltip('Pause'), findsWidgets);

    await tester.tap(find.text('Patience in hardship'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Video'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open'));
    await tester.pumpAndSettle();
    expect(testShare.opened.single.toString(), 'https://example.org/sabr.mp3');

    await tapText(tester, 'Related hadith');
    expect(find.textContaining(RegExp('matches', caseSensitive: false)), findsOneWidget);
  });

  testWidgets('pronunciation guide: setting changes Tamil / Tanglish everywhere; no Arabic voice is explained',
      (tester) async {
    await open(tester, '/settings');
    await tester.scrollUntilVisible(find.text('Pronunciation guide'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Pronunciation guide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tamil and Tanglish'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Tamil and Tanglish').first)).pop();
    await tester.pumpAndSettle();
    expect(find.textContaining('ரப்பி'), findsOneWidget, reason: 'setting subtitle shows the example');

    GoRouter.of(tester.element(find.text('Pronunciation guide'))).push('/quran/1');
    await tester.pumpAndSettle();
    expect(find.text('அல்ஹம்து லில்லஹி ரப்பி ல்அாலமீன'), findsNothing);
    expect(find.text("bis'mi l-lahi l-rahmaani l-raheemi"), findsOneWidget);
    expect(find.text('பிஸ்மி ல்லஹி ல்ரஹ்மானி ல்ரஹீமி'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pronunciation guide'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Off'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('Off').first)).pop();
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.text('Pronunciation guide'))).push('/quran/1');
    await tester.pumpAndSettle();
    expect(find.text("bis'mi l-lahi l-rahmaani l-raheemi"), findsNothing);

    testLetterVoice.available = false;
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push('/coach/alphabet');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jīm'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Say "Jīm"'));
    await tester.pumpAndSettle();
    expect(find.textContaining('no Arabic voice'), findsOneWidget);
  });
}
