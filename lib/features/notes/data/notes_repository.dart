import 'package:hidayah/core/services/sql.dart';

import '../domain/note.dart';

class NotesRepository {
  NotesRepository(this._db);

  final Database _db;

  StudyNote _row(Row r) => StudyNote(
        id: r['id'] as int,
        kind: r['kind'] == 'question' ? NoteKind.question : NoteKind.note,
        title: r['title'] as String,
        body: r['body'] as String,
        category: NoteCategory.values.firstWhere((c) => c.name == r['category'], orElse: () => NoteCategory.other),
        references: r['refs'] as String?,
        answered: r['answered'] == 1,
        answer: r['answer'] as String?,
        important: r['important'] == 1,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(r['updated_at'] as int),
      );

  List<StudyNote> list({String query = '', NoteFilter filter = NoteFilter.all, NoteCategory? category}) {
    final where = <String>[];
    final args = <Object>[];
    final q = query.trim();
    if (q.isNotEmpty) {
      where.add('(title LIKE ? OR body LIKE ? OR refs LIKE ? OR answer LIKE ?)');
      args.addAll(List.filled(4, '%$q%'));
    }
    switch (filter) {
      case NoteFilter.questions:
        where.add("kind = 'question'");
      case NoteFilter.unanswered:
        where.add("kind = 'question' AND answered = 0");
      case NoteFilter.notes:
        where.add("kind = 'note'");
      case NoteFilter.important:
        where.add('important = 1');
      case NoteFilter.all:
        break;
    }
    if (category != null) {
      where.add('category = ?');
      args.add(category.name);
    }
    final sql = 'SELECT * FROM notes${where.isEmpty ? '' : ' WHERE ${where.join(' AND ')}'} '
        'ORDER BY important DESC, updated_at DESC, id DESC';
    return [for (final r in _db.select(sql, args)) _row(r)];
  }

  StudyNote? get(int id) {
    final r = _db.select('SELECT * FROM notes WHERE id = ?', [id]);
    return r.isEmpty ? null : _row(r.first);
  }

  int save(StudyNote n) {
    final now = DateTime.now().millisecondsSinceEpoch;
    String? clean(String? s) => s == null || s.trim().isEmpty ? null : s.trim();
    final values = [
      n.kind.name,
      n.title.trim(),
      n.body.trim(),
      n.category.name,
      clean(n.references),
      n.kind == NoteKind.question && n.answered ? 1 : 0,
      clean(n.answer),
      n.important ? 1 : 0,
    ];
    if (n.id == 0) {
      _db.execute(
        'INSERT INTO notes (kind, title, body, category, refs, answered, answer, important, created_at, updated_at) '
        'VALUES (?,?,?,?,?,?,?,?,?,?)',
        [...values, now, now],
      );
      return _db.lastInsertRowId;
    }
    _db.execute(
      'UPDATE notes SET kind = ?, title = ?, body = ?, category = ?, refs = ?, answered = ?, answer = ?, '
      'important = ?, updated_at = ? WHERE id = ?',
      [...values, now, n.id],
    );
    return n.id;
  }

  void delete(int id) => _db.execute('DELETE FROM notes WHERE id = ?', [id]);
}
