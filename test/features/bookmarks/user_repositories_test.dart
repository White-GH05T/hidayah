import 'package:hidayah/core/services/user_database.dart';
import 'package:hidayah/features/bookmarks/data/sqlite_user_repositories.dart';
import 'package:hidayah/features/quran/domain/entities/quran_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Database db;
  setUp(() {
    db = sqlite3.openInMemory();
    UserDatabase.migrate(db);
  });
  tearDown(() => db.close());

  test('migrations are idempotent', () {
    expect(db.userVersion, UserDatabase.latestVersion);
    UserDatabase.migrate(db);
    expect(db.userVersion, UserDatabase.latestVersion);
  });

  group('bookmarks', () {
    test('default collections are created once', () {
      final repo = SqliteBookmarksRepository(db);
      repo.ensureDefaultCollections(['A', 'B', 'C']);
      repo.ensureDefaultCollections(['X']);
      expect(repo.collections().map((c) => c.name), ['A', 'B', 'C']);
    });

    test('add, range, note, update, move and delete', () {
      final repo = SqliteBookmarksRepository(db);
      final a = repo.createCollection('  Daily  ', 1);
      final b = repo.createCollection('Study', 2);
      final id = repo.addBookmark(collectionId: a, surah: 2, ayahStart: 255, ayahEnd: 257, note: ' Ayat al-Kursi ');

      var bm = repo.bookmarks(collectionId: a).single;
      expect(repo.collections().first.name, 'Daily');
      expect(bm.reference, '2:255–257');
      expect(bm.note, 'Ayat al-Kursi');
      expect(bm.contains(const VerseRef(2, 256)), isTrue);
      expect(bm.contains(const VerseRef(2, 258)), isFalse);
      expect(repo.bookmarksInSurah(2), hasLength(1));
      expect(repo.collections().first.bookmarkCount, 1);

      repo.updateBookmark(id, color: 99, collectionId: b, clearNote: true);
      bm = repo.bookmarks().single;
      expect(bm.collectionId, b);
      expect(bm.color, 99);
      expect(bm.note, isNull);

      repo.deleteBookmark(id);
      expect(repo.bookmarks(), isEmpty);
    });

    test('deleting a collection deletes its bookmarks', () {
      final repo = SqliteBookmarksRepository(db);
      final a = repo.createCollection('A', 1);
      repo.addBookmark(collectionId: a, surah: 1, ayahStart: 1);
      repo.deleteCollection(a);
      expect(repo.bookmarks(), isEmpty);
    });

    test('invalid ranges are rejected', () {
      final repo = SqliteBookmarksRepository(db);
      final a = repo.createCollection('A', 1);
      expect(() => repo.addBookmark(collectionId: a, surah: 2, ayahStart: 5, ayahEnd: 3), throwsA(isA<SqliteException>()));
    });
  });

  group('reading history', () {
    test('records collapse within a session and split across surahs', () {
      final repo = SqliteReadingHistoryRepository(db);
      final t = DateTime(2026, 11, 8, 10);
      repo.record(const VerseRef(2, 1), at: t);
      repo.record(const VerseRef(2, 20), at: t.add(const Duration(minutes: 5)));
      repo.record(const VerseRef(3, 1), at: t.add(const Duration(minutes: 6)));
      repo.record(const VerseRef(3, 9), at: t.add(const Duration(hours: 2)));

      expect(repo.lastPosition(), const VerseRef(3, 9));
      expect(repo.recent().map((e) => e.ref), [const VerseRef(3, 9), const VerseRef(3, 1), const VerseRef(2, 20)]);
      repo.clear();
      expect(repo.lastPosition(), isNull);
    });
  });

  group('search history', () {
    test('most recent first, de-duplicated, trimmed', () async {
      final repo = SqliteSearchHistoryRepository(db);
      repo.add('mercy');
      await Future<void>.delayed(const Duration(milliseconds: 2));
      repo.add(' 2:255 ');
      await Future<void>.delayed(const Duration(milliseconds: 2));
      repo.add('mercy');
      repo.add('   ');
      expect(repo.recent(), ['mercy', '2:255']);
      repo.remove('mercy');
      expect(repo.recent(), ['2:255']);
    });

    test('keeps at most 50 entries', () {
      final repo = SqliteSearchHistoryRepository(db);
      for (var i = 0; i < 60; i++) {
        repo.add('q$i');
      }
      expect(repo.recent(limit: 100), hasLength(50));
    });
  });
}
