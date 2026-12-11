import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/database_providers.dart';
import '../../../bookmarks/data/sqlite_user_repositories.dart';
import '../../../bookmarks/domain/repositories/bookmarks_repository.dart';
import '../../../prayer_times/presentation/controllers/prayer_providers.dart';
import '../../data/reading_stats_repository.dart';
import '../../data/sqlite_quran_repository.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/entities/search_results.dart';
import '../../domain/entities/tajweed.dart';
import '../../domain/repositories/quran_repository.dart';
import 'reading_preferences.dart';

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => SqliteQuranRepository(ref.watch(quranDatabaseProvider)),
);

final readingHistoryRepositoryProvider = Provider<ReadingHistoryRepository>(
  (ref) => SqliteReadingHistoryRepository(ref.watch(userDatabaseProvider)),
);

final readingStatsRepositoryProvider = Provider<ReadingStatsRepository>(
  (ref) => ReadingStatsRepository(ref.watch(userDatabaseProvider), ref.watch(clockProvider)),
);

class ReadingStatsRevision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final readingStatsRevisionProvider = NotifierProvider<ReadingStatsRevision, int>(ReadingStatsRevision.new);

final readingStatsProvider = Provider<ReadingStats>((ref) {
  ref.watch(readingStatsRevisionProvider);
  return ref.read(readingStatsRepositoryProvider).stats();
});

final searchHistoryRepositoryProvider = Provider<SearchHistoryRepository>(
  (ref) => SqliteSearchHistoryRepository(ref.watch(userDatabaseProvider)),
);

final surahsProvider = Provider<List<Surah>>((ref) => ref.watch(quranRepositoryProvider).surahs());

final divisionsProvider = Provider.family<List<Division>, DivisionKind>(
  (ref, kind) => ref.watch(quranRepositoryProvider).divisions(kind),
);

/// Verses of a surah with the translations the reader currently shows.
/// Changing the translation mode re-queries; the reader keeps its position.
final surahVersesProvider = Provider.autoDispose.family<List<Verse>, int>((ref, surah) {
  final languages = ref.watch(readingPreferencesProvider.select((p) => p.translationMode.languages));
  return ref.watch(quranRepositoryProvider).versesOfSurah(surah, languages: languages);
});

/// Tajweed annotations for a surah (only loaded while tajweed colouring is on).
final surahTajweedProvider = Provider.autoDispose.family<Map<int, List<TajweedSpan>>, int>(
  (ref, surah) => ref.watch(quranRepositoryProvider).tajweedForSurah(surah),
);

final quranSourcesProvider = Provider<QuranSourceInfo>((ref) => ref.watch(quranRepositoryProvider).sources());

/// Last reading position, refreshed whenever the reader records progress.
class LastReadController extends Notifier<VerseRef?> {
  @override
  VerseRef? build() => ref.read(readingHistoryRepositoryProvider).lastPosition();

  void record(VerseRef position) {
    // May be called just after a reader closes; skip if the app is gone.
    if (!ref.mounted || position == state) return;
    ref.read(readingHistoryRepositoryProvider).record(position);
    state = position;
  }

  void refresh() => state = ref.read(readingHistoryRepositoryProvider).lastPosition();
}

final lastReadProvider = NotifierProvider<LastReadController, VerseRef?>(LastReadController.new);

final readingHistoryProvider = Provider.autoDispose<List<ReadingHistoryEntry>>((ref) {
  ref.watch(lastReadProvider);
  return ref.read(readingHistoryRepositoryProvider).recent();
});

/// Search state: current query, results and history.
class SearchController extends Notifier<SearchResults> {
  @override
  SearchResults build() => const SearchResults(query: '');

  void search(String query) {
    state = query.trim().isEmpty
        ? const SearchResults(query: '')
        : ref.read(quranRepositoryProvider).search(query);
  }

  /// Saves the query to history once the user acts on a result.
  void commit(String query) {
    ref.read(searchHistoryRepositoryProvider).add(query);
    ref.invalidate(searchHistoryProvider);
  }
}

final searchControllerProvider =
    NotifierProvider.autoDispose<SearchController, SearchResults>(SearchController.new);

final searchHistoryProvider = Provider.autoDispose<List<String>>(
  (ref) => ref.watch(searchHistoryRepositoryProvider).recent(),
);
