// Time budgets for the heaviest database work, measured on the real data.
// Budgets are for a development machine; low-end phones are several times
// slower, so each budget leaves room for that while catching regressions
// such as a lost index or an accidental full scan.
@Tags(['performance'])
library;

import 'package:hidayah/features/arabic_coach/data/quran_vocabulary_repository.dart';
import 'package:hidayah/features/hadith/data/hadith_repository.dart';
import 'package:hidayah/features/quran/data/sqlite_quran_repository.dart';
import 'package:hidayah/features/quran/domain/entities/quran_entities.dart';
import 'package:hidayah/features/tajweed/data/tajweed_examples_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  final quran = SqliteQuranRepository(testQuranDb);
  final hadith = HadithRepository(testHadithDb);

  /// Median of [runs] timings in milliseconds (the first run warms caches).
  double time(void Function() body, {int runs = 5}) {
    body();
    final samples = <int>[];
    for (var i = 0; i < runs; i++) {
      final sw = Stopwatch()..start();
      body();
      samples.add(sw.elapsedMicroseconds);
    }
    samples.sort();
    return samples[runs ~/ 2] / 1000;
  }

  void budget(String name, double ms, double limit) {
    // ignore: avoid_print
    print('${name.padRight(44)} ${ms.toStringAsFixed(2).padLeft(8)} ms  (budget $limit ms)');
    expect(ms, lessThan(limit), reason: name);
  }

  test('Quran reader data', () {
    budget('Al-Baqarah: 286 verses + 2 translations', time(() => quran.versesOfSurah(2, languages: {'en', 'ta'})), 60);
    budget('Al-Baqarah: Tajweed annotations', time(() => quran.tajweedForSurah(2)), 60);
    budget('Single verse with translations', time(() => quran.verse(const VerseRef(2, 255), languages: {'en', 'ta'})), 5);
  });

  test('Quran search', () {
    budget('search English "mercy"', time(() => quran.search('mercy')), 60);
    budget('search Arabic "الرحمن"', time(() => quran.search('الرحمن')), 60);
    budget('search Tamil "அல்லாஹ்"', time(() => quran.search('அல்லாஹ்')), 60);
  });

  test('Hadith', () {
    final biggest = testHadithDb.select('SELECT collection, book FROM hadiths GROUP BY 1, 2 ORDER BY count(*) DESC LIMIT 1').first;
    budget('largest hadith book', time(() => hadith.hadithsInBook(biggest['collection'] as String, biggest['book'] as int)), 80);
    budget('search English "prayer"', time(() => hadith.search('prayer')), 80);
    budget('search Arabic "الصلاة"', time(() => hadith.search('الصلاة')), 80);
    budget('search Tamil "தொழுகை"', time(() => hadith.search('தொழுகை')), 80);
    budget('reference "muslim 2564a"', time(() => hadith.search('muslim 2564a')), 5);
    budget('daily hadith (pool built once)', time(() => hadith.daily(DateTime(2026, 11, 10))), 5);
  });

  test('Learning', () {
    budget('vocabulary: first word count (full scan)', time(() => QuranVocabularyRepository(testQuranDb).lookup('الله'), runs: 3), 300);
    final vocab = QuranVocabularyRepository(testQuranDb)..lookup('الله');
    budget('vocabulary: next word', time(() => vocab.lookup('الكتاب')), 30);
    final tajweed = TajweedExamplesRepository(testQuranDb);
    budget('Tajweed examples for a rule', time(() => tajweed.examplesForRule('ikhfa')), 60);
    budget('Tajweed practice (10 questions)',
        time(() => tajweed.practice(['ikhfa', 'qalqalah'], distractorPool: ['iqlab', 'ghunnah'], seed: 1)), 60);
  });
}
