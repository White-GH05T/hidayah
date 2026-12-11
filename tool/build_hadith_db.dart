// Builds the read-only Hadith database shipped with the app.
//
// Usage (from the project root):
//   dart run tool/build_hadith_db.dart [--refresh]
//
// Output:
//   build/hadith/hadith.db      – SQLite (FTS5) database (used by tests)
//   assets/db/hadith.db.gz      – the same, gzip-compressed for shipping; the
//                                 app unpacks it on first use of the module
//   assets/db/hadith_db.json    – manifest (content version, size, SHA-256)
//
// Source: fawazahmed0/hadith-api (The Unlicense), pinned to one commit so a
// rebuild always produces the same texts. Editions used:
//   Sahih al-Bukhari – ara-bukhari, eng-bukhari (Muhsin Khan), tam-bukhari
//   Sahih Muslim     – ara-muslim,  eng-muslim (Abdul Hamid Siddiqui), tam-muslim
// The Tamil editions do not name a translator.
//
// Texts are stored as delivered. The only change is removing the trailing
// "அத்தியாயம் :" ("Chapter :") label that every Tamil text carries from the
// web page it was collected from. Numbering, book and in-book references are
// kept exactly; the build aborts if the Arabic, English and Tamil editions
// disagree on any of them.
import 'dart:convert';
import 'dart:io';

import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

const schemaVersion = 1;
const sourceCommit = 'df57907be35291c91ad6a6691180e22ca9920784';
const sourceRepo = 'https://github.com/fawazahmed0/hadith-api';

class Collection {
  const Collection(this.id, this.nameEn, this.nameAr, this.nameTa, this.expected, this.translatorEn);
  final String id, nameEn, nameAr, nameTa;
  final int expected;
  final String translatorEn;
}

const collections = [
  Collection('bukhari', 'Sahih al-Bukhari', 'صحيح البخاري', 'ஸஹீஹுல் புகாரி', 7589, 'Muhammad Muhsin Khan'),
  Collection('muslim', 'Sahih Muslim', 'صحيح مسلم', 'ஸஹீஹ் முஸ்லிம்', 7563, 'Abdul Hamid Siddiqui'),
];

final cacheDir = Directory('build/hadith_sources');
final _tamilChapterLabel = RegExp(r'\s*அத்தியாயம்\s*:(\)?)\s*$');

Future<void> main(List<String> args) async {
  final refresh = args.contains('--refresh');
  cacheDir.createSync(recursive: true);
  final client = HttpClient();
  Directory('build/hadith').createSync(recursive: true);
  final out = File('build/hadith/hadith.db');
  if (out.existsSync()) out.deleteSync();
  final db = sqlite3.open(out.path);

  try {
    db.execute('''
      PRAGMA page_size = 4096;
      CREATE TABLE meta (key TEXT PRIMARY KEY, value TEXT NOT NULL);
      CREATE TABLE collections (
        id TEXT PRIMARY KEY, ord INTEGER NOT NULL,
        name_en TEXT NOT NULL, name_ar TEXT NOT NULL, name_ta TEXT NOT NULL,
        hadith_count INTEGER NOT NULL,
        translator_en TEXT NOT NULL, translator_ta TEXT,
        edition_ar TEXT NOT NULL, edition_en TEXT NOT NULL, edition_ta TEXT NOT NULL,
        numbering TEXT NOT NULL);
      CREATE TABLE books (
        collection TEXT NOT NULL, number INTEGER NOT NULL, name_en TEXT NOT NULL,
        first_id INTEGER NOT NULL, last_id INTEGER NOT NULL, hadith_count INTEGER NOT NULL,
        PRIMARY KEY (collection, number)) WITHOUT ROWID;
      CREATE TABLE hadiths (
        id INTEGER PRIMARY KEY,
        collection TEXT NOT NULL,
        number TEXT,                   -- primary reference as cited; NULL when
                                       -- the source gives the entry none
        edition_number TEXT NOT NULL,  -- the edition's running number
        book INTEGER NOT NULL,         -- for unreferenced entries: the book
                                       -- they sit in, by the edition's order
        in_book INTEGER,               -- NULL when the source gives none
        text_ar TEXT NOT NULL,
        text_en TEXT NOT NULL,
        text_ta TEXT NOT NULL);
      CREATE INDEX hadiths_book ON hadiths(collection, book, id);
      CREATE UNIQUE INDEX hadiths_number ON hadiths(collection, number);
    ''');

    final checksums = <String, String>{};
    final blank = <String>[];
    final insBook = db.prepare('INSERT INTO books VALUES (?,?,?,?,?,?)');
    final insHadith = db.prepare('INSERT INTO hadiths VALUES (?,?,?,?,?,?,?,?,?)');
    final insColl = db.prepare('INSERT INTO collections VALUES (?,?,?,?,?,?,?,?,?,?,?,?)');
    var nextId = 1;
    db.execute('BEGIN');

    for (final (ord, c) in collections.indexed) {
      final editions = <String, Map<String, dynamic>>{};
      for (final lang in ['ara', 'eng', 'tam']) {
        final name = '$lang-${c.id}';
        final file = await _cached(
          client,
          '$name.min.json',
          'https://raw.githubusercontent.com/fawazahmed0/hadith-api/$sourceCommit/editions/$name.min.json',
          refresh,
        );
        final bytes = file.readAsBytesSync();
        checksums[name] = sha256.convert(bytes).toString();
        editions[lang] = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      }
      List<dynamic> hs(String l) => editions[l]!['hadiths'] as List<dynamic>;
      final ara = hs('ara'), eng = hs('eng'), tam = hs('tam');
      _check(ara.length == c.expected && eng.length == c.expected && tam.length == c.expected,
          '${c.id}: edition sizes ${ara.length}/${eng.length}/${tam.length}, expected ${c.expected}');

      final sections = (editions['ara']!['metadata'] as Map)['sections'] as Map<String, dynamic>;
      for (final l in ['eng', 'tam']) {
        _check(jsonEncode((editions[l]!['metadata'] as Map)['sections']) == jsonEncode(sections),
            '${c.id}: $l book list differs');
      }

      final numbers = <String>{};
      final bookRanges = <int, List<int>>{};
      var tamilPresent = 0, unreferenced = 0;
      var lastBook = 0;
      for (var i = 0; i < ara.length; i++) {
        final a = ara[i] as Map, e = eng[i] as Map, t = tam[i] as Map;
        for (final key in ['hadithnumber', 'arabicnumber', 'reference']) {
          _check(jsonEncode(a[key]) == jsonEncode(e[key]) && jsonEncode(a[key]) == jsonEncode(t[key]),
              '${c.id} #${a['hadithnumber']}: $key differs between editions');
        }
        final ref = a['reference'] as Map;
        var book = ref['book'] as int;
        final inBook = ref['hadith'] as int;
        final editionNumber = _num(a['hadithnumber'] as num);
        final textAr = (a['text'] as String).trim(), textEn = (e['text'] as String).trim();
        final textTa = (t['text'] as String).trim().replaceFirst(_tamilChapterLabel, r'$1').trim();

        if (textAr.isEmpty && textEn.isEmpty && textTa.isEmpty) {
          // Nothing to show in any language; recorded in meta, not listed.
          blank.add('${c.id}:$editionNumber');
          continue;
        }
        String? number;
        if (book == 0 && inBook == 0) {
          // The source gives this entry no book or in-book reference. It is
          // listed where the edition places it: under the book of the
          // nearest referenced entry before it. The reader states that the
          // source gives no book reference. Bukhari entries keep their
          // standard number; Muslim entries have no Abd al-Baqi number and
          // are cited by the edition's running number.
          _check(lastBook > 0 || c.id == 'muslim', '${c.id} #$editionNumber: unreferenced before any book');
          book = lastBook;
          unreferenced++;
          if (c.id == 'bukhari') number = editionNumber;
        } else {
          _check(inBook > 0, '${c.id} #$editionNumber: in-book number 0 in book $book');
          number = c.id == 'muslim' ? _muslimNumber(a['arabicnumber'], book, inBook) : editionNumber;
        }
        if (number != null) _check(numbers.add(number), '${c.id}: duplicate reference $number');
        if (inBook > 0) lastBook = book;
        if (textTa.isNotEmpty) tamilPresent++;
        final id = nextId++;
        insHadith.execute([
          id,
          c.id,
          number,
          editionNumber,
          book,
          inBook == 0 ? null : inBook,
          textAr,
          textEn,
          textTa,
        ]);
        (bookRanges[book] ??= []).add(id);
      }

      for (final MapEntry(:key, :value) in sections.entries) {
        final n = int.parse(key);
        final ids = bookRanges[n];
        if (ids == null) {
          _check((value as String).isEmpty, '${c.id}: book $n "$value" has no hadiths');
          continue;
        }
        insBook.execute([c.id, n, value, ids.first, ids.last, ids.length]);
      }
      insColl.execute([
        c.id,
        ord,
        c.nameEn,
        c.nameAr,
        c.nameTa,
        bookRanges.values.fold<int>(0, (n, l) => n + l.length),
        c.translatorEn,
        null,
        'ara-${c.id}',
        'eng-${c.id}',
        'tam-${c.id}',
        c.id == 'muslim' ? 'fuad_abd_al_baqi' : 'standard',
      ]);
      final kept = bookRanges.values.fold<int>(0, (n, l) => n + l.length);
      stdout.writeln('${c.nameEn}: $kept of ${ara.length} entries, ${bookRanges.length} books, '
          'Tamil for $tamilPresent, $unreferenced without an in-book reference');
    }
    insBook.close();
    insHadith.close();
    insColl.close();

    // ------------------------------------------------------------- search
    final tamilMarks = [
      for (var c = 0x0B82; c <= 0x0B83; c++) c,
      for (var c = 0x0BBE; c <= 0x0BCD; c++) c,
      0x0BD7,
    ].map(String.fromCharCode).join();
    db.execute('''
      CREATE VIRTUAL TABLE hfts_ar USING fts5(text, content='', tokenize='unicode61');
      CREATE VIRTUAL TABLE hfts_en USING fts5(
        text_en, content='hadiths', content_rowid='id', tokenize='porter unicode61 remove_diacritics 2');
      INSERT INTO hfts_en(rowid, text_en) SELECT id, text_en FROM hadiths;
      CREATE VIRTUAL TABLE hfts_ta USING fts5(
        text_ta, content='hadiths', content_rowid='id', tokenize="unicode61 tokenchars '$tamilMarks'");
      INSERT INTO hfts_ta(rowid, text_ta) SELECT id, text_ta FROM hadiths;
    ''');
    final insAr = db.prepare('INSERT INTO hfts_ar(rowid, text) VALUES (?, ?)');
    for (final r in db.select('SELECT id, text_ar FROM hadiths')) {
      insAr.execute([r['id'], ArabicNormalizer.normalize(r['text_ar'] as String)]);
    }
    insAr.close();
    for (final t in ['hfts_ar', 'hfts_en', 'hfts_ta']) {
      db.execute("INSERT INTO $t($t) VALUES('optimize')");
    }

    // --------------------------------------------------------------- meta
    final now = DateTime.now().toUtc();
    final contentVersion = '${now.year}${_pad(now.month)}${_pad(now.day)}${_pad(now.hour)}${_pad(now.minute)}';
    final insMeta = db.prepare('INSERT INTO meta VALUES (?,?)');
    for (final e in {
      'schema_version': '$schemaVersion',
      'content_version': contentVersion,
      'source': 'fawazahmed0/hadith-api',
      'source_url': sourceRepo,
      'source_commit': sourceCommit,
      'source_license': 'The Unlicense (compilation). Translations remain the work of their translators.',
      'checksums': jsonEncode(checksums),
      'blank_in_source': blank.join(' '),
      'built_at': now.toIso8601String(),
    }.entries) {
      insMeta.execute([e.key, e.value]);
    }
    insMeta.close();
    db.execute('COMMIT');

    // --------------------------------------------------------- self-check
    int one(String sql) => db.select(sql).first.values.first as int;
    _check(one("SELECT count(*) FROM hadiths WHERE collection='bukhari'") > 7500, 'bukhari count');
    _check(one("SELECT count(*) FROM hadiths WHERE collection='muslim'") > 7200, 'muslim count');
    _check(one("SELECT count(*) FROM hadiths WHERE number IS NULL AND collection <> 'muslim'") == 0, 'unnumbered');
    _check(one("SELECT count(*) FROM hadiths WHERE text_ar = '' AND text_en = '' AND text_ta = ''") == 0, 'blank rows');
    _check(one("SELECT count(*) FROM hadiths WHERE text_ar = '' AND text_en <> ''") == 0, 'english without arabic');
    _check(one("SELECT count(*) FROM hadiths WHERE text_ta LIKE '%அத்தியாயம் :'") == 0, 'tamil label left');
    _check(one("SELECT count(*) FROM hadiths WHERE collection='bukhari' AND number='1' AND text_en LIKE '%intentions%'") == 1,
        'bukhari 1');
    _check(one("SELECT count(*) FROM hadiths WHERE collection='muslim' AND number='8a' AND book = 1 AND in_book = 1") == 1,
        'muslim 8a');
    _check(one("SELECT count(*) FROM hfts_ar WHERE hfts_ar MATCH 'بالنيات'") >= 1, 'arabic fts');
    _check(one("SELECT count(*) FROM hfts_en WHERE hfts_en MATCH 'prayer'") > 500, 'english fts');
    _check(one("SELECT count(*) FROM hfts_ta WHERE hfts_ta MATCH 'தொழுகை*'") > 300, 'tamil fts');

    db.execute('VACUUM');
    db.close();
    final raw = out.readAsBytesSync();
    final gz = File('assets/db/hadith.db.gz')..writeAsBytesSync(GZipCodec(level: 9).encode(raw));
    File('assets/db/hadith_db.json').writeAsStringSync(const JsonEncoder.withIndent('  ').convert({
      'schemaVersion': schemaVersion,
      'contentVersion': contentVersion,
      'bytes': raw.length,
      'sha256': sha256.convert(raw).toString(),
    }));
    stdout.writeln('Built ${out.path} (${(raw.length / 1024 / 1024).toStringAsFixed(1)} MB, '
        '${(gz.lengthSync() / 1024 / 1024).toStringAsFixed(1)} MB compressed), content version $contentVersion');
  } catch (_) {
    db.close();
    if (out.existsSync()) out.deleteSync();
    rethrow;
  } finally {
    client.close();
  }
}

/// 1 → "1", 402.2 → "402.2".
String _num(num n) => n == n.truncate() ? '${n.toInt()}' : '$n';

/// Sahih Muslim is cited by Muhammad Fuad Abd al-Baqi's numbering, where
/// several narrations under one number are lettered (8a, 8b, …). The source
/// writes these as 8.01, 8.02, … Hadiths of the Introduction have no Abd
/// al-Baqi number and are cited by their in-book position.
String _muslimNumber(Object? arabic, int book, int inBook) {
  if (arabic == null) {
    _check(book == 0, 'Muslim book $book hadith $inBook has no number');
    return 'Introduction $inBook';
  }
  final s = arabic is String ? arabic : _num(arabic as num);
  final m = RegExp(r'^(\d+)(?:\.(\d{2}))?$').firstMatch(s);
  _check(m != null, 'unexpected Muslim number "$s"');
  final sub = m!.group(2);
  if (sub == null) return m.group(1)!;
  final k = int.parse(sub);
  _check(k >= 1 && k <= 26, 'Muslim number "$s" out of letter range');
  return '${m.group(1)}${String.fromCharCode(0x60 + k)}';
}

String _pad(int n) => n.toString().padLeft(2, '0');

void _check(bool ok, String message) {
  if (!ok) throw StateError('Hadith DB build failed: $message');
}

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
