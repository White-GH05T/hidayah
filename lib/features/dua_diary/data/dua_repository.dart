import 'package:hidayah/core/services/sql.dart';

import '../domain/dua.dart';

class DuaRepository {
  DuaRepository(this._db);

  final Database _db;

  static DateTime? _time(Object? ms) => ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms as int);

  Dua _row(Row r) => Dua(
        id: r['id'] as int,
        title: r['title'] as String,
        body: r['body'] as String,
        category: DuaCategory.values.firstWhere((c) => c.name == r['category'], orElse: () => DuaCategory.personal),
        privateNotes: r['private_notes'] as String?,
        date: _time(r['dua_date'])!,
        answered: r['answered'] == 1,
        answeredAt: _time(r['answered_at']),
        important: r['important'] == 1,
        updatedAt: _time(r['updated_at']),
      );

  List<Dua> list({String query = '', DuaFilter filter = DuaFilter.all, DuaCategory? category}) {
    final where = <String>[];
    final args = <Object>[];
    final q = query.trim();
    if (q.isNotEmpty) {
      where.add('(title LIKE ? OR body LIKE ? OR private_notes LIKE ?)');
      args.addAll(['%$q%', '%$q%', '%$q%']);
    }
    switch (filter) {
      case DuaFilter.active:
        where.add('answered = 0');
      case DuaFilter.answered:
        where.add('answered = 1');
      case DuaFilter.important:
        where.add('important = 1');
      case DuaFilter.all:
        break;
    }
    if (category != null) {
      where.add('category = ?');
      args.add(category.name);
    }
    final sql = 'SELECT * FROM duas${where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}'} '
        'ORDER BY important DESC, dua_date DESC, id DESC';
    return [for (final r in _db.select(sql, args)) _row(r)];
  }

  Dua? get(int id) {
    final r = _db.select('SELECT * FROM duas WHERE id = ?', [id]);
    return r.isEmpty ? null : _row(r.first);
  }

  int save(Dua d) {
    final now = DateTime.now().millisecondsSinceEpoch;
    final notes = d.privateNotes?.trim();
    final values = [
      d.title.trim(),
      d.body.trim(),
      d.category.name,
      notes == null || notes.isEmpty ? null : notes,
      d.date.millisecondsSinceEpoch,
      d.answered ? 1 : 0,
      d.answered ? (d.answeredAt ?? DateTime.now()).millisecondsSinceEpoch : null,
      d.important ? 1 : 0,
    ];
    if (d.id == 0) {
      _db.execute(
        'INSERT INTO duas (title, body, category, private_notes, dua_date, answered, answered_at, important, '
        'created_at, updated_at) VALUES (?,?,?,?,?,?,?,?,?,?)',
        [...values, now, now],
      );
      return _db.lastInsertRowId;
    }
    _db.execute(
      'UPDATE duas SET title = ?, body = ?, category = ?, private_notes = ?, dua_date = ?, answered = ?, '
      'answered_at = ?, important = ?, updated_at = ? WHERE id = ?',
      [...values, now, d.id],
    );
    return d.id;
  }

  void delete(int id) => _db.execute('DELETE FROM duas WHERE id = ?', [id]);

  ({int total, int answered}) counts() {
    final r = _db.select('SELECT count(*) AS t, coalesce(sum(answered), 0) AS a FROM duas').first;
    return (total: r['t'] as int, answered: r['a'] as int);
  }
}
