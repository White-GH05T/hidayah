import 'package:hidayah/core/services/sql.dart';

import '../domain/bayan.dart';

/// The user's own Bayan library in `user.db`.
class BayanLibraryRepository implements BayanSource {
  BayanLibraryRepository(this._db);

  final Database _db;

  @override
  String get id => 'library';

  BayanItem _row(Row r) => BayanItem(
        id: r['id'] as int,
        topic: r['topic'] as String,
        kind: BayanKind.values.byName(r['kind'] as String),
        title: r['title'] as String,
        speaker: r['speaker'] as String?,
        url: r['url'] as String?,
        notes: r['notes'] as String?,
        savedForLater: r['saved_for_later'] == 1,
        bookmarked: r['bookmarked'] == 1,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(r['updated_at'] as int),
      );

  @override
  List<BayanItem> items({String? topic, String query = '', bool savedOnly = false}) {
    final where = <String>[];
    final args = <Object>[];
    if (topic != null) {
      where.add('topic = ?');
      args.add(topic);
    }
    final q = query.trim();
    if (q.isNotEmpty) {
      where.add('(title LIKE ? OR speaker LIKE ? OR notes LIKE ?)');
      args.addAll(['%$q%', '%$q%', '%$q%']);
    }
    if (savedOnly) where.add('(saved_for_later = 1 OR bookmarked = 1)');
    return [
      for (final r in _db.select(
        'SELECT * FROM bayan_items${where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}'} '
        'ORDER BY bookmarked DESC, updated_at DESC',
        args,
      ))
        _row(r),
    ];
  }

  BayanItem? get(int id) {
    final r = _db.select('SELECT * FROM bayan_items WHERE id = ?', [id]);
    return r.isEmpty ? null : _row(r.first);
  }

  int save(BayanItem item) {
    final now = DateTime.now().millisecondsSinceEpoch;
    String? clean(String? s) => (s == null || s.trim().isEmpty) ? null : s.trim();
    final values = [
      item.topic,
      item.kind.name,
      item.title.trim(),
      clean(item.speaker),
      clean(item.url),
      clean(item.notes),
      item.savedForLater ? 1 : 0,
      item.bookmarked ? 1 : 0,
      now,
    ];
    if (item.id == 0) {
      _db.execute(
        'INSERT INTO bayan_items (topic, kind, title, speaker, url, notes, saved_for_later, bookmarked, updated_at, created_at) '
        'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
        [...values, now],
      );
      return _db.lastInsertRowId;
    }
    _db.execute(
      'UPDATE bayan_items SET topic = ?, kind = ?, title = ?, speaker = ?, url = ?, notes = ?, '
      'saved_for_later = ?, bookmarked = ?, updated_at = ? WHERE id = ?',
      [...values, item.id],
    );
    return item.id;
  }

  void delete(int id) => _db.execute('DELETE FROM bayan_items WHERE id = ?', [id]);

  Set<String> savedTopics() => {for (final r in _db.select('SELECT topic FROM bayan_saved_topics')) r['topic'] as String};

  void setTopicSaved(String topic, bool saved) => saved
      ? _db.execute('INSERT OR REPLACE INTO bayan_saved_topics (topic, saved_at) VALUES (?, ?)',
          [topic, DateTime.now().millisecondsSinceEpoch])
      : _db.execute('DELETE FROM bayan_saved_topics WHERE topic = ?', [topic]);
}
