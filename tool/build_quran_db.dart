// Builds the read-only Quran database shipped with the app.
//
// Usage (from the project root):
//   dart run tool/build_quran_db.dart
//
// Output:
//   assets/db/quran.db          – SQLite (FTS5) database
//   assets/db/quran_db.json     – manifest (content version, sources)
//
// Sources (downloaded into build/quran_sources/):
//   * Tanzil Project – Uthmani 1.1 and Simple texts, Simple-Clean (search),
//     and quran-data.xml (surahs, juz, hizb quarters, manzils, rukus, pages,
//     sajdahs). Licence: CC BY 3.0, verbatim copies only.
//   * QuranEnc.com – english_saheeh and tamil_omar translation databases.
//
// The Arabic text is stored exactly as delivered. The only processing is
// separating the Bismillah that Tanzil prefixes to verse 1 of every surah
// other than Al-Fatiha and At-Tawbah; each removal is verified character for
// character. The build aborts on any count or consistency mismatch.
import 'dart:convert';
import 'dart:io';

import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:xml/xml.dart';

import 'tajweed_alignment.dart';

const schemaVersion = 1;
const verseTotal = 6236;

const tanzilTexts = {
  'uthmani': 'marks=true&sajdah=true&rub=true&tatweel=true&quranType=uthmani',
  'simple': 'marks=true&sajdah=true&rub=true&tatweel=true&quranType=simple',
  'simple-clean': 'quranType=simple-clean',
};
const tanzilMetadataUrl = 'https://tanzil.net/res/text/metadata/quran-data.xml';

// cpfair/quran-tajweed (CC BY 4.0): annotations + the Tanzil text they index.
const tajweedJsonUrl =
    'https://raw.githubusercontent.com/cpfair/quran-tajweed/master/output/tajweed.hafs.uthmani-pause-sajdah.json';
const tajweedTextUrl = 'https://github.com/cpfair/quran-tajweed/files/7281388/quran-uthmani.txt';

/// language code -> QuranEnc translation key
const translations = {'en': 'english_saheeh', 'ta': 'tamil_omar'};

final cacheDir = Directory('build/quran_sources');

Future<void> main(List<String> args) async {
  final refresh = args.contains('--refresh');
  cacheDir.createSync(recursive: true);
  final client = HttpClient();

  try {
    // ---------------------------------------------------------------- fetch
    final texts = <String, Map<(int, int), String>>{};
    String? tanzilNotice;
    String? tanzilVersion;
    for (final MapEntry(key: type, value: query) in tanzilTexts.entries) {
      final file = await _cached(
        client,
        'tanzil-$type.txt',
        'https://tanzil.net/pub/download/index.php?$query&outType=txt-2&agree=true',
        refresh,
      );
      final lines = file.readAsLinesSync();
      if (type == 'uthmani') {
        tanzilNotice = lines.where((l) => l.startsWith('#')).join('\n');
        tanzilVersion = RegExp(r'Version ([\d.]+)').firstMatch(tanzilNotice)?.group(1);
      }
      texts[type] = {
        for (final l in lines.where((l) => l.isNotEmpty && !l.startsWith('#')))
          if (l.split('|') case [final s, final a, ...final rest])
            (int.parse(s), int.parse(a)): rest.join('|'),
      };
      _check(texts[type]!.length == verseTotal, '$type has ${texts[type]!.length} verses');
    }
    _check(tanzilNotice!.contains('CHANGING IT IS NOT ALLOWED'), 'Tanzil notice missing');

    final metaFile = await _cached(client, 'quran-data.xml', tanzilMetadataUrl, refresh);
    final meta = XmlDocument.parse(metaFile.readAsStringSync());

    final translationFiles = <String, File>{};
    final translationMeta = <String, Map<String, dynamic>>{};
    for (final MapEntry(key: lang, value: key) in translations.entries) {
      final list = jsonDecode(await _get(client, 'https://quranenc.com/api/v1/translations/list/$lang'));
      final info = (list['translations'] as List).cast<Map<String, dynamic>>().firstWhere((t) => t['key'] == key);
      translationMeta[lang] = info;
      translationFiles[lang] = await _cached(
        client,
        '$key-${info['version']}.sqlite',
        info['database_uncompressed_url'] as String,
        refresh,
      );
    }

    // ---------------------------------------------------------- metadata
    List<XmlElement> elements(String name) => meta.findAllElements(name).toList();
    int attr(XmlElement e, String n) => int.parse(e.getAttribute(n)!);

    final suras = elements('sura');
    _check(suras.length == 114, 'expected 114 surahs');
    final verseCounts = {for (final s in suras) attr(s, 'index'): attr(s, 'ayas')};
    _check(verseCounts.values.fold(0, (a, b) => a + b) == verseTotal, 'surah verse counts');

    // Global verse id (1..6236) in mushaf order.
    final ids = <(int, int), int>{};
    var id = 0;
    for (var s = 1; s <= 114; s++) {
      for (var a = 1; a <= verseCounts[s]!; a++) {
        ids[(s, a)] = ++id;
      }
    }

    List<int> starts(String name, int expected) {
      final list = [for (final e in elements(name)) ids[(attr(e, 'sura'), attr(e, 'aya'))]!];
      _check(list.length == expected, '$name: ${list.length} != $expected');
      _check(list.first == 1, '$name must start at 1:1');
      for (var i = 1; i < list.length; i++) {
        _check(list[i] > list[i - 1], '$name not ascending at ${i + 1}');
      }
      return list;
    }

    final juzStarts = starts('juz', 30);
    final quarterStarts = starts('quarter', 240);
    final manzilStarts = starts('manzil', 7);
    final rukuStarts = starts('ruku', 556);
    final pageStarts = starts('page', 604);
    final sajdahs = {
      for (final e in elements('sajda')) ids[(attr(e, 'sura'), attr(e, 'aya'))]!: e.getAttribute('type')!,
    };
    _check(sajdahs.length == 15, 'expected 15 sajdahs');

    int indexFor(List<int> starts, int verseId) {
      var lo = 0, hi = starts.length - 1;
      while (lo < hi) {
        final mid = (lo + hi + 1) >> 1;
        if (starts[mid] <= verseId) {
          lo = mid;
        } else {
          hi = mid - 1;
        }
      }
      return lo + 1;
    }

    // ---------------------------------------------------------- tajweed
    final fullUthmani = Map.of(texts['uthmani']!);
    final tajweedOldText = {
      for (final l in (await _cached(client, 'cpfair-quran-uthmani-2017.txt', tajweedTextUrl, refresh))
          .readAsLinesSync()
          .where((l) => l.isNotEmpty && !l.startsWith('#')))
        if (l.split('|') case [final s, final a, ...final rest]) (int.parse(s), int.parse(a)): rest.join('|'),
    };
    final tajweedJson = jsonDecode(
      (await _cached(client, 'cpfair-tajweed.json', tajweedJsonUrl, refresh)).readAsStringSync(),
    ) as List;
    // (surah, ayah) -> [(start, end, rule)] in the *full* current line.
    final tajweed = <(int, int), List<(int, int, String)>>{};
    var skippedVerses = 0, droppedAnnotations = 0;
    for (final entry in tajweedJson.cast<Map<String, dynamic>>()) {
      final key = (entry['surah'] as int, entry['ayah'] as int);
      final map = alignOffsets(tajweedOldText[key]!, fullUthmani[key]!);
      if (map == null) {
        skippedVerses++;
        continue;
      }
      final spans = <(int, int, String)>[];
      for (final a in (entry['annotations'] as List).cast<Map<String, dynamic>>()) {
        final rule = a['rule'] as String;
        final start = a['start'] as int, end = a['end'] as int;
        if (!tajweedRules.contains(rule) || end <= start || map[start] < 0 || map[end - 1] < 0) {
          droppedAnnotations++;
          continue;
        }
        spans.add((map[start], map[end - 1] + 1, rule));
      }
      tajweed[key] = spans;
    }
    stdout.writeln('Tajweed: ${tajweed.length} verses aligned, $skippedVerses skipped, '
        '$droppedAnnotations annotations dropped');
    _check(skippedVerses <= verseTotal ~/ 100, 'too many tajweed verses failed to align');

    // ------------------------------------------------------- bismillah
    // Tanzil prefixes the Bismillah to verse 1 of surahs 2–114 except 9.
    // In a few surahs (e.g. 95, 97) the Uthmani prefix carries an extra
    // shadda reflecting continuous recitation from the previous surah, so the
    // prefix is matched by its four words and verified letter for letter
    // (diacritics ignored). The app shows the Bismillah header from 1:1.
    for (final type in texts.keys) {
      final bismillah = texts[type]![(1, 1)]!;
      final wordCount = bismillah.split(' ').length;
      for (var s = 2; s <= 114; s++) {
        if (s == 9) continue;
        final words = texts[type]![(s, 1)]!.split(' ');
        final prefix = words.take(wordCount).join(' ');
        _check(
          ArabicNormalizer.normalize(prefix) == ArabicNormalizer.normalize(bismillah),
          '$type $s:1 lacks the expected Bismillah prefix',
        );
        if (prefix != bismillah) stdout.writeln('  note: $type $s:1 Bismillah prefix variant: $prefix');
        _check(words.length > wordCount, '$type $s:1 has no text after the Bismillah');
        texts[type]![(s, 1)] = words.skip(wordCount).join(' ');
      }
    }

    // ---------------------------------------------------------- write db
    final out = File('assets/db/quran.db');
    out.parent.createSync(recursive: true);
    if (out.existsSync()) out.deleteSync();
    final db = sqlite3.open(out.path);
    db.execute('PRAGMA journal_mode = OFF; PRAGMA user_version = $schemaVersion;');
    db.execute('''
      CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL) WITHOUT ROWID;
      CREATE TABLE surahs (
        number INTEGER PRIMARY KEY,
        name_arabic TEXT NOT NULL,
        name_transliterated TEXT NOT NULL,
        name_english TEXT NOT NULL,
        revelation_type TEXT NOT NULL,
        revelation_order INTEGER NOT NULL,
        verse_count INTEGER NOT NULL,
        ruku_count INTEGER NOT NULL,
        first_verse_id INTEGER NOT NULL,
        bismillah INTEGER NOT NULL
      );
      CREATE TABLE verses (
        id INTEGER PRIMARY KEY,
        surah INTEGER NOT NULL,
        ayah INTEGER NOT NULL,
        text_uthmani TEXT NOT NULL,
        text_simple TEXT NOT NULL,
        text_search TEXT NOT NULL,
        juz INTEGER NOT NULL,
        hizb_quarter INTEGER NOT NULL,
        manzil INTEGER NOT NULL,
        ruku INTEGER NOT NULL,
        page INTEGER NOT NULL,
        sajdah TEXT,
        UNIQUE (surah, ayah)
      );
      CREATE INDEX verses_page ON verses(page);
      CREATE INDEX verses_juz ON verses(juz);
      CREATE TABLE divisions (
        kind TEXT NOT NULL,           -- juz | quarter | manzil | ruku | page
        number INTEGER NOT NULL,
        first_verse_id INTEGER NOT NULL,
        PRIMARY KEY (kind, number)
      ) WITHOUT ROWID;
      CREATE TABLE translation_sources (
        language TEXT PRIMARY KEY,
        key TEXT NOT NULL,
        title TEXT NOT NULL,
        translator TEXT NOT NULL,
        version TEXT NOT NULL,
        source TEXT NOT NULL,
        url TEXT NOT NULL
      ) WITHOUT ROWID;
    ''');

    db.execute('BEGIN');
    final insertSurah = db.prepare('INSERT INTO surahs VALUES (?,?,?,?,?,?,?,?,?,?)');
    for (final s in suras) {
      final n = attr(s, 'index');
      insertSurah.execute([
        n,
        s.getAttribute('name'),
        s.getAttribute('tname'),
        s.getAttribute('ename'),
        s.getAttribute('type'),
        attr(s, 'order'),
        attr(s, 'ayas'),
        attr(s, 'rukus'),
        ids[(n, 1)],
        // Bismillah is shown as a header for every surah except Al-Fatiha
        // (where it is verse 1) and At-Tawbah (which has none).
        (n == 1 || n == 9) ? 0 : 1,
      ]);
    }
    insertSurah.close();

    final insertVerse = db.prepare('INSERT INTO verses VALUES (?,?,?,?,?,?,?,?,?,?,?,?)');
    for (final MapEntry(key: (s, a), value: vid) in ids.entries) {
      insertVerse.execute([
        vid,
        s,
        a,
        texts['uthmani']![(s, a)],
        texts['simple']![(s, a)],
        ArabicNormalizer.normalize(texts['simple-clean']![(s, a)]!),
        indexFor(juzStarts, vid),
        indexFor(quarterStarts, vid),
        indexFor(manzilStarts, vid),
        indexFor(rukuStarts, vid),
        indexFor(pageStarts, vid),
        sajdahs[vid],
      ]);
    }
    insertVerse.close();

    final insertDivision = db.prepare('INSERT INTO divisions VALUES (?,?,?)');
    for (final (kind, list) in [
      ('juz', juzStarts),
      ('quarter', quarterStarts),
      ('manzil', manzilStarts),
      ('ruku', rukuStarts),
      ('page', pageStarts),
    ]) {
      for (final (i, start) in list.indexed) {
        insertDivision.execute([kind, i + 1, start]);
      }
    }
    insertDivision.close();

    // ---------------------------------------------------- translations
    for (final MapEntry(key: lang, value: file) in translationFiles.entries) {
      final src = sqlite3.open(file.path, mode: OpenMode.readOnly);
      final rows = src.select('SELECT sura, aya, translation, footnotes FROM translations');
      _check(rows.length == verseTotal, '$lang translation has ${rows.length} rows');
      db.execute('''
        CREATE TABLE translation_$lang (
          verse_id INTEGER PRIMARY KEY,
          text TEXT NOT NULL,
          footnotes TEXT
        );
      ''');
      final ins = db.prepare('INSERT INTO translation_$lang VALUES (?,?,?)');
      for (final r in rows) {
        final vid = ids[(r['sura'] as int, r['aya'] as int)];
        _check(vid != null, '$lang has unknown verse ${r['sura']}:${r['aya']}');
        final notes = (r['footnotes'] as String?)?.trim();
        var text = (r['translation'] as String).trim();
        // Some QuranEnc exports prefix each verse with its number, e.g.
        // "(255) Allāh – there is no deity…". The app shows verse numbers
        // itself, so a prefix is removed only when it equals the verse number.
        final prefix = RegExp(r'^\((\d+)\)\s+').firstMatch(text);
        if (prefix != null) {
          _check(int.parse(prefix.group(1)!) == r['aya'], '$lang ${r['sura']}:${r['aya']} has mismatched number prefix');
          text = text.substring(prefix.end);
        }
        ins.execute([vid, text, notes == null || notes.isEmpty ? null : notes]);
      }
      ins.close();
      src.close();
      final m = translationMeta[lang]!;
      db.execute('INSERT INTO translation_sources VALUES (?,?,?,?,?,?,?)', [
        lang,
        translations[lang],
        m['title'],
        m['description'],
        m['version'],
        'QuranEnc.com',
        'https://quranenc.com/en/browse/${translations[lang]}',
      ]);
    }

    // ---------------------------------------------------- tajweed rows
    db.execute('''
      CREATE TABLE tajweed (
        verse_id INTEGER NOT NULL,
        start INTEGER NOT NULL,     -- UTF-16 offset into verses.text_uthmani
        "end" INTEGER NOT NULL,
        rule TEXT NOT NULL
      );
    ''');
    final insTajweed = db.prepare('INSERT INTO tajweed VALUES (?,?,?,?)');
    var tajweedRows = 0;
    for (final MapEntry(key: key, value: spans) in tajweed.entries) {
      // Verse 1 lost its Bismillah prefix above; shift offsets accordingly.
      final full = fullUthmani[key]!;
      final stored = texts['uthmani']![key]!;
      final shift = full.length - stored.length;
      _check(full.substring(shift) == stored, 'tajweed shift mismatch at $key');
      for (final (start, end, rule) in spans) {
        if (start < shift) continue; // annotation on the removed Bismillah
        insTajweed.execute([ids[key], start - shift, end - shift, rule]);
        tajweedRows++;
      }
    }
    insTajweed.close();
    db.execute('CREATE INDEX tajweed_verse ON tajweed(verse_id)');

    // ------------------------------------------------------------- FTS
    // Tamil vowel signs, virama and anusvara must count as part of a word,
    // otherwise unicode61 would split Tamil words at every vowel sign.
    final tamilMarks = [
      for (var c = 0x0B82; c <= 0x0B83; c++) c,
      for (var c = 0x0BBE; c <= 0x0BCD; c++) c,
      0x0BD7,
    ].map(String.fromCharCode).join();

    db.execute('''
      CREATE VIRTUAL TABLE fts_ar USING fts5(
        text_search, content='verses', content_rowid='id', tokenize='unicode61');
      INSERT INTO fts_ar(rowid, text_search) SELECT id, text_search FROM verses;
      CREATE VIRTUAL TABLE fts_en USING fts5(
        text, content='translation_en', content_rowid='verse_id',
        tokenize='porter unicode61 remove_diacritics 2');
      INSERT INTO fts_en(rowid, text) SELECT verse_id, text FROM translation_en;
      CREATE VIRTUAL TABLE fts_ta USING fts5(
        text, content='translation_ta', content_rowid='verse_id',
        tokenize="unicode61 tokenchars '$tamilMarks'");
      INSERT INTO fts_ta(rowid, text) SELECT verse_id, text FROM translation_ta;
    ''');
    for (final t in ['fts_ar', 'fts_en', 'fts_ta']) {
      db.execute("INSERT INTO $t($t) VALUES('optimize')");
    }

    // ------------------------------------------------------------ meta
    final now = DateTime.now().toUtc();
    final contentVersion =
        '${now.year}${_pad(now.month)}${_pad(now.day)}${_pad(now.hour)}${_pad(now.minute)}';
    final insMeta = db.prepare('INSERT INTO meta VALUES (?,?)');
    for (final e in {
      'schema_version': '$schemaVersion',
      'content_version': contentVersion,
      'arabic_source': 'Tanzil Project',
      'arabic_edition': 'Uthmani $tanzilVersion; Simple; Simple-Clean (search)',
      'arabic_license': 'Creative Commons Attribution 3.0 – verbatim copies only',
      'arabic_url': 'https://tanzil.net',
      'arabic_notice': tanzilNotice,
      'metadata_source': 'Tanzil Project quran-data.xml (CC BY)',
      'tajweed_source': 'cpfair/quran-tajweed – computed annotations (CC BY 4.0), '
          'aligned to Tanzil Uthmani $tanzilVersion',
      'tajweed_url': 'https://github.com/cpfair/quran-tajweed',
      'built_at': now.toIso8601String(),
    }.entries) {
      insMeta.execute([e.key, e.value]);
    }
    insMeta.close();
    db.execute('COMMIT');

    // ------------------------------------------------------ self-check
    int one(String sql) => db.select(sql).first.values.first as int;
    _check(one('SELECT count(*) FROM verses') == verseTotal, 'verse count');
    _check(one("SELECT count(*) FROM verses WHERE text_uthmani = ''") == 0, 'empty verses');
    for (final lang in translations.keys) {
      _check(one('SELECT count(*) FROM translation_$lang') == verseTotal, '$lang count');
    }
    _check(one('SELECT max(page) FROM verses') == 604, 'pages');
    _check(one('SELECT count(*) FROM tajweed') == tajweedRows && tajweedRows > 50000, 'tajweed rows');
    _check(
      one('SELECT count(*) FROM tajweed t JOIN verses v ON v.id = t.verse_id '
              'WHERE t.start < 0 OR t."end" > length(v.text_uthmani) OR t."end" <= t.start') ==
          0,
      'tajweed offsets out of range',
    );
    _check(one("SELECT count(*) FROM fts_ar WHERE fts_ar MATCH 'الرحمن'") >= 45, 'arabic fts');
    _check(one("SELECT count(*) FROM fts_en WHERE fts_en MATCH 'mercy'") > 50, 'english fts');
    _check(one("SELECT count(*) FROM fts_ta WHERE fts_ta MATCH 'அல்லாஹ்'") > 1000, 'tamil fts');

    db.execute('VACUUM');
    db.close();

    File('assets/db/quran_db.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': schemaVersion,
      'contentVersion': contentVersion,
      'bytes': out.lengthSync(),
    }));
    stdout.writeln('Built ${out.path} (${(out.lengthSync() / 1024 / 1024).toStringAsFixed(1)} MB), '
        'content version $contentVersion');
  } finally {
    client.close();
  }
}

void _check(bool ok, String message) {
  if (!ok) throw StateError('Quran DB build failed: $message');
}

String _pad(int n) => n.toString().padLeft(2, '0');

Future<File> _cached(HttpClient client, String name, String url, bool refresh) async {
  final file = File('${cacheDir.path}/$name');
  if (refresh || !file.existsSync()) {
    stdout.writeln('Downloading $name…');
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
    await response.pipe(file.openWrite());
  }
  return file;
}

Future<String> _get(HttpClient client, String url) async {
  final request = await client.getUrl(Uri.parse(url));
  final response = await request.close();
  if (response.statusCode != 200) throw HttpException('HTTP ${response.statusCode}', uri: Uri.parse(url));
  return utf8.decodeStream(response);
}
