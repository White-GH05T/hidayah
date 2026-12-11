import 'package:hidayah/core/services/sql.dart';

import '../domain/reminder.dart';

class RemindersRepository {
  RemindersRepository(this._db);

  final Database _db;

  Reminder _row(Row r) => Reminder(
        id: r['id'] as int,
        kind: ReminderKind.values.firstWhere((k) => k.name == r['kind'], orElse: () => ReminderKind.custom),
        title: r['title'] as String,
        body: r['body'] as String?,
        hour: r['hour'] as int,
        minute: r['minute'] as int,
        weekdays: (r['weekdays'] as String)
            .split(',')
            .map(int.tryParse)
            .whereType<int>()
            .where((n) => n >= 1 && n <= 7)
            .toSet(),
        date: r['once_date'] == null ? null : DateTime.fromMillisecondsSinceEpoch(r['once_date'] as int),
        enabled: r['enabled'] == 1,
        route: r['route'] as String?,
      );

  List<Reminder> all() => [for (final r in _db.select('SELECT * FROM reminders ORDER BY hour, minute, id')) _row(r)];

  int save(Reminder r) {
    final values = [
      r.kind.name,
      r.title.trim(),
      r.body?.trim(),
      r.hour,
      r.minute,
      (r.weekdays.toList()..sort()).join(','),
      r.date?.millisecondsSinceEpoch,
      r.enabled ? 1 : 0,
      r.route,
    ];
    if (r.id == 0) {
      _db.execute(
        'INSERT INTO reminders (kind, title, body, hour, minute, weekdays, once_date, enabled, route, created_at) '
        'VALUES (?,?,?,?,?,?,?,?,?,?)',
        [...values, DateTime.now().millisecondsSinceEpoch],
      );
      return _db.lastInsertRowId;
    }
    _db.execute(
      'UPDATE reminders SET kind = ?, title = ?, body = ?, hour = ?, minute = ?, weekdays = ?, once_date = ?, '
      'enabled = ?, route = ? WHERE id = ?',
      [...values, r.id],
    );
    return r.id;
  }

  void setEnabled(int id, bool enabled) =>
      _db.execute('UPDATE reminders SET enabled = ? WHERE id = ?', [enabled ? 1 : 0, id]);

  void delete(int id) => _db.execute('DELETE FROM reminders WHERE id = ?', [id]);
}
