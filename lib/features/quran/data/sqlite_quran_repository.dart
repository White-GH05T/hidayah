import 'package:hidayah/core/services/sql.dart';

import '../../../core/utilities/arabic_normalizer.dart';
import '../domain/entities/quran_entities.dart';
import '../domain/entities/search_results.dart';
import '../domain/entities/tajweed.dart';
import '../domain/repositories/quran_repository.dart';

/// [QuranRepository] over the bundled read-only `quran.db`.
///
/// Queries are small and indexed (a whole surah is at most 286 rows), so they
/// run synchronously; surah metadata is cached in memory after first use.
class SqliteQuranRepository implements QuranRepository {
  SqliteQuranRepository(this._db);

  final Database _db;
  List<Surah>? _surahs;
  final _divisions = <DivisionKind, List<Division>>{};

  static const _languages = {'en', 'ta'};

  @override
  List<Surah> surahs() => _surahs ??= [
        for (final r in _db.select('SELECT * FROM surahs ORDER BY number'))
          Surah(
            number: r['number'] as int,
            nameArabic: r['name_arabic'] as String,
            nameTransliterated: r['name_transliterated'] as String,
            nameEnglish: r['name_english'] as String,
            revelationType:
                r['revelation_type'] == 'Medinan' ? RevelationType.medinan : RevelationType.meccan,
            revelationOrder: r['revelation_order'] as int,
            verseCount: r['verse_count'] as int,
            rukuCount: r['ruku_count'] as int,
            firstVerseId: r['first_verse_id'] as int,
            hasBismillahHeader: r['bismillah'] == 1,
          ),
      ];

  @override
  Surah surah(int number) {
    RangeError.checkValueInInterval(number, 1, 114, 'surah');
    return surahs()[number - 1];
  }

  @override
  int verseId(VerseRef ref) {
    final s = surah(ref.surah);
    RangeError.checkValueInInterval(ref.ayah, 1, s.verseCount, 'ayah');
    return s.firstVerseId + ref.ayah - 1;
  }

  List<Verse> _verses(String where, List<Object> args, Set<String> languages) {
    final langs = languages.where(_languages.contains).toList();
    final joins = [
      for (final l in langs) 'LEFT JOIN translation_$l t_$l ON t_$l.verse_id = v.id',
    ].join(' ');
    final cols = [
      for (final l in langs) 't_$l.text AS ${l}_text, t_$l.footnotes AS ${l}_notes',
    ];
    final rows = _db.select(
      'SELECT v.*${cols.isEmpty ? '' : ', ${cols.join(', ')}'} FROM verses v $joins WHERE $where ORDER BY v.id',
      args,
    );
    return [
      for (final r in rows)
        Verse(
          id: r['id'] as int,
          surah: r['surah'] as int,
          ayah: r['ayah'] as int,
          textUthmani: r['text_uthmani'] as String,
          textSimple: r['text_simple'] as String,
          juz: r['juz'] as int,
          hizbQuarter: r['hizb_quarter'] as int,
          manzil: r['manzil'] as int,
          ruku: r['ruku'] as int,
          page: r['page'] as int,
          sajdah: r['sajdah'] as String?,
          translations: {
            for (final l in langs)
              if (r['${l}_text'] case final String text)
                l: VerseTranslation(text: text, footnotes: r['${l}_notes'] as String?),
          },
        ),
    ];
  }

  @override
  List<Verse> versesOfSurah(int surah, {Set<String> languages = const {}}) =>
      _verses('v.surah = ?', [surah], languages);

  @override
  Verse verse(VerseRef ref, {Set<String> languages = const {}}) =>
      _verses('v.id = ?', [verseId(ref)], languages).single;

  @override
  List<Division> divisions(DivisionKind kind) => _divisions[kind] ??= [
        for (final r in _db.select(
          'SELECT d.number, v.surah, v.ayah FROM divisions d JOIN verses v ON v.id = d.first_verse_id '
          'WHERE d.kind = ? ORDER BY d.number',
          [kind.name],
        ))
          Division(kind: kind, number: r['number'] as int, start: VerseRef(r['surah'] as int, r['ayah'] as int)),
      ];

  // ------------------------------------------------------------------ search

  static final _refPattern = RegExp(r'^(\d{1,3})\s*[:.\s]\s*(\d{1,3})$');
  static final _numberPattern = RegExp(r'^\d{1,3}$');
  static final _juzPattern = RegExp(r'^(?:juz|juzz|para|ஜுஸ்உ|ஜுஸ்|جزء|الجزء)\s*(\d{1,2})$', caseSensitive: false);
  static final _pagePattern = RegExp(r'^(?:page|p|பக்கம்|صفحة|الصفحة)\s*(\d{1,3})$', caseSensitive: false);
  static final _latinFold = RegExp(r"[^a-z0-9]");
  static final _tamil = RegExp('[஀-௿]');

  /// "Al-Baqara" / "al baqarah" / "Baqara" -> "baqara"
  static String _foldName(String s) {
    var f = s.toLowerCase().replaceAll(_latinFold, '');
    for (final p in ['al', 'an', 'ar', 'as', 'at', 'ad', 'adh', 'az', 'ash', 'aal']) {
      if (f.startsWith(p) && f.length > p.length + 2) {
        f = f.substring(p.length);
        break;
      }
    }
    // Collapse doubled vowels and trailing 'h' used in alternate spellings.
    return f.replaceAll(RegExp(r'([aeiou])\1+'), r'$1').replaceAll(RegExp(r'h$'), '');
  }

  /// Turns user text into a safe FTS5 query: every token quoted, the last one
  /// matched as a prefix so results appear while typing.
  static String? _ftsQuery(String text) {
    final tokens = text
        .split(RegExp(r'[\s\p{P}]+', unicode: true))
        .where((t) => t.isNotEmpty)
        .map((t) => t.replaceAll('"', ''))
        .toList();
    if (tokens.isEmpty) return null;
    final quoted = [for (final t in tokens) '"$t"'];
    quoted[quoted.length - 1] = '${quoted.last}*';
    return quoted.join(' ');
  }

  static String? _joinOr(List<String?> parts) {
    final valid = parts.whereType<String>().toSet().toList();
    if (valid.isEmpty) return null;
    return valid.length == 1 ? valid.single : valid.map((p) => '($p)').join(' OR ');
  }

  @override
  SearchResults search(String rawQuery, {int limit = 60}) {
    final query = rawQuery.trim();
    if (query.isEmpty) return SearchResults(query: query);
    final shortcuts = <SearchShortcut>[];
    String nameOf(int s) => surah(s).nameTransliterated;

    if (_refPattern.firstMatch(query) case final m?) {
      final s = int.parse(m.group(1)!), a = int.parse(m.group(2)!);
      if (s >= 1 && s <= 114 && a >= 1 && a <= surah(s).verseCount) {
        shortcuts.add(VerseShortcut(VerseRef(s, a), nameOf(s)));
      }
    }
    if (_numberPattern.hasMatch(query)) {
      final n = int.parse(query);
      if (n >= 1 && n <= 114) shortcuts.add(SurahShortcut(surah(n)));
      if (n >= 1 && n <= 30) {
        final d = divisions(DivisionKind.juz)[n - 1];
        shortcuts.add(DivisionShortcut(d, nameOf(d.start.surah)));
      }
    }
    if (_juzPattern.firstMatch(query) case final m?) {
      final n = int.parse(m.group(1)!);
      if (n >= 1 && n <= 30) {
        final d = divisions(DivisionKind.juz)[n - 1];
        shortcuts.add(DivisionShortcut(d, nameOf(d.start.surah)));
      }
    }
    if (_pagePattern.firstMatch(query) case final m?) {
      final n = int.parse(m.group(1)!);
      if (n >= 1 && n <= 604) {
        final d = divisions(DivisionKind.page)[n - 1];
        shortcuts.add(DivisionShortcut(d, nameOf(d.start.surah)));
      }
    }

    // Surah names: Arabic, transliterated or English meaning.
    final isArabic = ArabicNormalizer.containsArabic(query);
    final folded = _foldName(query);
    final arabicQuery = isArabic ? ArabicNormalizer.normalize(query) : '';
    if (query.length >= 2 && !_numberPattern.hasMatch(query)) {
      for (final s in surahs()) {
        final match = isArabic
            ? ArabicNormalizer.normalize(s.nameArabic).contains(arabicQuery)
            : (folded.length >= 2 && _foldName(s.nameTransliterated).contains(folded)) ||
                s.nameEnglish.toLowerCase().contains(query.toLowerCase());
        if (match) shortcuts.add(SurahShortcut(s));
        if (shortcuts.length >= 8) break;
      }
    }

    // Full-text verse search.
    final hits = <VerseSearchHit>[];
    var hasMore = false;
    final (table, field) = isArabic
        ? ('fts_ar', SearchField.arabic)
        : _tamil.hasMatch(query)
            ? ('fts_ta', SearchField.tamil)
            : ('fts_en', SearchField.english);
    final fts = isArabic
        ? _joinOr([for (final v in ArabicNormalizer.searchVariants(query)) _ftsQuery(v)])
        : _ftsQuery(query);
    if (fts != null && !_numberPattern.hasMatch(query) && _refPattern.firstMatch(query) == null) {
      try {
        final rows = _db.select(
          "SELECT v.surah, v.ayah, v.text_uthmani, "
          "snippet($table, 0, '${VerseSearchHit.highlightStart}', '${VerseSearchHit.highlightEnd}', '…', 24) AS snip "
          'FROM $table JOIN verses v ON v.id = $table.rowid '
          'WHERE $table MATCH ? ORDER BY rank LIMIT ?',
          [fts, limit + 1],
        );
        for (final r in rows.take(limit)) {
          final s = r['surah'] as int;
          hits.add(VerseSearchHit(
            ref: VerseRef(s, r['ayah'] as int),
            surahName: nameOf(s),
            field: field,
            snippet: r['snip'] as String,
            arabic: r['text_uthmani'] as String,
          ));
        }
        hasMore = rows.length > limit;
      } on SqliteException {
        // Malformed query fragments simply yield no verse matches.
      }
    }
    return SearchResults(query: query, shortcuts: shortcuts, verses: hits, hasMoreVerses: hasMore);
  }

  @override
  Map<int, List<TajweedSpan>> tajweedForSurah(int surah) {
    final result = <int, List<TajweedSpan>>{};
    for (final r in _db.select(
      'SELECT v.ayah, t.start, t."end", t.rule FROM tajweed t JOIN verses v ON v.id = t.verse_id '
      'WHERE v.surah = ? ORDER BY v.ayah, t.start',
      [surah],
    )) {
      final rule = TajweedRule.fromKey(r['rule'] as String);
      if (rule == null) continue;
      (result[r['ayah'] as int] ??= []).add(TajweedSpan(r['start'] as int, r['end'] as int, rule));
    }
    return result;
  }

  @override
  QuranSourceInfo sources() {
    final meta = {for (final r in _db.select('SELECT key, value FROM meta')) r['key'] as String: r['value'] as String};
    return QuranSourceInfo(
      arabicSource: meta['arabic_source']!,
      arabicEdition: meta['arabic_edition']!,
      arabicLicense: meta['arabic_license']!,
      arabicUrl: meta['arabic_url']!,
      arabicNotice: meta['arabic_notice']!,
      contentVersion: meta['content_version']!,
      tajweedSource: meta['tajweed_source'],
      tajweedUrl: meta['tajweed_url'],
      translations: [
        for (final r in _db.select('SELECT * FROM translation_sources ORDER BY language'))
          TranslationSourceInfo(
            language: r['language'] as String,
            title: r['title'] as String,
            translator: r['translator'] as String,
            version: r['version'] as String,
            source: r['source'] as String,
            url: r['url'] as String,
          ),
      ],
    );
  }
}
