import 'dart:convert';
import 'dart:io';

import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// Guards the shipped Quran database: structure, counts, and agreement with
/// the independently fetched introduction content.
void main() {
  late Database db;
  setUpAll(() => db = sqlite3.open('assets/db/quran.db', mode: OpenMode.readOnly));
  tearDownAll(() => db.close());

  int one(String sql, [List<Object?> args = const []]) => db.select(sql, args).first.values.first as int;

  test('6,236 verses in 114 surahs with matching per-surah counts', () {
    expect(one('SELECT count(*) FROM verses'), 6236);
    expect(one('SELECT count(*) FROM surahs'), 114);
    expect(one('SELECT sum(verse_count) FROM surahs'), 6236);
    final mismatched = db.select('''
      SELECT s.number FROM surahs s
      WHERE s.verse_count != (SELECT count(*) FROM verses v WHERE v.surah = s.number)
         OR s.verse_count != (SELECT max(ayah) FROM verses v WHERE v.surah = s.number)''');
    expect(mismatched, isEmpty);
    // Spot checks against well-known counts.
    for (final (surah, count) in [(1, 7), (2, 286), (9, 129), (18, 110), (36, 83), (108, 3), (114, 6)]) {
      expect(one('SELECT verse_count FROM surahs WHERE number = ?', [surah]), count, reason: 'surah $surah');
    }
  });

  test('verse ids are contiguous in mushaf order', () {
    expect(one('SELECT min(id) FROM verses'), 1);
    expect(one('SELECT max(id) FROM verses'), 6236);
    expect(one('SELECT count(*) FROM verses a JOIN verses b ON b.id = a.id + 1 '
        'WHERE NOT ((b.surah = a.surah AND b.ayah = a.ayah + 1) OR (b.surah = a.surah + 1 AND b.ayah = 1))'), 0);
  });

  test('divisions: 30 juz, 240 quarters, 7 manzils, 556 rukus, 604 pages, 15 sajdahs', () {
    for (final (kind, n) in [('juz', 30), ('quarter', 240), ('manzil', 7), ('ruku', 556), ('page', 604)]) {
      expect(one('SELECT count(*) FROM divisions WHERE kind = ?', [kind]), n, reason: kind);
    }
    expect(one('SELECT count(*) FROM verses WHERE sajdah IS NOT NULL'), 15);
    expect(one("SELECT page FROM verses WHERE surah = 2 AND ayah = 255"), 42);
    expect(one("SELECT juz FROM verses WHERE surah = 2 AND ayah = 142"), 2);
    expect(one("SELECT juz FROM verses WHERE surah = 78 AND ayah = 1"), 30);
    expect(one('SELECT sum(ruku_count) FROM surahs'), 556);
  });

  test('Bismillah is not repeated inside verse 1 (except Al-Fatiha, where it is verse 1)', () {
    final bismillah = ArabicNormalizer.normalize(
        db.select('SELECT text_uthmani FROM verses WHERE id = 1').first['text_uthmani'] as String);
    final offenders = [
      for (final r in db.select('SELECT surah, text_uthmani, text_simple FROM verses WHERE ayah = 1 AND surah > 1'))
        if (ArabicNormalizer.normalize(r['text_uthmani'] as String).startsWith(bismillah) ||
            ArabicNormalizer.normalize(r['text_simple'] as String).startsWith(bismillah))
          r['surah'],
    ];
    expect(offenders, isEmpty);
    expect(one('SELECT count(*) FROM surahs WHERE bismillah = 0'), 2); // 1 and 9
  });

  test('both translations are complete with attribution', () {
    for (final lang in ['en', 'ta']) {
      expect(one('SELECT count(*) FROM translation_$lang'), 6236, reason: lang);
      expect(one("SELECT count(*) FROM translation_$lang WHERE trim(text) = ''"), 0, reason: lang);
      expect(one("SELECT count(*) FROM translation_$lang WHERE text GLOB '([0-9]*) *'"), 0, reason: lang);
    }
    final sources = db.select('SELECT * FROM translation_sources');
    expect(sources.map((r) => r['language']), containsAll(['en', 'ta']));
    final meta = {for (final r in db.select('SELECT key, value FROM meta')) r['key']: r['value']};
    expect(meta['arabic_source'], 'Tanzil Project');
    expect(meta['arabic_notice'], contains('CHANGING IT IS NOT ALLOWED'));
  });

  test('Al-Alaq 96:1–5 matches the introduction content exactly', () {
    final intro = jsonDecode(File('assets/data/onboarding/al_alaq_intro.json').readAsStringSync());
    for (final v in intro['verses'] as List) {
      final r = db.select(
        'SELECT v.text_uthmani, e.text AS en, t.text AS ta FROM verses v '
        'JOIN translation_en e ON e.verse_id = v.id JOIN translation_ta t ON t.verse_id = v.id '
        'WHERE v.surah = 96 AND v.ayah = ?',
        [v['ayah']],
      ).single;
      expect(r['text_uthmani'], v['arabic']);
      expect(r['en'], v['translations']['en']);
      expect(r['ta'], v['translations']['ta']);
    }
  });

  test('manifest matches the database file', () {
    final manifest = jsonDecode(File('assets/db/quran_db.json').readAsStringSync());
    expect(manifest['bytes'], File('assets/db/quran.db').lengthSync());
    final meta = db.select("SELECT value FROM meta WHERE key = 'content_version'").single['value'];
    expect(manifest['contentVersion'], meta);
  });
}
