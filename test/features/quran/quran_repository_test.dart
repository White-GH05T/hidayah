import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:hidayah/features/quran/data/sqlite_quran_repository.dart';
import 'package:hidayah/features/quran/domain/entities/quran_entities.dart';
import 'package:hidayah/features/quran/domain/entities/search_results.dart';
import 'package:hidayah/features/quran/presentation/controllers/reading_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Database db;
  late SqliteQuranRepository repo;
  setUpAll(() {
    db = sqlite3.open('assets/db/quran.db', mode: OpenMode.readOnly);
    repo = SqliteQuranRepository(db);
  });
  tearDownAll(() => db.close());

  group('reading', () {
    test('surah metadata', () {
      final s = repo.surah(2);
      expect(s.verseCount, 286);
      expect(s.revelationType, RevelationType.medinan);
      expect(s.hasBismillahHeader, isTrue);
      expect(repo.surah(1).hasBismillahHeader, isFalse);
      expect(repo.surah(9).hasBismillahHeader, isFalse);
      expect(() => repo.surah(115), throwsRangeError);
    });

    test('verses of a surah carry only the requested translations', () {
      final arabicOnly = repo.versesOfSurah(112);
      expect(arabicOnly, hasLength(4));
      expect(arabicOnly.first.translations, isEmpty);

      final both = repo.versesOfSurah(112, languages: {'en', 'ta'});
      expect(both.every((v) => v.translations.keys.toSet().containsAll({'en', 'ta'})), isTrue);
      expect(both.map((v) => v.ayah), [1, 2, 3, 4]);
    });

    test('verse ids and divisions', () {
      expect(repo.verseId(const VerseRef(1, 1)), 1);
      expect(repo.verseId(const VerseRef(114, 6)), 6236);
      final juz = repo.divisions(DivisionKind.juz);
      expect(juz, hasLength(30));
      expect(juz[1].start, const VerseRef(2, 142));
      expect(repo.verse(const VerseRef(2, 255)).page, 42);
    });

    test('Arabic scripts differ but describe the same verse', () {
      final v = repo.verse(const VerseRef(1, 2));
      expect(v.arabic(ArabicScript.uthmani), isNot(v.arabic(ArabicScript.simple)));
      expect(ArabicNormalizer.searchVariants(v.arabic(ArabicScript.uthmani)),
          contains(ArabicNormalizer.normalize(v.arabic(ArabicScript.simple))));
    });
  });

  group('search', () {
    test('verse reference', () {
      final r = repo.search('2:255');
      expect(r.shortcuts.whereType<VerseShortcut>().single.ref, const VerseRef(2, 255));
      expect(repo.search('2 255').shortcuts.whereType<VerseShortcut>(), hasLength(1));
      expect(repo.search('2:999').shortcuts.whereType<VerseShortcut>(), isEmpty);
    });

    test('surah number, juz and page', () {
      final r = repo.search('18');
      expect(r.shortcuts.whereType<SurahShortcut>().single.surah.number, 18);
      expect(r.shortcuts.whereType<DivisionShortcut>().single.division.number, 18);
      expect(repo.search('juz 30').shortcuts.whereType<DivisionShortcut>().single.division.start,
          const VerseRef(78, 1));
      expect(repo.search('page 42').shortcuts.whereType<DivisionShortcut>().single.division.kind, DivisionKind.page);
    });

    test('surah names in English, transliteration and Arabic', () {
      int first(String q) => repo.search(q).shortcuts.whereType<SurahShortcut>().first.surah.number;
      expect(first('Kahf'), 18);
      expect(first('al-baqarah'), 2);
      expect(first('The Cave'), 18);
      expect(first('الكهف'), 18);
    });

    test('Arabic words match with or without harakat', () {
      final plain = repo.search('الرحمن').verses;
      final voweled = repo.search('ٱلرَّحْمَـٰنِ').verses;
      expect(plain, isNotEmpty);
      expect(voweled.map((h) => h.ref), plain.map((h) => h.ref));
      expect(plain.first.field, SearchField.arabic);

      // Text copied from the Uthmani display finds its own verse.
      final uthmani = repo.verse(const VerseRef(1, 2)).arabic(ArabicScript.uthmani);
      expect(repo.search(uthmani).verses.map((h) => h.ref), contains(const VerseRef(1, 2)));
    });

    test('English and Tamil words', () {
      final en = repo.search('mercy');
      expect(en.verses, isNotEmpty);
      expect(en.verses.first.field, SearchField.english);
      expect(en.verses.first.snippet, contains(VerseSearchHit.highlightStart));
      expect(en.hasMoreVerses, isTrue, reason: '"mercy" matches far more than one page');
      expect(repo.search('Kursi').hasMoreVerses, isFalse);

      final ta = repo.search('பொறுமை');
      expect(ta.verses, isNotEmpty);
      expect(ta.verses.first.field, SearchField.tamil);
    });

    test('odd input never throws', () {
      for (final q in ['"', '***', 'AND OR NOT', '(', 'a"b', '  ']) {
        expect(() => repo.search(q), returnsNormally, reason: q);
      }
    });
  });

  test('reading preferences parse defensively', () {
    final p = ReadingPreferences.fromJson({
      'arabicStyle': 'naskh',
      'translationMode': 'nonsense',
      'arabicFontSize': 999,
      'lineHeight': 'x',
    });
    expect(p.arabicStyle, ArabicStyle.naskh);
    expect(p.translationMode, const ReadingPreferences().translationMode);
    expect(p.arabicFontSize, ReadingPreferences.arabicSizeRange.max);
    expect(p.lineHeight, const ReadingPreferences().lineHeight);
    expect(ReadingPreferences.fromJson(p.toJson()), p);
  });
}
