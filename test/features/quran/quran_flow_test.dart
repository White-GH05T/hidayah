import 'package:hidayah/features/bookmarks/presentation/screens/collection_screen.dart';
import 'package:hidayah/features/home/presentation/screens/home_screen.dart';
import 'package:hidayah/features/quran/presentation/screens/quran_index_screen.dart';
import 'package:hidayah/features/quran/presentation/screens/quran_reader_screen.dart';
import 'package:hidayah/features/quran/presentation/screens/search_screen.dart';
import 'package:hidayah/features/quran/presentation/widgets/continue_reading_card.dart';
import 'package:hidayah/features/quran/presentation/widgets/reading_settings_sheet.dart';
import 'package:hidayah/features/quran/presentation/widgets/verse_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:sqlite3/sqlite3.dart';

import '../../helpers/test_app.dart';

const _done = {'onboarding.completed.v1': true};

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized().platformDispatcher.views.first
      ..physicalSize = const Size(1170, 2532)
      ..devicePixelRatio = 3;
  });
  tearDown(() => TestWidgetsFlutterBinding.instance.platformDispatcher.views.first.reset());

  Finder verse(int ayah) => find.byWidgetPredicate((w) => w is VerseView && w.verse.ayah == ayah);

  testWidgets('home → Quran index → reader; position is saved and resumable', (tester) async {
    final userDb = newTestUserDb();
    final (app, _, _) = await buildTestApp(prefs: _done, userDb: userDb);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    expect(find.byType(ContinueReadingCard), findsNothing, reason: 'no fake progress before reading');
    await tester.scrollUntilVisible(find.text('Quran'), 200, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.text('Quran').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quran').first);
    await tester.pumpAndSettle();
    expect(find.byType(QuranIndexScreen), findsOneWidget);

    await tester.tap(find.text('Al-Faatiha'));
    await tester.pumpAndSettle();
    expect(find.byType(QuranReaderScreen), findsOneWidget);
    expect(verse(1), findsOneWidget);
    // Translations shown by default, labelled.
    expect(find.text('ENGLISH'), findsWidgets);
    expect(find.text('தமிழ்'.toUpperCase()), findsWidgets);

    // Reading position is recorded after the reader settles.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(userDb.select('SELECT surah, ayah FROM reading_history').single['surah'], 1);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(ContinueReadingCard), -200, scrollable: find.byType(Scrollable).first);
    expect(find.byType(ContinueReadingCard), findsOneWidget);
    expect(find.text('Al-Faatiha'), findsOneWidget);
  });

  testWidgets('reader opens at a verse and switches translations without losing it', (tester) async {
    final (app, prefs, _) = await buildTestApp(prefs: _done);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    final router = tester.element(find.byType(HomeScreen));
    GoRouter.of(router).push('/quran/2?ayah=255&highlight=1');
    await tester.pumpAndSettle();

    expect(verse(255), findsOneWidget);
    expect(find.textContaining('v. 255'), findsOneWidget);

    await tester.tap(find.byTooltip('Reading settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('+ EN'),
      200,
      scrollable: find.descendant(of: find.byType(ReadingSettingsSheet), matching: find.byType(Scrollable)).first,
    );
    await tester.tap(find.text('Arabic').last);
    await tester.pumpAndSettle();
    expect(prefs.getString('reading.preferences.v1'), contains('arabicOnly'));
    await tester.tapAt(const Offset(20, 40)); // dismiss sheet
    await tester.pumpAndSettle();

    expect(find.text('ENGLISH'), findsNothing);
    expect(verse(255), findsOneWidget, reason: 'position kept after changing the translation mode');
  });

  testWidgets('bookmark a verse range with a note, then find it in the collection', (tester) async {
    final userDb = newTestUserDb();
    final (app, _, _) = await buildTestApp(prefs: _done, userDb: userDb);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(HomeScreen))).push('/quran/112');
    await tester.pumpAndSettle();

    await tester.tap(verse(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add bookmark'));
    await tester.pumpAndSettle();

    // Default collections exist; extend to verse 3 and add a note.
    expect(find.text('Daily Reading'), findsOneWidget);
    await tester.tap(find.byTooltip('More verses'));
    await tester.tap(find.byTooltip('More verses'));
    await tester.enterText(find.byType(TextField), 'Memorise with the family');
    await tester.tap(find.text('Memorization'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    final row = userDb.select('SELECT surah, ayah_start, ayah_end, note FROM bookmarks').single;
    expect([row['surah'], row['ayah_start'], row['ayah_end'], row['note']], [112, 1, 3, 'Memorise with the family']);
    // Verses are taller with the pronunciation guide; verse 2 may be below.
    if (verse(2).evaluate().isEmpty) {
      await tester.scrollUntilVisible(verse(2), 300, scrollable: find.byType(Scrollable).first);
    }
    expect(tester.widget<VerseView>(verse(2)).bookmarkColor, isNotNull);
    await tester.scrollUntilVisible(verse(4), 300, scrollable: find.byType(Scrollable).first);
    expect(tester.widget<VerseView>(verse(4)).bookmarkColor, isNull);

    GoRouter.of(tester.element(find.byType(QuranReaderScreen))).push('/bookmarks');
    await tester.pumpAndSettle();
    expect(find.text('1 bookmark'), findsOneWidget);
    await tester.tap(find.text('Memorization'));
    await tester.pumpAndSettle();
    expect(find.byType(CollectionScreen), findsOneWidget);
    expect(find.text('Memorise with the family'), findsOneWidget);
    expect(find.textContaining('112:1–3'), findsOneWidget);
  });

  testWidgets('search: reference shortcut and saved history', (tester) async {
    final userDb = newTestUserDb();
    final (app, _, _) = await buildTestApp(prefs: _done, userDb: userDb);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), '2:255');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Al-Baqara 2:255'));
    await tester.pumpAndSettle();
    expect(verse(255), findsOneWidget);
    expect(_queries(userDb), ['2:255']);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'mercy');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('MATCHING VERSES', findRichText: true), findsOneWidget);
  });
}

List<String> _queries(Database db) => [for (final r in db.select('SELECT query FROM search_history')) r['query'] as String];
