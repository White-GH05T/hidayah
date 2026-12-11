import '../../../quran/domain/entities/quran_entities.dart';
import '../entities/bookmark.dart';

abstract interface class BookmarksRepository {
  List<BookmarkCollection> collections();

  /// Creates the starter collections once (names are localised by the caller).
  void ensureDefaultCollections(List<String> names);

  int createCollection(String name, int color);
  void updateCollection(int id, {String? name, int? color});
  void deleteCollection(int id);

  List<Bookmark> bookmarks({int? collectionId});

  /// Bookmarks touching any verse of [surah] (for reader indicators).
  List<Bookmark> bookmarksInSurah(int surah);

  int addBookmark({
    required int collectionId,
    required int surah,
    required int ayahStart,
    int? ayahEnd,
    String? note,
    int? color,
  });

  void updateBookmark(int id, {String? note, int? color, int? collectionId, bool clearNote = false});
  void deleteBookmark(int id);
}

abstract interface class ReadingHistoryRepository {
  /// Records that [ref] was being read now. Consecutive records for the same
  /// verse are collapsed.
  void record(VerseRef ref, {DateTime? at});

  /// The most recent reading position, if any.
  VerseRef? lastPosition();

  /// Most recent first; one entry per surah visit.
  List<ReadingHistoryEntry> recent({int limit = 30});

  void clear();
}

class ReadingHistoryEntry {
  const ReadingHistoryEntry(this.ref, this.readAt);
  final VerseRef ref;
  final DateTime readAt;
}

abstract interface class SearchHistoryRepository {
  List<String> recent({int limit = 12});
  void add(String query);
  void remove(String query);
  void clear();
}
