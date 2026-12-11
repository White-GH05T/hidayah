import 'dart:math';

import 'package:meta/meta.dart';
import 'package:hidayah/core/services/sql.dart';

import '../../../core/utilities/arabic_normalizer.dart';
import '../../learning/domain/learning_content.dart';

/// A real verse with the letters of one rule marked: UTF-16 [ranges] into
/// [text] (the Uthmani text exactly as stored).
@immutable
class RuleExample {
  const RuleExample({required this.surah, required this.ayah, required this.text, required this.ranges, required this.ruleKey});

  final int surah;
  final int ayah;
  final String text;
  final List<(int, int)> ranges;
  final String ruleKey;
}

@immutable
class PracticeQuestion {
  const PracticeQuestion({required this.example, required this.options, required this.answer});

  /// One highlighted span in a verse.
  final RuleExample example;

  /// Rule keys to choose from; [answer] is among them.
  final List<String> options;
  final String answer;
}

/// Tajweed examples drawn from the Quran database: annotated rules come from
/// the cpfair/quran-tajweed annotations; the three rules that dataset does
/// not mark come from the curated list in the lesson content.
class TajweedExamplesRepository {
  TajweedExamplesRepository(this._db);

  final Database _db;

  /// Up to [limit] verses showing [ruleKey], preferring the short surahs most
  /// learners know (from An-Naba onwards), then the shortest verses.
  List<RuleExample> examplesForRule(String ruleKey, {int limit = 3}) {
    final rows = _db.select(
      'SELECT v.id, v.surah, v.ayah, v.text_uthmani, t.start, t."end" FROM tajweed t '
      'JOIN verses v ON v.id = t.verse_id WHERE t.rule = ? '
      'ORDER BY (v.surah < 78), length(v.text_uthmani), v.id, t.start LIMIT 400',
      [ruleKey],
    );
    final byVerse = <int, RuleExample>{};
    for (final r in rows) {
      final id = r['id'] as int;
      if (!byVerse.containsKey(id) && byVerse.length == limit) break;
      final e = byVerse[id];
      final range = (r['start'] as int, r['end'] as int);
      byVerse[id] = RuleExample(
        surah: r['surah'] as int,
        ayah: r['ayah'] as int,
        text: r['text_uthmani'] as String,
        ranges: [...?e?.ranges, range],
        ruleKey: ruleKey,
      );
    }
    return byVerse.values.toList();
  }

  String verseText(int surah, int ayah) =>
      _db.select('SELECT text_uthmani FROM verses WHERE surah = ? AND ayah = ?', [surah, ayah]).first['text_uthmani'] as String;

  /// Locates a curated example's words in the Uthmani text. Words are
  /// compared in search-normalised form; null when they are not found
  /// (tests require every bundled example to resolve).
  RuleExample? resolve(CuratedExample e) {
    final text = verseText(e.surah, e.ayah);
    final words = <(int, int, Set<String>)>[];
    for (final m in RegExp(r'\S+').allMatches(text)) {
      final forms = ArabicNormalizer.searchVariants(m.group(0)!)..remove('');
      if (forms.isNotEmpty) words.add((m.start, m.end, forms));
    }
    for (var i = 0; i + e.words.length <= words.length; i++) {
      var ok = true;
      for (var j = 0; j < e.words.length && ok; j++) {
        ok = words[i + j].$3.contains(e.words[j]);
      }
      if (ok) {
        return RuleExample(
          surah: e.surah,
          ayah: e.ayah,
          text: text,
          ranges: [(words[i].$1, words[i + e.words.length - 1].$2)],
          ruleKey: e.rule,
        );
      }
    }
    return null;
  }

  /// [count] questions: a verse with one annotated span highlighted, and the
  /// rule it shows among three others. Distractors never include a rule that
  /// is also annotated on the highlighted letters, so every question has
  /// exactly one right answer according to the annotations.
  List<PracticeQuestion> practice(List<String> ruleKeys, {required List<String> distractorPool, int count = 10, int? seed}) {
    final random = Random(seed);
    final placeholders = List.filled(ruleKeys.length, '?').join(',');
    // One pass for the candidate annotations (row ids only), then each
    // question fetches a single row by id – no per-question sorting.
    final candidates = [
      for (final r in _db.select(
        'SELECT t.rowid AS id FROM tajweed t JOIN verses v ON v.id = t.verse_id '
        'WHERE t.rule IN ($placeholders) AND length(v.text_uthmani) < 150',
        ruleKeys,
      ))
        r['id'] as int,
    ];
    if (candidates.isEmpty) return const [];
    final questions = <PracticeQuestion>[];
    final seen = <String>{};
    for (var attempt = 0; questions.length < count && attempt < count * 6; attempt++) {
      final r = _db.select(
        'SELECT v.id, v.surah, v.ayah, v.text_uthmani, t.start, t."end", t.rule FROM tajweed t '
        'JOIN verses v ON v.id = t.verse_id WHERE t.rowid = ?',
        [candidates[random.nextInt(candidates.length)]],
      ).first;
      final start = r['start'] as int, end = r['end'] as int;
      if (!seen.add('${r['id']}:$start')) continue;
      final answer = r['rule'] as String;
      final overlapping = {
        for (final o in _db.select(
          'SELECT rule FROM tajweed WHERE verse_id = ? AND start < ? AND "end" > ?',
          [r['id'], end, start],
        ))
          o['rule'] as String,
      };
      final others = <String>{
        for (final k in [...ruleKeys, ...distractorPool])
          if (k != answer && !overlapping.contains(k)) k,
      }.toList();
      // Prefer distractors from the same lesson; fill from the wider pool.
      final sameLesson = others.where(ruleKeys.contains).toList()..shuffle(random);
      final wider = others.where((k) => !ruleKeys.contains(k)).toList()..shuffle(random);
      final options = [answer, ...[...sameLesson, ...wider].take(3)]..shuffle(random);
      if (options.length < 2) continue;
      questions.add(PracticeQuestion(
        example: RuleExample(
          surah: r['surah'] as int,
          ayah: r['ayah'] as int,
          text: r['text_uthmani'] as String,
          ranges: [(start, end)],
          ruleKey: answer,
        ),
        options: options,
        answer: answer,
      ));
    }
    return questions;
  }
}
