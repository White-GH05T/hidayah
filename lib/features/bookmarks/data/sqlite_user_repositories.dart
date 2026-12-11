import 'package:hidayah/core/services/sql.dart';

import '../../quran/domain/entities/quran_entities.dart';
import '../domain/entities/bookmark.dart';
import '../domain/repositories/bookmarks_repository.dart';

int _now() => DateTime.now().millisecondsSinceEpoch;
DateTime _time(Object? ms) => DateTime.fromMillisecondsSinceEpoch(ms as int);

class SqliteBookmarksRepository implements BookmarksRepository {
  SqliteBookmarksRepository(this._db);

  final Database _db;

  @override
  List<BookmarkCollection> collections() => [
        for (final r in _db.select('''
          SELECT c.id, c.name, c.color, count(b.id) AS n
          FROM bookmark_collections c LEFT JOIN bookmarks b ON b.collection_id = c.id
          GROUP BY c.id ORDER BY c.sort_order, c.id'''))
          BookmarkCollection(
            id: r['id'] as int,
            name: r['name'] as String,
            color: r['color'] as int,
            bookmarkCount: r['n'] as int,
          ),
      ];

  @override
  void ensureDefaultCollections(List<String> names) {
    final count = _db.select('SELECT count(*) AS n FROM bookmark_collections').first['n'] as int;
    if (count > 0) return;
    for (final (i, name) in names.indexed) {
      _db.execute(
        'INSERT INTO bookmark_collections (name, color, sort_order, created_at) VALUES (?,?,?,?)',
        [name, bookmarkPalette[i % bookmarkPalette.length], i, _now()],
      );
    }
  }

  @override
  int createCollection(String name, int color) {
    final order = _db.select('SELECT coalesce(max(sort_order), -1) + 1 AS n FROM bookmark_collections').first['n'];
    _db.execute(
      'INSERT INTO bookmark_collections (name, color, sort_order, created_at) VALUES (?,?,?,?)',
      [name.trim(), color, order, _now()],
    );
    return _db.lastInsertRowId;
  }

  @override
  void updateCollection(int id, {String? name, int? color}) {
    if (name != null) _db.execute('UPDATE bookmark_collections SET name = ? WHERE id = ?', [name.trim(), id]);
    if (color != null) _db.execute('UPDATE bookmark_collections SET color = ? WHERE id = ?', [color, id]);
  }

  @override
  void deleteCollection(int id) => _db.execute('DELETE FROM bookmark_collections WHERE id = ?', [id]);

  Bookmark _bookmark(Row r) => Bookmark(
        id: r['id'] as int,
        collectionId: r['collection_id'] as int,
        surah: r['surah'] as int,
        ayahStart: r['ayah_start'] as int,
        ayahEnd: r['ayah_end'] as int,
        note: r['note'] as String?,
        color: r['color'] as int?,
        createdAt: _time(r['created_at']),
        updatedAt: _time(r['updated_at']),
      );

  @override
  List<Bookmark> bookmarks({int? collectionId}) => [
        for (final r in collectionId == null
            ? _db.select('SELECT * FROM bookmarks ORDER BY updated_at DESC')
            : _db.select('SELECT * FROM bookmarks WHERE collection_id = ? ORDER BY updated_at DESC', [collectionId]))
          _bookmark(r),
      ];

  @override
  List<Bookmark> bookmarksInSurah(int surah) => [
        for (final r in _db.select('SELECT * FROM bookmarks WHERE surah = ? ORDER BY ayah_start', [surah]))
          _bookmark(r),
      ];

  @override
  int addBookmark({
    required int collectionId,
    required int surah,
    required int ayahStart,
    int? ayahEnd,
    String? note,
    int? color,
  }) {
    final now = _now();
    final trimmed = note?.trim();
    _db.execute(
      'INSERT INTO bookmarks (collection_id, surah, ayah_start, ayah_end, note, color, created_at, updated_at) '
      'VALUES (?,?,?,?,?,?,?,?)',
      [collectionId, surah, ayahStart, ayahEnd ?? ayahStart, trimmed == null || trimmed.isEmpty ? null : trimmed, color, now, now],
    );
    return _db.lastInsertRowId;
  }

  @override
  void updateBookmark(int id, {String? note, int? color, int? collectionId, bool clearNote = false}) {
    final now = _now();
    if (clearNote || note != null) {
      final trimmed = note?.trim();
      _db.execute('UPDATE bookmarks SET note = ?, updated_at = ? WHERE id = ?',
          [clearNote || trimmed == null || trimmed.isEmpty ? null : trimmed, now, id]);
    }
    if (color != null) _db.execute('UPDATE bookmarks SET color = ?, updated_at = ? WHERE id = ?', [color, now, id]);
    if (collectionId != null) {
      _db.execute('UPDATE bookmarks SET collection_id = ?, updated_at = ? WHERE id = ?', [collectionId, now, id]);
    }
  }

  @override
  void deleteBookmark(int id) => _db.execute('DELETE FROM bookmarks WHERE id = ?', [id]);
}

class SqliteReadingHistoryRepository implements ReadingHistoryRepository {
  SqliteReadingHistoryRepository(this._db);

  final Database _db;

  /// Records closer together than this for the same surah update the latest
  /// row instead of adding one, so history reflects sessions, not scrolling.
  static const _sessionGap = Duration(minutes: 30);

  @override
  void record(VerseRef ref, {DateTime? at}) {
    final time = (at ?? DateTime.now()).millisecondsSinceEpoch;
    final last = _db.select('SELECT id, surah, read_at FROM reading_history ORDER BY read_at DESC, id DESC LIMIT 1');
    if (last.isNotEmpty &&
        last.first['surah'] == ref.surah &&
        time - (last.first['read_at'] as int) < _sessionGap.inMilliseconds) {
      _db.execute('UPDATE reading_history SET ayah = ?, read_at = ? WHERE id = ?', [ref.ayah, time, last.first['id']]);
    } else {
      _db.execute('INSERT INTO reading_history (surah, ayah, read_at) VALUES (?,?,?)', [ref.surah, ref.ayah, time]);
    }
  }

  @override
  VerseRef? lastPosition() {
    final r = _db.select('SELECT surah, ayah FROM reading_history ORDER BY read_at DESC, id DESC LIMIT 1');
    return r.isEmpty ? null : VerseRef(r.first['surah'] as int, r.first['ayah'] as int);
  }

  @override
  List<ReadingHistoryEntry> recent({int limit = 30}) => [
        for (final r in _db.select(
            'SELECT surah, ayah, read_at FROM reading_history ORDER BY read_at DESC, id DESC LIMIT ?', [limit]))
          ReadingHistoryEntry(VerseRef(r['surah'] as int, r['ayah'] as int), _time(r['read_at'])),
      ];

  @override
  void clear() => _db.execute('DELETE FROM reading_history');
}

class SqliteSearchHistoryRepository implements SearchHistoryRepository {
  SqliteSearchHistoryRepository(this._db);

  final Database _db;
  static const _keep = 50;

  @override
  List<String> recent({int limit = 12}) => [
        for (final r in _db.select('SELECT query FROM search_history ORDER BY searched_at DESC LIMIT ?', [limit]))
          r['query'] as String,
      ];

  @override
  void add(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    _db.execute('INSERT OR REPLACE INTO search_history (query, searched_at) VALUES (?, ?)', [q, _now()]);
    _db.execute(
      'DELETE FROM search_history WHERE query NOT IN '
      '(SELECT query FROM search_history ORDER BY searched_at DESC LIMIT $_keep)',
    );
  }

  @override
  void remove(String query) => _db.execute('DELETE FROM search_history WHERE query = ?', [query]);

  @override
  void clear() => _db.execute('DELETE FROM search_history');
}
