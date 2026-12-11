// Fetches the verified content used by the first-launch introduction.
//
// Usage (from the project root):
//   dart run tool/fetch_onboarding_content.dart
//
// Sources:
//   * Arabic text  – Tanzil Project, Uthmani v1.1 (CC BY 3.0, verbatim only)
//   * English      – QuranEnc.com `english_saheeh` (Saheeh International)
//   * Tamil        – QuranEnc.com `tamil_omar` (Sheikh Omar Sharif ibn Abdussalam)
//   * Recitation   – EveryAyah.com, Mishary Rashid Alafasy (128 kbps)
//
// No Quranic text is typed by hand: everything written to
// assets/data/onboarding/al_alaq_intro.json comes straight from these sources.
// The Arabic is never modified; the only processing is separating the
// Bismillah that Tanzil prefixes to the first verse of every surah except
// Al-Fatiha and At-Tawbah, and the script verifies that prefix exactly.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const _surah = 96;
const _verseCount = 5;

// The "Rabbi zidni ilma" dua is part of Surah Ta-Ha 20:114; the full verse is
// shown with it so the reader sees the dua in its Quranic context.
const _duaSurah = 20;
const _duaAyah = 114;

const _tanzilUrl =
    'https://tanzil.net/pub/download/index.php?marks=true&sajdah=true&rub=true'
    '&tatweel=true&quranType=uthmani&outType=txt-2&agree=true';

const _translations = {
  'en': 'english_saheeh',
  'ta': 'tamil_omar',
};

const _audioBase = 'https://everyayah.com/data/Alafasy_128kbps';

Future<void> main() async {
  final client = HttpClient();
  try {
    stdout.writeln('Downloading Tanzil Uthmani text…');
    final tanzil = await _getString(client, Uri.parse(_tanzilUrl));
    final lines = const LineSplitter().convert(tanzil);

    String verseText(int surah, int ayah) {
      final prefix = '$surah|$ayah|';
      final line = lines.firstWhere(
        (l) => l.startsWith(prefix),
        orElse: () => throw StateError('Missing $surah:$ayah in Tanzil text'),
      );
      return line.substring(prefix.length);
    }

    final notice = lines.where((l) => l.startsWith('#')).join('\n');
    if (!notice.contains('Tanzil Project')) {
      throw StateError('Tanzil copyright notice not found – aborting.');
    }
    final versionMatch = RegExp(r'Uthmani, Version ([\d.]+)').firstMatch(notice);

    final bismillah = verseText(1, 1);
    final arabic = <int, String>{};
    for (var ayah = 1; ayah <= _verseCount; ayah++) {
      var text = verseText(_surah, ayah);
      if (ayah == 1) {
        final prefix = '$bismillah ';
        if (!text.startsWith(prefix)) {
          throw StateError('Expected Bismillah prefix on $_surah:1');
        }
        text = text.substring(prefix.length);
      }
      arabic[ayah] = text;
    }

    final translationMeta = <String, Object>{};
    final translated = <String, Map<int, String>>{};
    final duaTranslations = <String, String>{};
    for (final entry in _translations.entries) {
      final lang = entry.key;
      final key = entry.value;
      stdout.writeln('Downloading $key…');
      final list = jsonDecode(await _getString(client,
          Uri.parse('https://quranenc.com/api/v1/translations/list/$lang')));
      final meta = (list['translations'] as List)
          .cast<Map<String, dynamic>>()
          .firstWhere((t) => t['key'] == key);
      final sura = jsonDecode(await _getString(client,
          Uri.parse('https://quranenc.com/api/v1/translation/sura/$key/$_surah')));
      final byAyah = <int, String>{};
      for (final row in (sura['result'] as List).cast<Map<String, dynamic>>()) {
        final ayah = int.parse('${row['aya']}');
        if (ayah <= _verseCount) byAyah[ayah] = (row['translation'] as String).trim();
      }
      final duaRow = jsonDecode(await _getString(client,
          Uri.parse('https://quranenc.com/api/v1/translation/aya/$key/$_duaSurah/$_duaAyah')));
      duaTranslations[lang] = (duaRow['result']['translation'] as String).trim();
      if (byAyah.length != _verseCount) {
        throw StateError('$key returned ${byAyah.length} verses');
      }
      translated[lang] = byAyah;
      translationMeta[lang] = {
        'key': key,
        'title': meta['title'],
        'translator': meta['description'],
        'version': meta['version'],
        'source': 'QuranEnc.com',
        'url': 'https://quranenc.com/en/browse/$key',
      };
    }

    final audioDir = Directory('assets/audio/onboarding')..createSync(recursive: true);
    Future<String> fetchAudio(int surah, int ayah) async {
      final name = '${_pad(surah)}${_pad(ayah)}.mp3';
      final file = File('${audioDir.path}/$name');
      stdout.writeln('Downloading recitation $name…');
      final bytes = await _getBytes(client, Uri.parse('$_audioBase/$name'));
      await file.writeAsBytes(bytes);
      return 'assets/audio/onboarding/$name';
    }

    final bismillahAudio = await fetchAudio(1, 1);
    final verses = <Map<String, Object>>[];
    for (var ayah = 1; ayah <= _verseCount; ayah++) {
      verses.add({
        'surah': _surah,
        'ayah': ayah,
        'arabic': arabic[ayah]!,
        'translations': {for (final l in translated.keys) l: translated[l]![ayah]!},
        'audio': await fetchAudio(_surah, ayah),
      });
    }

    final output = {
      'surah': {
        'number': _surah,
        'nameArabic': 'العلق',
        'nameTransliterated': 'Al-ʿAlaq',
        'nameEnglish': 'The Clinging Substance',
      },
      'bismillah': {'arabic': bismillah, 'audio': bismillahAudio},
      'verses': verses,
      'duaSourceVerse': {
        'surah': _duaSurah,
        'ayah': _duaAyah,
        'surahNameTransliterated': 'Ṭā-Hā',
        'arabic': verseText(_duaSurah, _duaAyah),
        'translations': duaTranslations,
      },
      'attribution': {
        'arabic': {
          'source': 'Tanzil Project',
          'edition': 'Uthmani ${versionMatch?.group(1) ?? ''}'.trim(),
          'license': 'Creative Commons Attribution 3.0 – verbatim copies only',
          'url': 'https://tanzil.net',
          'notice': notice,
        },
        'translations': translationMeta,
        'recitation': {
          'reciter': 'Mishary Rashid Alafasy',
          'source': 'EveryAyah.com',
          'url': 'https://everyayah.com',
        },
      },
      'retrievedAt': DateTime.now().toUtc().toIso8601String(),
    };

    final out = File('assets/data/onboarding/al_alaq_intro.json')
      ..createSync(recursive: true);
    await out.writeAsString(const JsonEncoder.withIndent('  ').convert(output));
    stdout.writeln('Wrote ${out.path}');
  } finally {
    client.close();
  }
}

String _pad(int n) => n.toString().padLeft(3, '0');

Future<List<int>> _getBytes(HttpClient client, Uri uri) async {
  final request = await client.getUrl(uri);
  final response = await request.close();
  if (response.statusCode != 200) {
    throw HttpException('HTTP ${response.statusCode}', uri: uri);
  }
  final builder = BytesBuilder(copy: false);
  await response.forEach(builder.add);
  return builder.takeBytes();
}

Future<String> _getString(HttpClient client, Uri uri) async =>
    utf8.decode(await _getBytes(client, uri));
