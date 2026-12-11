// Builds the word-pronunciation index for the Arabic Coach.
//
// Usage (from the project root):
//   dart run tool/build_word_audio.dart [--refresh]
//
// Output: assets/data/learning/word_audio.json
//
// Source: Quran.com's word-by-word recitation (audio.qurancdn.com), with the
// word list and each word's audio file from the Quran.com API v4. Each
// recording is paired with the app's Tanzil text only when the two texts are
// the same word after removing vowel and Quranic marks; a verse with any
// mismatch is left out, so a word never plays someone else's audio.
//
// Chosen at build time, from the Tanzil text:
//   * every verse the Coach shows (reading exercises, vocabulary and joining
//     examples);
//   * for each letter, a short word starting with it, from Al-Fatiha and
//     Juz ʿAmma;
//   * for each vowel mark, a short word showing it.
import 'dart:convert';
import 'dart:io';

import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:hidayah/features/arabic_coach/data/quran_vocabulary_repository.dart';
import 'package:sqlite3/sqlite3.dart';

const api = 'https://api.quran.com/api/v4';
const audioBase = 'https://audio.qurancdn.com/';
final cacheDir = Directory('build/word_audio_sources');

/// Words of a Tanzil Uthmani verse: (start, end) offsets, skipping the
/// stand-alone pause marks (they have no letters).
List<(int, int)> tanzilWords(String text) => [
      for (final m in RegExp(r'\S+').allMatches(text))
        if (ArabicNormalizer.normalize(m.group(0)!).isNotEmpty) (m.start, m.end),
    ];

String bare(String w) => ArabicNormalizer.normalize(w.replaceAll('ٰ', 'ا')).replaceAll('ا', '');

Future<void> main(List<String> args) async {
  final refresh = args.contains('--refresh');
  cacheDir.createSync(recursive: true);
  final db = sqlite3.open('assets/db/quran.db', mode: OpenMode.readOnly);
  final coach = jsonDecode(File('assets/data/learning/arabic_coach.json').readAsStringSync()) as Map<String, dynamic>;
  final client = HttpClient();
  String verseText(int s, int a) =>
      db.select('SELECT text_uthmani FROM verses WHERE surah = ? AND ayah = ?', [s, a]).first['text_uthmani'] as String;

  try {
    // ------------------------------------------------ verses the Coach needs
    final needed = <(int, int)>{};
    for (final r in coach['reading'] as List) {
      for (var a = r['from'] as int; a <= (r['to'] as int); a++) {
        needed.add((r['surah'] as int, a));
      }
    }
    final vocab = QuranVocabularyRepository(db);
    final vocabRefs = <String, (int, int)>{};
    for (final v in coach['vocabulary'] as List) {
      final w = vocab.lookup(v['word'] as String)!;
      vocabRefs[v['word'] as String] = (w.surah, w.ayah);
      needed.add((w.surah, w.ayah));
    }
    final joinRefs = <String, (int, int)>{};
    for (final w in coach['joiningWords'] as List) {
      final r = db.select(
        "SELECT surah, ayah FROM verses WHERE ' ' || text_search || ' ' LIKE ? AND (surah = 1 OR surah >= 78) "
        'ORDER BY length(text_uthmani) LIMIT 1',
        ['% $w %'],
      );
      final row = r.isNotEmpty
          ? r.first
          : db.select("SELECT surah, ayah FROM verses WHERE ' ' || text_search || ' ' LIKE ? ORDER BY length(text_uthmani) LIMIT 1",
              ['% $w %']).first;
      joinRefs[w as String] = (row['surah'] as int, row['ayah'] as int);
      needed.add(joinRefs[w]!);
    }
    // Example words come from Al-Fatiha and Juz ʿAmma.
    final shortSurahs = [1, for (var s = 78; s <= 114; s++) s];
    for (final s in shortSurahs) {
      final n = db.select('SELECT count(*) AS n FROM verses WHERE surah = ?', [s]).first['n'] as int;
      for (var a = 1; a <= n; a++) {
        needed.add((s, a));
      }
    }

    // ------------------------------------------- fetch and align per surah
    final aligned = <String, List<String>>{};
    final skipped = <String>[];
    for (final s in {for (final (s, _) in needed) s}.toList()..sort()) {
      final file = File('${cacheDir.path}/chapter_$s.json');
      if (refresh || !file.existsSync()) {
        stdout.writeln('Fetching surah $s…');
        final req = await client.getUrl(
            Uri.parse('$api/verses/by_chapter/$s?words=true&word_fields=text_uthmani&per_page=300'));
        final res = await req.close();
        if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode} for surah $s');
        file.writeAsStringSync(await utf8.decodeStream(res));
      }
      final verses = (jsonDecode(file.readAsStringSync()) as Map<String, dynamic>)['verses'] as List;
      for (final v in verses) {
        final key = v['verse_key'] as String;
        final [vs, va] = key.split(':').map(int.parse).toList();
        if (!needed.contains((vs, va))) continue;
        final text = verseText(vs, va);
        final ours = [for (final (a, b) in tanzilWords(text)) text.substring(a, b)];
        final theirs = [
          for (final w in v['words'] as List)
            if (w['char_type_name'] == 'word') (w['text_uthmani'] as String, w['audio_url'] as String?),
        ];
        var ok = ours.length == theirs.length && theirs.every((t) => t.$2 != null);
        for (var i = 0; ok && i < ours.length; i++) {
          ok = bare(ours[i]) == bare(theirs[i].$1);
        }
        if (ok) {
          aligned[key] = [for (final t in theirs) t.$2!];
        } else {
          skipped.add(key);
        }
      }
    }

    // ------------------------------------------------ letter example words
    // A short word that starts with the letter (as written, after removing
    // marks), not with the article ال, in a verse with aligned audio.
    final candidates = <(int, int, int, String)>[];
    for (final s in shortSurahs) {
      for (final r in db.select('SELECT ayah, text_uthmani FROM verses WHERE surah = ? ORDER BY ayah', [s])) {
        final key = '$s:${r['ayah']}';
        if (!aligned.containsKey(key)) continue;
        final text = r['text_uthmani'] as String;
        for (final (i, (a, b)) in tanzilWords(text).indexed) {
          candidates.add((s, r['ayah'] as int, i, text.substring(a, b)));
        }
      }
    }
    String letters(String w) => QuranVocabularyRepository.letters(w).join();
    int firstBySize((int, int, int, String) x, (int, int, int, String) y) {
      final c = letters(x.$4).length.compareTo(letters(y.$4).length);
      return c != 0 ? c : '${x.$1}'.compareTo('${y.$1}');
    }

    Map<String, Object> ref((int, int, int, String) c) => {'ref': '${c.$1}:${c.$2}', 'word': c.$3, 'text': c.$4};

    final letterExamples = <String, Object>{};
    for (final l in coach['letters'] as List) {
      final letter = l['letter'] as String;
      // Alif cannot begin a word as a vowel carrier; hamzah forms do.
      final starts = letter == 'ا' ? {'أ', 'إ'} : {letter};
      final matches = candidates.where((c) {
        final ls = letters(c.$4);
        return ls.length >= 2 && ls.length <= 5 && starts.contains(ls[0]) && !ls.startsWith('ال') && !ls.startsWith('ٱل');
      }).toList()
        ..sort(firstBySize);
      if (matches.isEmpty) {
        stderr.writeln('No example word for $letter');
        continue;
      }
      letterExamples[letter] = ref(matches.first);
    }

    // ------------------------------------------------ vowel-mark examples
    bool firstHas(String w, String mark) {
      final m = RegExp('^[ء-يٱ]([ً-ْٰۡ]*)').firstMatch(w);
      return m != null && m.group(1)!.contains(mark);
    }

    final harakatTests = <String, bool Function(String)>{
      'fatha': (w) => firstHas(w, 'َ'),
      'kasra': (w) => firstHas(w, 'ِ'),
      'damma': (w) => firstHas(w, 'ُ'),
      'sukun': (w) => w.contains('ْ') || w.contains('ۡ'),
      'shadda': (w) => w.contains('ّ'),
      'tanween_fath': (w) => w.contains('ً'),
      'tanween_kasr': (w) => w.contains('ٍ'),
      'tanween_damm': (w) => w.contains('ٌ'),
      'madd_alif': (w) => w.contains('َا'),
      // The long-vowel letter must carry no vowel of its own (هُوَ is not madd).
      'madd_ya': (w) => RegExp('\u0650\u064A(?![\u064B-\u0651])').hasMatch(w),
      'madd_waw': (w) => RegExp('\u064F\u0648(?![\u064B-\u0651])').hasMatch(w),
    };
    final harakatExamples = <String, Object>{};
    for (final MapEntry(:key, :value) in harakatTests.entries) {
      final matches = candidates.where((c) => letters(c.$4).length <= 5 && value(c.$4)).toList()..sort(firstBySize);
      if (matches.isNotEmpty) harakatExamples[key] = ref(matches.first);
    }

    // ------------------------------------------------- word positions
    int? indexOf((int, int) r, String word) {
      final text = verseText(r.$1, r.$2);
      for (final (i, (a, b)) in tanzilWords(text).indexed) {
        if (ArabicNormalizer.searchVariants(text.substring(a, b)).contains(word)) return i;
      }
      return null;
    }

    Map<String, Object> wordRefs(Map<String, (int, int)> refs) => {
          for (final MapEntry(:key, :value) in refs.entries)
            if (aligned.containsKey('${value.$1}:${value.$2}') && indexOf(value, key) != null)
              key: {'ref': '${value.$1}:${value.$2}', 'word': indexOf(value, key)!},
        };

    final out = {
      'source': 'Quran.com word-by-word recitation',
      'sourceUrl': 'https://quran.com',
      'audioBase': audioBase,
      'note': 'Each recording is matched to the Tanzil text word for word; verses that do not match exactly are left out.',
      'verses': aligned,
      'letters': letterExamples,
      'harakat': harakatExamples,
      'vocabulary': wordRefs(vocabRefs),
      'joining': wordRefs(joinRefs),
    };
    File('assets/data/learning/word_audio.json').writeAsStringSync(jsonEncode(out));
    stdout.writeln('Aligned ${aligned.length} verses (${skipped.length} left out: ${skipped.take(20).join(' ')}), '
        '${letterExamples.length}/28 letters, ${harakatExamples.length}/${harakatTests.length} vowel marks, '
        '${(out['vocabulary'] as Map).length} vocabulary, ${(out['joining'] as Map).length} joining words');
  } finally {
    client.close();
    db.close();
  }
}
