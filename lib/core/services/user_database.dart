import 'package:hidayah/core/services/sql.dart';

/// Schema and migrations for the personal `user.db`.
///
/// Migrations are append-only: never edit a released step, add a new one.
/// Each phase adds its tables in a new step.
abstract final class UserDatabase {
  static final List<String> _migrations = [
    // 1 – Phase 2: bookmarks, reading history, search history.
    '''
    CREATE TABLE bookmark_collections (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      color INTEGER NOT NULL,
      sort_order INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL
    );
    CREATE TABLE bookmarks (
      id INTEGER PRIMARY KEY,
      collection_id INTEGER NOT NULL REFERENCES bookmark_collections(id) ON DELETE CASCADE,
      surah INTEGER NOT NULL,
      ayah_start INTEGER NOT NULL,
      ayah_end INTEGER NOT NULL,
      note TEXT,
      color INTEGER,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL,
      CHECK (ayah_end >= ayah_start)
    );
    CREATE INDEX bookmarks_collection ON bookmarks(collection_id);
    CREATE INDEX bookmarks_verse ON bookmarks(surah, ayah_start, ayah_end);
    CREATE TABLE reading_history (
      id INTEGER PRIMARY KEY,
      surah INTEGER NOT NULL,
      ayah INTEGER NOT NULL,
      read_at INTEGER NOT NULL
    );
    CREATE INDEX reading_history_time ON reading_history(read_at DESC);
    CREATE TABLE search_history (
      query TEXT PRIMARY KEY,
      searched_at INTEGER NOT NULL
    ) WITHOUT ROWID;
    ''',
    // 2 – Phase 4: reminders, Dua Diary, Questions & Notes.
    '''
    CREATE TABLE reminders (
      id INTEGER PRIMARY KEY,
      kind TEXT NOT NULL,
      title TEXT NOT NULL,
      body TEXT,
      hour INTEGER NOT NULL CHECK (hour BETWEEN 0 AND 23),
      minute INTEGER NOT NULL CHECK (minute BETWEEN 0 AND 59),
      weekdays TEXT NOT NULL DEFAULT '',
      once_date INTEGER,
      enabled INTEGER NOT NULL DEFAULT 1,
      route TEXT,
      created_at INTEGER NOT NULL
    );
    CREATE TABLE duas (
      id INTEGER PRIMARY KEY,
      title TEXT NOT NULL,
      body TEXT NOT NULL DEFAULT '',
      category TEXT NOT NULL,
      private_notes TEXT,
      dua_date INTEGER NOT NULL,
      answered INTEGER NOT NULL DEFAULT 0,
      answered_at INTEGER,
      important INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    );
    CREATE INDEX duas_updated ON duas(updated_at DESC);
    CREATE TABLE notes (
      id INTEGER PRIMARY KEY,
      kind TEXT NOT NULL CHECK (kind IN ('question', 'note')),
      title TEXT NOT NULL,
      body TEXT NOT NULL DEFAULT '',
      category TEXT NOT NULL,
      refs TEXT,
      answered INTEGER NOT NULL DEFAULT 0,
      answer TEXT,
      important INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    );
    CREATE INDEX notes_updated ON notes(updated_at DESC);
    ''',
    // 3 – Phase 5: learning progress, Hadith bookmarks/notes, Bayan library.
    '''
    CREATE TABLE learning_progress (
      module TEXT NOT NULL,
      item TEXT NOT NULL,
      completed INTEGER NOT NULL DEFAULT 0,
      best_score INTEGER,
      attempts INTEGER NOT NULL DEFAULT 0,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (module, item)
    ) WITHOUT ROWID;
    CREATE TABLE learning_activity (
      day TEXT PRIMARY KEY,
      items INTEGER NOT NULL DEFAULT 0
    ) WITHOUT ROWID;
    CREATE TABLE hadith_marks (
      hadith_key TEXT PRIMARY KEY,
      bookmarked INTEGER NOT NULL DEFAULT 0,
      note TEXT,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    ) WITHOUT ROWID;
    CREATE TABLE bayan_items (
      id INTEGER PRIMARY KEY,
      topic TEXT NOT NULL,
      kind TEXT NOT NULL CHECK (kind IN ('audio', 'video', 'reading')),
      title TEXT NOT NULL,
      speaker TEXT,
      url TEXT,
      notes TEXT,
      saved_for_later INTEGER NOT NULL DEFAULT 0,
      bookmarked INTEGER NOT NULL DEFAULT 0,
      created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL
    );
    CREATE INDEX bayan_items_topic ON bayan_items(topic, updated_at DESC);
    CREATE TABLE bayan_saved_topics (
      topic TEXT PRIMARY KEY,
      saved_at INTEGER NOT NULL
    ) WITHOUT ROWID;
    ''',
    // 4 – Phase 6: daily reading statistics for the dashboard.
    '''
    CREATE TABLE reading_log (
      day TEXT NOT NULL,
      surah INTEGER NOT NULL,
      ayah INTEGER NOT NULL,
      PRIMARY KEY (day, surah, ayah)
    ) WITHOUT ROWID;
    CREATE TABLE reading_time (
      day TEXT PRIMARY KEY,
      seconds INTEGER NOT NULL DEFAULT 0
    ) WITHOUT ROWID;
    ''',
  ];

  static int get latestVersion => _migrations.length;

  /// Applies pending migrations inside a transaction.
  static void migrate(Database db) {
    db.execute('PRAGMA foreign_keys = ON');
    final current = db.userVersion;
    if (current > latestVersion) {
      throw StateError('user.db version $current is newer than this app ($latestVersion)');
    }
    for (var v = current; v < latestVersion; v++) {
      db.execute('BEGIN');
      try {
        db.execute(_migrations[v]);
        db.userVersion = v + 1;
        db.execute('COMMIT');
      } catch (_) {
        db.execute('ROLLBACK');
        rethrow;
      }
    }
  }
}
