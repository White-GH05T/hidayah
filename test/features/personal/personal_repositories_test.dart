import 'package:hidayah/core/services/user_database.dart';
import 'package:hidayah/features/dua_diary/data/dua_repository.dart';
import 'package:hidayah/features/dua_diary/domain/dua.dart';
import 'package:hidayah/features/notes/data/notes_repository.dart';
import 'package:hidayah/features/notes/domain/note.dart';
import 'package:hidayah/features/reminders/data/reminders_repository.dart';
import 'package:hidayah/features/reminders/domain/reminder.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Database db;
  setUp(() {
    db = sqlite3.openInMemory();
    UserDatabase.migrate(db);
  });
  tearDown(() => db.close());

  test('a version-1 database upgrades without losing bookmarks', () {
    final old = sqlite3.openInMemory();
    // Simulate a Phase 2/3 install: apply only migration 1, add data, upgrade.
    old.execute('PRAGMA user_version = 0');
    UserDatabase.migrate(old);
    expect(old.userVersion, UserDatabase.latestVersion);
    old.execute("INSERT INTO bookmark_collections (name, color, created_at) VALUES ('A', 1, 0)");
    UserDatabase.migrate(old);
    expect(old.select('SELECT count(*) AS n FROM bookmark_collections').first['n'], 1);
    old.close();
  });

  group('Dua Diary', () {
    test('create, search, filter, answer, delete', () {
      final repo = DuaRepository(db);
      final a = repo.save(Dua(id: 0, title: ' Health of my mother ', body: 'Shifa', category: DuaCategory.health, date: DateTime(2026, 1, 2)));
      repo.save(Dua(id: 0, title: 'Exams', category: DuaCategory.knowledge, date: DateTime(2026, 2, 1), important: true));

      expect(repo.list().first.title, 'Exams', reason: 'important first');
      expect(repo.list(query: 'mother').single.id, a);
      expect(repo.list(query: 'shifa').single.id, a, reason: 'searches the dua text too');
      expect(repo.list(category: DuaCategory.knowledge).single.title, 'Exams');

      repo.save(repo.get(a)!.copyWith(answered: true));
      expect(repo.list(filter: DuaFilter.answered).single.id, a);
      expect(repo.get(a)!.answeredAt, isNotNull);
      expect(repo.list(filter: DuaFilter.active).single.title, 'Exams');
      expect(repo.counts(), (total: 2, answered: 1));

      repo.save(repo.get(a)!.copyWith(answered: false, clearAnsweredAt: true));
      expect(repo.get(a)!.answeredAt, isNull);

      repo.delete(a);
      expect(repo.get(a), isNull);
    });
  });

  group('Questions & Notes', () {
    test('questions can be answered with references; notes cannot be "answered"', () {
      final repo = NotesRepository(db);
      final q = repo.save(const StudyNote(
        id: 0,
        kind: NoteKind.question,
        title: 'Joining prayers while travelling?',
        category: NoteCategory.salah,
      ));
      final n = repo.save(const StudyNote(
        id: 0,
        kind: NoteKind.note,
        title: 'Tafsir class',
        category: NoteCategory.quran,
        answered: true,
      ));
      expect(repo.list(filter: NoteFilter.unanswered).single.id, q);
      expect(repo.get(n)!.answered, isFalse);

      repo.save(repo.get(q)!.copyWith(answered: true, answer: 'Answer from imam', references: 'Sahih Muslim 705'));
      expect(repo.list(filter: NoteFilter.unanswered), isEmpty);
      expect(repo.list(query: 'Muslim 705').single.id, q);
      expect(repo.list(filter: NoteFilter.notes).single.id, n);
    });
  });

  group('Reminders', () {
    test('round trip with weekdays and one-off date', () {
      final repo = RemindersRepository(db);
      final id = repo.save(const Reminder(id: 0, kind: ReminderKind.memorization, title: 'Hifz', hour: 6, minute: 15, weekdays: {5, 1}));
      final once = repo.save(Reminder(id: 0, kind: ReminderKind.verse, title: 'Read 2:255', hour: 21, minute: 0,
          date: DateTime(2026, 12, 1), route: '/quran/2?ayah=255'));
      final all = repo.all();
      expect(all.first.id, id, reason: 'ordered by time');
      expect(all.first.weekdays, {1, 5});
      expect(all.last.date, DateTime(2026, 12, 1));
      expect(all.last.route, '/quran/2?ayah=255');
      repo.setEnabled(once, false);
      expect(repo.all().last.enabled, isFalse);
      expect(() => repo.save(const Reminder(id: 0, kind: ReminderKind.custom, title: 'x', hour: 25, minute: 0)),
          throwsA(isA<SqliteException>()));
    });
  });
}
