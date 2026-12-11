import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:hidayah/features/home/presentation/widgets/daily_inspiration_card.dart';
import 'package:hidayah/features/quran/data/reading_stats_repository.dart';
import 'package:hidayah/features/quran/presentation/screens/search_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  test('reading stats: distinct verses, time and streak', () {
    var now = DateTime(2026, 11, 8, 21);
    final repo = ReadingStatsRepository(newTestUserDb(), () => now);
    expect(repo.stats().isEmpty, isTrue);
    repo.addTime(90);
    now = DateTime(2026, 11, 9, 7);
    repo.markRead(1, [1, 2, 3]);
    repo.markRead(1, [3, 4]);
    repo.addTime(30); // below a minute, but verses were read: still a reading day
    var s = repo.stats();
    expect((s.versesToday, s.secondsToday, s.streakDays), (4, 30, 2));
    now = DateTime(2026, 11, 10, 6);
    expect(repo.stats().versesToday, 0);
    expect(repo.stats().streakDays, 2, reason: 'not broken before today’s reading');
    repo.addTime(20);
    expect(repo.stats().streakDays, 2, reason: '20 s is not a reading day');
    now = DateTime(2026, 11, 12);
    expect(repo.stats().streakDays, 0);
  });

  test('daily verses and duas are valid, and duas are supplications', () {
    final c = testLearningContent;
    expect(c.dailyVerses.length, greaterThan(30));
    expect(c.dailyDuas.length, greaterThan(30));
    for (final (s, a) in [...c.dailyVerses, ...c.dailyDuas]) {
      expect(testQuranDb.select('SELECT 1 FROM verses WHERE surah = ? AND ayah = ?', [s, a]), isNotEmpty, reason: '$s:$a');
    }
    for (final (s, a) in c.dailyDuas) {
      final words = (testQuranDb.select('SELECT text_search FROM verses WHERE surah = ? AND ayah = ?', [s, a]).first['text_search'] as String)
          .split(' ');
      // Calls on "Rabb" (رب، ربنا، ربي، ربه…); 21:87 is Yunus's supplication
      // "There is no deity except You…", which does not use the word.
      final callsOnRabb = words.any((w) => w.startsWith('رب'));
      expect(callsOnRabb || (s, a) == (21, 87), isTrue, reason: '$s:$a has no supplication');
    }
    expect({...c.dailyVerses}, hasLength(c.dailyVerses.length));
    expect({...c.dailyDuas}, hasLength(c.dailyDuas.length));
  });

  test('daily index is stable within a day and changes across days', () {
    final a = dailyIndex(DateTime(2026, 11, 10, 1), 43);
    expect(dailyIndex(DateTime(2026, 11, 10, 23), 43), a);
    expect({for (var d = 1; d <= 43; d++) dailyIndex(DateTime(2026, 1, d), 43)}, hasLength(43),
        reason: 'every entry appears once in 43 consecutive days');
  });

  test('search by topic', () {
    final topics = testLearningContent.bayanTopics;
    expect(matchingTopics(topics, 'patience').map((t) => t.id), contains('sabr'));
    expect(matchingTopics(topics, 'பொறுமை').map((t) => t.id), contains('sabr'));
    expect(matchingTopics(topics, 'الصبر').map((t) => t.id), ['sabr']);
    expect(matchingTopics(topics, 'pray').map((t) => t.id), contains('salah'));
    expect(matchingTopics(topics, 'th'), isEmpty);
    expect(ArabicNormalizer.normalize('التوحيد'), 'التوحيد');
  });
}
