import 'package:meta/meta.dart';
import 'package:hidayah/core/services/sql.dart';

import '../../../core/utilities/arabic_normalizer.dart';

/// How often a word occurs in the Quran and a short verse that uses it, both
/// read from the Tanzil text in the app – never stored by hand.
@immutable
class WordInQuran {
  const WordInQuran({
    required this.word,
    required this.occurrences,
    required this.surah,
    required this.ayah,
    required this.text,
    required this.range,
    this.simple,
  });

  final String word;
  final int occurrences;
  final int surah;
  final int ayah;

  /// Uthmani text of the example verse.
  final String text;

  /// The word's position in [text], when it could be located in the
  /// Uthmani spelling (it is always found in the search spelling).
  final (int, int)? range;

  /// Tanzil Simple spelling, used when the Uthmani spelling differs (e.g.
  /// ٱلْحَيَوٰةَ for الحياة) and the word cannot be marked in the verse.
  final String? simple;

  /// The word as written in the Uthmani text, else in the Simple text.
  String get display => range == null ? (simple ?? word) : text.substring(range!.$1, range!.$2);
}

class QuranVocabularyRepository {
  QuranVocabularyRepository(this._db);

  final Database _db;
  Map<String, int>? _counts;

  Map<String, int> _wordCounts() {
    if (_counts != null) return _counts!;
    final counts = <String, int>{};
    for (final r in _db.select('SELECT text_search FROM verses')) {
      for (final w in (r['text_search'] as String).split(' ')) {
        if (w.isNotEmpty) counts[w] = (counts[w] ?? 0) + 1;
      }
    }
    return _counts = counts;
  }

  int occurrences(String word) => _wordCounts()[word] ?? 0;

  /// Null if [word] does not occur as a whole word.
  WordInQuran? lookup(String word) {
    final n = occurrences(word);
    if (n == 0) return null;
    // The shortest verse in which the word can also be marked in the
    // Uthmani text (Uthmani sometimes joins words, e.g. يا with the name
    // that follows it).
    final rows = _db.select(
      "SELECT surah, ayah, text_uthmani FROM verses WHERE ' ' || text_search || ' ' LIKE ? "
      'ORDER BY length(text_uthmani), id LIMIT 40',
      ['% $word %'],
    );
    var r = rows.first;
    var text = r['text_uthmani'] as String;
    (int, int)? range;
    for (final row in rows) {
      final t = row['text_uthmani'] as String;
      for (final m in RegExp(r'\S+').allMatches(t)) {
        if (ArabicNormalizer.searchVariants(m.group(0)!).contains(word)) {
          range = (m.start, m.end);
          break;
        }
      }
      if (range != null) {
        r = row;
        text = t;
        break;
      }
    }
    return WordInQuran(
      word: word,
      occurrences: n,
      surah: r['surah'] as int,
      ayah: r['ayah'] as int,
      text: text,
      range: range,
      simple: range == null ? simpleSpelling(word) : null,
    );
  }

  static final _marks = RegExp('[\u064B-\u065F\u0670\u06D6-\u06ED\u0640]');

  /// [word] in Tanzil's Simple spelling with its vowel marks, taken from the
  /// first verse that uses it (Simple writes long vowels and hamzah the way
  /// learners see them in modern books).
  String? simpleSpelling(String word) {
    final rows = _db.select(
      "SELECT text_simple FROM verses WHERE ' ' || text_search || ' ' LIKE ? ORDER BY id LIMIT 1",
      ['% $word %'],
    );
    if (rows.isEmpty) return null;
    for (final w in (rows.first['text_simple'] as String).split(' ')) {
      if (ArabicNormalizer.normalize(w) == word) return w;
    }
    return null;
  }

  /// The letters of a word with all vowel and Quranic marks removed.
  static List<String> letters(String word) =>
      word.replaceAll(_marks, '').split('').where((c) => c.trim().isNotEmpty).toList();
}
