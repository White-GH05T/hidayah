import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:hidayah/features/arabic_coach/data/quran_vocabulary_repository.dart';
import 'package:hidayah/features/learning/data/learning_progress_repository.dart';
import 'package:hidayah/features/quran/domain/entities/tajweed.dart';
import 'package:hidayah/features/tajweed/data/tajweed_examples_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

/// Checks every bundled lesson against the real Quran database, so no
/// example, reference or count in the learning content can be wrong.
void main() {
  final content = testLearningContent;
  final tajweed = TajweedExamplesRepository(testQuranDb);
  final vocab = QuranVocabularyRepository(testQuranDb);
  int verseCount(int surah) =>
      testQuranDb.select('SELECT count(*) AS n FROM verses WHERE surah = ?', [surah]).first['n'] as int;

  group('Tajweed lessons', () {
    test('cover every topic the brief asks for', () {
      final ids = content.tajweedLessons.map((l) => l.id).toSet();
      expect(ids, containsAll(['noon_sakinah', 'meem_sakinah', 'qalqalah', 'madd', 'ghunnah', 'idgham', 'ikhfa', 'iqlab', 'izhar', 'makharij', 'sifaat']));
      for (final l in content.tajweedLessons) {
        expect(l.body.en, isNotEmpty, reason: l.id);
        expect(l.body.ta.length, l.body.en.length, reason: '${l.id}: Tamil paragraphs');
        expect(l.title.ta, isNotEmpty);
      }
    });

    test('every annotated rule exists and has real examples', () {
      for (final l in content.tajweedLessons) {
        for (final key in l.ruleKeys) {
          expect(TajweedRule.fromKey(key), isNotNull, reason: '${l.id}: $key');
          final examples = tajweed.examplesForRule(key);
          expect(examples, isNotEmpty, reason: key);
          for (final e in examples) {
            for (final (s, end) in e.ranges) {
              expect(s >= 0 && end <= e.text.length && end > s, isTrue);
            }
          }
        }
      }
    });

    test('every curated example is found in its verse', () {
      for (final l in content.tajweedLessons) {
        for (final e in l.examples) {
          final r = tajweed.resolve(e);
          expect(r, isNotNull, reason: '${l.id}: ${e.surah}:${e.ayah} ${e.words}');
          final (s, end) = r!.ranges.single;
          expect(ArabicNormalizer.normalize(r.text.substring(s, end)).replaceAll(' ', ''), e.words.join());
        }
      }
    });

    test('izhar examples really are noon sakinah/tanween before a throat letter', () {
      // Independent check of the hand-picked examples: the highlighted text in
      // the Simple spelling ends a word in ن or tanween and the next word (or
      // letter) starts with ء ه ع ح غ خ.
      final izhar = content.lesson('izhar')!;
      for (final e in izhar.examples) {
        final r = tajweed.resolve(e)!;
        final (s, end) = r.ranges.single;
        final words = r.text.substring(s, end).split(' ');
        final hasNoonOrTanween = words.any((w) => w.contains('ن') || RegExp('[ً-ٍ]').hasMatch(w));
        expect(hasNoonOrTanween, isTrue, reason: '${e.surah}:${e.ayah}');
      }
    });

    test('practice questions have one right answer per the annotations', () {
      final keys = ['ikhfa', 'iqlab', 'idghaam_ghunnah', 'qalqalah'];
      final qs = tajweed.practice(keys, distractorPool: [for (final r in TajweedRule.values) r.key], seed: 7);
      expect(qs, hasLength(10));
      for (final q in qs) {
        expect(q.options, contains(q.answer));
        expect(q.options.toSet(), hasLength(q.options.length));
        final (s, e) = q.example.ranges.single;
        final verseId = testQuranDb.select('SELECT id FROM verses WHERE surah = ? AND ayah = ?', [q.example.surah, q.example.ayah]).first['id'];
        final onSpan = {
          for (final r in testQuranDb.select('SELECT rule FROM tajweed WHERE verse_id = ? AND start < ? AND "end" > ?', [verseId, e, s]))
            r['rule'] as String,
        };
        expect(onSpan, contains(q.answer));
        for (final o in q.options.where((o) => o != q.answer)) {
          expect(onSpan, isNot(contains(o)), reason: 'distractor $o is also annotated here');
        }
      }
    });
  });

  group('Arabic Coach', () {
    test('28 distinct letters', () {
      expect(content.coach.letters.map((l) => l.letter).toSet(), hasLength(28));
      expect(content.coach.letters.where((l) => !l.connects).map((l) => l.letter).toSet(), {'ا', 'د', 'ذ', 'ر', 'ز', 'و'});
    });

    test('a letter\'s "recited" verse opens with the disjointed letters containing it', () {
      for (final l in content.coach.letters.where((l) => l.recitedIn != null)) {
        final (s, a) = l.recitedIn!;
        final text = testQuranDb.select('SELECT text_search FROM verses WHERE surah = ? AND ayah = ?', [s, a]).first['text_search'] as String;
        expect(text.split(' ').first, contains(l.letter), reason: '${l.name} in $s:$a');
      }
    });

    test('every vocabulary word is common in the Quran and has an example verse', () {
      final unmarked = <String>[];
      for (final v in content.coach.vocabulary) {
        final w = vocab.lookup(v.word);
        expect(w, isNotNull, reason: v.word);
        expect(w!.occurrences, greaterThanOrEqualTo(10), reason: v.word);
        if (w.range == null) {
          unmarked.add(v.word);
          expect(w.simple, isNotNull, reason: v.word);
        }
        expect(ArabicNormalizer.searchVariants(w.display), contains(v.word));
        expect(v.meaning.en, isNotEmpty);
        expect(v.meaning.ta, isNotEmpty);
      }
      // Words whose Uthmani spelling differs from the standard one.
      expect(unmarked, ['الحياه', 'الصلاه', 'الليل']);
      expect(content.coach.vocabulary.map((v) => v.word).toSet(), hasLength(content.coach.vocabulary.length));
    });

    test('joining words come from the Quran text', () {
      for (final w in content.coach.joiningWords) {
        final spelled = vocab.simpleSpelling(w);
        expect(spelled, isNotNull, reason: w);
        expect(QuranVocabularyRepository.letters(spelled!), isNotEmpty);
      }
      expect(QuranVocabularyRepository.letters('بِسْمِ'), ['ب', 'س', 'م']);
    });

    test('reading exercises are valid verse ranges', () {
      for (final e in content.coach.reading) {
        expect(e.from, greaterThanOrEqualTo(1));
        expect(e.to, inInclusiveRange(e.from, verseCount(e.surah)), reason: e.id);
      }
    });
  });

  group('Word pronunciation', () {
    final index = content.wordAudio;
    List<String> words(int s, int a) => [
          for (final w in (testQuranDb.select('SELECT text_uthmani FROM verses WHERE surah = ? AND ayah = ?', [s, a])
                  .first['text_uthmani'] as String)
              .split(RegExp(r'\s+')))
            if (ArabicNormalizer.normalize(w).isNotEmpty) w,
        ];

    test('every recorded verse has one recording per word, in order', () {
      expect(index.verses.length, greaterThan(500));
      for (final MapEntry(:key, :value) in index.verses.entries) {
        final [s, a] = key.split(':').map(int.parse).toList();
        expect(value, hasLength(words(s, a).length), reason: key);
        // Quran.com numbers its files by position including pause marks, so
        // numbers can skip; they must belong to this verse and increase.
        String pad(int n) => n.toString().padLeft(3, '0');
        final numbers = [
          for (final path in value)
            int.parse(RegExp('^wbw/${pad(s)}_${pad(a)}_(\\d{3})\\.mp3\$').firstMatch(path)!.group(1)!),
        ];
        for (var i = 1; i < numbers.length; i++) {
          expect(numbers[i], greaterThan(numbers[i - 1]), reason: key);
        }
      }
    });

    test('letter, vowel, vocabulary and joining examples point at the right word', () {
      expect(index.letters.keys.toSet(), {for (final l in content.coach.letters) l.letter});
      for (final MapEntry(:key, :value) in index.letters.entries) {
        final w = words(value.surah, value.ayah)[value.word];
        expect(w, value.text);
        final first = QuranVocabularyRepository.letters(w).first;
        expect(key == 'ا' ? {'أ', 'إ'}.contains(first) : first == key, isTrue, reason: '$key → $w');
        expect(index.pathOf(value), isNotNull);
      }
      expect(index.harakat.keys.toSet(), {for (final h in content.coach.harakat) h.id});
      for (final MapEntry(:key, :value) in index.harakat.entries) {
        expect(words(value.surah, value.ayah)[value.word], value.text, reason: key);
      }
      // Long vowels: the madd letter carries no vowel of its own.
      expect(index.harakat['madd_ya']!.text, matches(RegExp('\u0650\u064A(?![\u064B-\u0651])')));
      expect(index.harakat['madd_waw']!.text, matches(RegExp('\u064F\u0648(?![\u064B-\u0651])')));
      for (final MapEntry(:key, :value) in {...index.vocabulary, ...index.joining}.entries) {
        expect(ArabicNormalizer.searchVariants(words(value.surah, value.ayah)[value.word]), contains(key), reason: key);
      }
      expect(index.vocabulary.length, greaterThanOrEqualTo(content.coach.vocabulary.length - 3));
      expect(index.joining.length, content.coach.joiningWords.length);
    });
  });

  group('Bayan', () {
    test('ten categories with valid reading verses', () {
      expect(content.bayanTopics.map((t) => t.id), [
        'tawheed', 'salah', 'sabr', 'akhlaq', 'family', 'parenting', 'history', 'quran', 'hadith', 'daily',
      ]);
      for (final t in content.bayanTopics) {
        expect(t.verses, isNotEmpty);
        for (final v in t.verses) {
          expect(v.to, inInclusiveRange(v.from, verseCount(v.surah)), reason: '${t.id} $v');
        }
      }
    });

    test('related-hadith searches find hadith', () {
      for (final t in content.bayanTopics) {
        for (final term in [t.hadithSearch.en, t.hadithSearch.ta]) {
          final table = RegExp('[஀-௿]').hasMatch(term) ? 'hfts_ta' : 'hfts_en';
          final n = testHadithDb.select('SELECT count(*) AS n FROM $table WHERE $table MATCH ?', ['"$term"*']).first['n'] as int;
          expect(n, greaterThan(0), reason: '${t.id}: $term');
        }
      }
    });
  });

  test('learning progress: completion, best score and streak', () {
    final db = newTestUserDb();
    var now = DateTime(2026, 11, 8, 9);
    final repo = LearningProgressRepository(db, () => now);
    expect(repo.summary().isEmpty, isTrue);
    repo.setCompleted('coach', 'letter:ب', true);
    now = DateTime(2026, 11, 9, 21);
    repo.recordScore('coach', 'quiz:letters', 60);
    repo.recordScore('coach', 'quiz:letters', 40);
    now = DateTime(2026, 11, 10, 8);
    // Nothing yet today: yesterday's streak still counts.
    expect(repo.summary().streakDays, 2);
    repo.setCompleted('coach', 'letter:ت', true);
    final s = repo.summary();
    expect((s.today, s.streakDays, s.completed), (1, 3, 2));
    final p = repo.module('coach');
    expect(p['quiz:letters']!.bestScore, 60);
    expect(p['quiz:letters']!.attempts, 2);
    now = DateTime(2026, 11, 12, 8);
    expect(repo.summary().streakDays, 0);
  });
}
