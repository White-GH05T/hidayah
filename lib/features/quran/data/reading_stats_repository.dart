import 'package:meta/meta.dart';
import 'package:hidayah/core/services/sql.dart';

@immutable
class ReadingStats {
  const ReadingStats({required this.versesToday, required this.secondsToday, required this.streakDays});

  /// Distinct verses that stayed on screen while reading today.
  final int versesToday;

  /// Active time in the reader today.
  final int secondsToday;

  /// Consecutive days with reading, ending today (or yesterday, so the streak
  /// is not shown as broken before today's reading).
  final int streakDays;

  bool get isEmpty => versesToday == 0 && secondsToday == 0 && streakDays == 0;
}

/// Daily reading statistics in `user.db`. Only what the reader observed is
/// counted: time while the reader is open and in use, and verses that stay
/// on screen for a while – never estimates.
class ReadingStatsRepository {
  ReadingStatsRepository(this._db, this._now);

  final Database _db;
  final DateTime Function() _now;

  /// A day counts towards the streak after this much reading or one verse.
  static const streakSeconds = 60;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void addTime(int seconds) {
    if (seconds <= 0) return;
    _db.execute(
      'INSERT INTO reading_time (day, seconds) VALUES (?, ?) ON CONFLICT (day) DO UPDATE SET seconds = seconds + excluded.seconds',
      [dayKey(_now()), seconds],
    );
  }

  void markRead(int surah, Iterable<int> ayahs) {
    final day = dayKey(_now());
    final stmt = _db.prepare('INSERT OR IGNORE INTO reading_log (day, surah, ayah) VALUES (?, ?, ?)');
    try {
      for (final a in ayahs) {
        stmt.execute([day, surah, a]);
      }
    } finally {
      stmt.close();
    }
  }

  ReadingStats stats() {
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final key = dayKey(today);
    final verses = _db.select('SELECT count(*) AS n FROM reading_log WHERE day = ?', [key]).first['n'] as int;
    final seconds = (_db.select('SELECT seconds FROM reading_time WHERE day = ?', [key]).firstOrNull?['seconds'] as int?) ?? 0;
    final active = {
      for (final r in _db.select(
        'SELECT day FROM reading_time WHERE seconds >= ? UNION SELECT DISTINCT day FROM reading_log',
        [streakSeconds],
      ))
        r['day'] as String,
    };
    var streak = 0;
    var cursor = active.contains(key) ? today : DateTime(today.year, today.month, today.day - 1);
    while (active.contains(dayKey(cursor))) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return ReadingStats(versesToday: verses, secondsToday: seconds, streakDays: streak);
  }
}
