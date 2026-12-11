import 'package:hidayah/core/services/sql.dart';

import '../../../core/utilities/arabic_normalizer.dart';
import '../domain/hadith.dart';

/// Read-only access to the bundled Sahih al-Bukhari and Sahih Muslim
/// database (see `tool/build_hadith_db.dart`). Texts are returned exactly as
/// stored.
class HadithRepository {
  HadithRepository(this._db);

  final Database _db;
  List<HadithCollection>? _collections;
  List<int>? _dailyPool;

  static final _tamil = RegExp('[஀-௿]');

  Hadith _row(Row r) => Hadith(
        id: r['id'] as int,
        collection: r['collection'] as String,
        number: r['number'] as String?,
        editionNumber: r['edition_number'] as String,
        book: r['book'] as int,
        inBook: r['in_book'] as int?,
        textAr: r['text_ar'] as String,
        textEn: r['text_en'] as String,
        textTa: r['text_ta'] as String,
      );

  List<HadithCollection> collections() => _collections ??= [
        for (final r in _db.select(
          'SELECT c.*, (SELECT count(*) FROM books b WHERE b.collection = c.id) AS book_count '
          'FROM collections c ORDER BY ord',
        ))
          HadithCollection(
            id: r['id'] as String,
            nameEn: r['name_en'] as String,
            nameAr: r['name_ar'] as String,
            nameTa: r['name_ta'] as String,
            hadithCount: r['hadith_count'] as int,
            bookCount: r['book_count'] as int,
            translatorEn: r['translator_en'] as String,
            translatorTa: r['translator_ta'] as String?,
            numbering: r['numbering'] as String,
          ),
      ];

  HadithCollection? collection(String id) => collections().where((c) => c.id == id).firstOrNull;

  List<HadithBook> books(String collection) => [
        for (final r in _db.select(
          'SELECT number, name_en, hadith_count FROM books WHERE collection = ? ORDER BY number',
          [collection],
        ))
          HadithBook(
            collection: collection,
            number: r['number'] as int,
            nameEn: r['name_en'] as String,
            hadithCount: r['hadith_count'] as int,
          ),
      ];

  HadithBook? book(String collection, int number) =>
      books(collection).where((b) => b.number == number).firstOrNull;

  /// The hadith of a book in the edition's order.
  List<Hadith> hadithsInBook(String collection, int book) => [
        for (final r in _db.select('SELECT * FROM hadiths WHERE collection = ? AND book = ? ORDER BY id', [collection, book]))
          _row(r),
      ];

  Hadith? byId(int id) {
    final r = _db.select('SELECT * FROM hadiths WHERE id = ?', [id]);
    return r.isEmpty ? null : _row(r.first);
  }

  Hadith? byKey(String key) {
    final i = key.indexOf(':');
    if (i <= 0) return null;
    final r = _db.select(
      'SELECT * FROM hadiths WHERE collection = ? AND edition_number = ?',
      [key.substring(0, i), key.substring(i + 1)],
    );
    return r.isEmpty ? null : _row(r.first);
  }

  Hadith? byNumber(String collection, String number) {
    final r = _db.select('SELECT * FROM hadiths WHERE collection = ? AND number = ? COLLATE NOCASE', [collection, number]);
    return r.isEmpty ? null : _row(r.first);
  }

  /// A hadith for [date], the same for everyone on that day. Drawn from
  /// referenced hadith with Arabic and English text short enough for a card.
  Hadith daily(DateTime date) {
    final pool = _dailyPool ??= [
      for (final r in _db.select(
        "SELECT id FROM hadiths WHERE number IS NOT NULL AND number NOT LIKE 'Introduction%' "
        "AND text_ar <> '' AND length(text_en) BETWEEN 80 AND 420 ORDER BY id",
      ))
        r['id'] as int,
    ];
    final day = DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    // A fixed stride spreads consecutive days across the collections.
    return byId(pool[(day * 7919) % pool.length])!;
  }

  static final _refPattern = RegExp(r'^\s*(bukhari|bukhaari|muslim|புகாரி|முஸ்லிம்|البخاري|مسلم)?\s*[#:]?\s*(\d+(?:\.\d+)?[a-z]?)\s*$',
      caseSensitive: false);

  HadithSearchResults search(String rawQuery, {String? collection, int limit = 50}) {
    final query = rawQuery.trim();
    if (query.isEmpty) return HadithSearchResults(query: query);

    // "Bukhari 1", "muslim 8a", "2564a" → direct reference matches.
    final numberMatches = <Hadith>[];
    if (_refPattern.firstMatch(query) case final m?) {
      final name = m.group(1)?.toLowerCase();
      final which = switch (name) {
        null => [collection ?? 'bukhari', if (collection == null) 'muslim'],
        'muslim' || 'முஸ்லிம்' || 'مسلم' => ['muslim'],
        _ => ['bukhari'],
      };
      for (final c in which) {
        final h = byNumber(c, m.group(2)!);
        if (h != null) numberMatches.add(h);
      }
      if (name != null || numberMatches.isNotEmpty) {
        return HadithSearchResults(query: query, numberMatches: numberMatches);
      }
    }

    final isArabic = ArabicNormalizer.containsArabic(query);
    final (table, field) = isArabic
        ? ('hfts_ar', 'ar')
        : _tamil.hasMatch(query)
            ? ('hfts_ta', 'ta')
            : ('hfts_en', 'en');
    final fts = _ftsQuery(isArabic ? ArabicNormalizer.normalize(query) : query);
    if (fts == null) return HadithSearchResults(query: query, numberMatches: numberMatches);

    // The Arabic index stores no text (it would double the database size),
    // so Arabic hits show the start of the hadith instead of a snippet.
    final snippet = isArabic
        ? 'NULL'
        : "snippet($table, 0, '${HadithSearchHit.highlightStart}', '${HadithSearchHit.highlightEnd}', '…', 28)";
    final hits = <HadithSearchHit>[];
    var hasMore = false;
    try {
      final rows = _db.select(
        'SELECT h.*, $snippet AS snip FROM $table JOIN hadiths h ON h.id = $table.rowid '
        'WHERE $table MATCH ? ${collection == null ? '' : 'AND h.collection = ?'} ORDER BY rank LIMIT ?',
        [fts, ?collection, limit + 1],
      );
      for (final r in rows.take(limit)) {
        final h = _row(r);
        hits.add(HadithSearchHit(
          hadith: h,
          snippet: (r['snip'] as String?) ?? _lead(h.textAr),
          field: field,
        ));
      }
      hasMore = rows.length > limit;
    } on SqliteException {
      // Malformed query fragments simply yield no matches.
    }
    return HadithSearchResults(query: query, numberMatches: numberMatches, hits: hits, hasMore: hasMore);
  }

  static String _lead(String s) => s.length <= 220 ? s : '${s.substring(0, 220)}…';

  /// Every token quoted; the last matched as a prefix while typing.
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

  HadithSourceInfo sources() {
    final meta = {for (final r in _db.select('SELECT key, value FROM meta')) r['key'] as String: r['value'] as String};
    return HadithSourceInfo(
      source: meta['source']!,
      url: meta['source_url']!,
      commit: meta['source_commit']!,
      license: meta['source_license']!,
      contentVersion: meta['content_version']!,
    );
  }
}

/// Bookmarks and personal notes on hadith, in `user.db`, keyed by
/// [Hadith.key] so they survive content updates.
class HadithMarksRepository {
  HadithMarksRepository(this._db);

  final Database _db;

  HadithMark _row(Row r) => HadithMark(
        key: r['hadith_key'] as String,
        bookmarked: r['bookmarked'] == 1,
        note: r['note'] as String?,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(r['updated_at'] as int),
      );

  HadithMark? get(String key) {
    final r = _db.select('SELECT * FROM hadith_marks WHERE hadith_key = ?', [key]);
    return r.isEmpty ? null : _row(r.first);
  }

  /// Bookmarked or annotated hadith, most recent first.
  List<HadithMark> all() => [
        for (final r in _db.select(
          "SELECT * FROM hadith_marks WHERE bookmarked = 1 OR trim(coalesce(note, '')) <> '' ORDER BY updated_at DESC",
        ))
          _row(r),
      ];

  Set<String> keys() => {for (final m in all()) m.key};

  void setBookmarked(String key, bool on) => _upsert(key, bookmarked: on);

  void setNote(String key, String? note) {
    final n = note?.trim();
    _upsert(key, note: (n == null || n.isEmpty) ? '' : n);
  }

  void _upsert(String key, {bool? bookmarked, String? note}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    _db.execute(
      'INSERT INTO hadith_marks (hadith_key, bookmarked, note, created_at, updated_at) VALUES (?, ?, ?, ?, ?) '
      'ON CONFLICT (hadith_key) DO UPDATE SET '
      'bookmarked = coalesce(?, bookmarked), note = coalesce(?, note), updated_at = excluded.updated_at',
      [
        key,
        (bookmarked ?? false) ? 1 : 0,
        (note == null || note.isEmpty) ? null : note,
        now,
        now,
        bookmarked == null ? null : (bookmarked ? 1 : 0),
        note,
      ],
    );
    // Drop rows that no longer hold anything.
    _db.execute("DELETE FROM hadith_marks WHERE hadith_key = ? AND bookmarked = 0 AND trim(coalesce(note, '')) = ''", [key]);
  }
}
