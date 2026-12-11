// Builds the word-by-word transliteration used by the pronunciation guide.
//
// Usage (from the project root):
//   dart run tool/build_transliteration.dart [--refresh]
//
// Output: assets/data/transliteration.json
//   {"verses": {"1:2": "al-ḥamdu|lillahi|rabbi|l-ʿālamīna", …}}
//
// Source: the Quran.com API v4 word transliteration (English, scholarly
// style). Words are matched one for one to the app's Tanzil Uthmani text,
// exactly as in tool/build_word_audio.dart; a verse whose words do not all
// match is left out rather than shown against the wrong words. Tanglish and
// Tamil-script forms are derived in the app (lib/core/utilities/
// transliteration.dart), so only the source text is stored.
import 'dart:convert';
import 'dart:io';

import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:sqlite3/sqlite3.dart';

const api = 'https://api.quran.com/api/v4';
final cacheDir = Directory('build/word_audio_sources');

String bare(String w) => ArabicNormalizer.normalize(w.replaceAll('ٰ', 'ا')).replaceAll('ا', '');

Future<void> main(List<String> args) async {
  final refresh = args.contains('--refresh');
  cacheDir.createSync(recursive: true);
  final db = sqlite3.open('assets/db/quran.db', mode: OpenMode.readOnly);
  final client = HttpClient();
  final verses = <String, String>{};
  final skipped = <String>[];
  try {
    for (var s = 1; s <= 114; s++) {
      final file = File('${cacheDir.path}/chapter_$s.json');
      if (refresh || !file.existsSync()) {
        stdout.writeln('Fetching surah $s…');
        final res = await (await client.getUrl(
          Uri.parse('$api/verses/by_chapter/$s?words=true&word_fields=text_uthmani&per_page=300'),
        ))
            .close();
        if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode} for surah $s');
        file.writeAsStringSync(await utf8.decodeStream(res));
      }
      final data = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final list = data['verses'] as List;
      final expected = db.select('SELECT count(*) AS n FROM verses WHERE surah = ?', [s]).first['n'] as int;
      if (list.length != expected) throw StateError('surah $s: ${list.length} verses, expected $expected');
      for (final v in list) {
        final key = v['verse_key'] as String;
        final [vs, va] = key.split(':').map(int.parse).toList();
        final text = db.select('SELECT text_uthmani FROM verses WHERE surah = ? AND ayah = ?', [vs, va]).first['text_uthmani']
            as String;
        final ours = [
          for (final w in text.split(RegExp(r'\s+')))
            if (ArabicNormalizer.normalize(w).isNotEmpty) w,
        ];
        final theirs = [
          for (final w in v['words'] as List)
            if (w['char_type_name'] == 'word') (w['text_uthmani'] as String, (w['transliteration'] as Map?)?['text'] as String?),
        ];
        var ok = ours.length == theirs.length && theirs.every((t) => t.$2 != null && t.$2!.trim().isNotEmpty);
        for (var i = 0; ok && i < ours.length; i++) {
          ok = bare(ours[i]) == bare(theirs[i].$1);
        }
        if (ok) {
          verses[key] = [for (final t in theirs) t.$2!.trim().replaceAll('|', '')].join('|');
        } else {
          skipped.add(key);
        }
      }
    }
    File('assets/data/transliteration.json').writeAsStringSync(jsonEncode({
      'source': 'Quran.com word transliteration',
      'sourceUrl': 'https://quran.com',
      'verses': verses,
    }));
    stdout.writeln('Transliteration for ${verses.length} of 6236 verses; ${skipped.length} left out'
        '${skipped.isEmpty ? '' : ': ${skipped.take(30).join(' ')}'}');
  } finally {
    client.close();
    db.close();
  }
}
