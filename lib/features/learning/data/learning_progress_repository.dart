import 'package:meta/meta.dart';
import 'package:hidayah/core/services/sql.dart';

@immutable
class ProgressEntry {
  const ProgressEntry({required this.completed, this.bestScore, this.attempts = 0});

  final bool completed;

  /// Best quiz score as a percentage.
  final int? bestScore;
  final int attempts;
}

@immutable
class LearningSummary {
  const LearningSummary({required this.today, required this.streakDays, required this.completed});

  /// Items studied or practised today.
  final int today;

  /// Consecutive days with learning activity, ending today (or yesterday,
  /// so the streak is not shown as broken before today's session).
  final int streakDays;

  /// Lessons, letters, words and exercises marked as learned.
  final int completed;

  bool get isEmpty => today == 0 && streakDays == 0 && completed == 0;
}

/// Learning progress for Tajweed and the Arabic Coach, stored in `user.db`.
/// Items are identified by stable string ids from the bundled content.
class LearningProgressRepository {
  LearningProgressRepository(this._db, this._now);

  final Database _db;
  final DateTime Function() _now;

  static String dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Map<String, ProgressEntry> module(String module) => {
        for (final r in _db.select('SELECT * FROM learning_progress WHERE module = ?', [module]))
          r['item'] as String: ProgressEntry(
            completed: r['completed'] == 1,
            bestScore: r['best_score'] as int?,
            attempts: r['attempts'] as int,
          ),
      };

  void setCompleted(String module, String item, bool completed) {
    _db.execute(
      'INSERT INTO learning_progress (module, item, completed, updated_at) VALUES (?, ?, ?, ?) '
      'ON CONFLICT (module, item) DO UPDATE SET completed = excluded.completed, updated_at = excluded.updated_at',
      [module, item, completed ? 1 : 0, _now().millisecondsSinceEpoch],
    );
    if (completed) _logActivity();
  }

  /// Records a quiz attempt. [percent] is 0–100; the best score is kept.
  void recordScore(String module, String item, int percent) {
    _db.execute(
      'INSERT INTO learning_progress (module, item, best_score, attempts, updated_at) VALUES (?, ?, ?, 1, ?) '
      'ON CONFLICT (module, item) DO UPDATE SET '
      'best_score = max(coalesce(best_score, 0), excluded.best_score), attempts = attempts + 1, '
      'updated_at = excluded.updated_at',
      [module, item, percent.clamp(0, 100), _now().millisecondsSinceEpoch],
    );
    _logActivity();
  }

  void _logActivity() {
    _db.execute(
      'INSERT INTO learning_activity (day, items) VALUES (?, 1) '
      'ON CONFLICT (day) DO UPDATE SET items = items + 1',
      [dayKey(_now())],
    );
  }

  LearningSummary summary() {
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final days = {
      for (final r in _db.select('SELECT day, items FROM learning_activity ORDER BY day DESC LIMIT 400'))
        r['day'] as String: r['items'] as int,
    };
    var streak = 0;
    var cursor = days.containsKey(dayKey(today)) ? today : today.subtract(const Duration(days: 1));
    while (days.containsKey(dayKey(cursor))) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    final completed = _db.select('SELECT count(*) AS n FROM learning_progress WHERE completed = 1').first['n'] as int;
    return LearningSummary(today: days[dayKey(today)] ?? 0, streakDays: streak, completed: completed);
  }
}
