import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/database_providers.dart';
import '../../data/sqlite_user_repositories.dart';
import '../../domain/entities/bookmark.dart';
import '../../domain/repositories/bookmarks_repository.dart';

final bookmarksRepositoryProvider = Provider<BookmarksRepository>(
  (ref) => SqliteBookmarksRepository(ref.watch(userDatabaseProvider)),
);

/// Bumped after every write so dependent lists re-query.
class _Revision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final _revisionProvider = NotifierProvider<_Revision, int>(_Revision.new);

final collectionsProvider = Provider.autoDispose<List<BookmarkCollection>>((ref) {
  ref.watch(_revisionProvider);
  return ref.read(bookmarksRepositoryProvider).collections();
});

final collectionBookmarksProvider = Provider.autoDispose.family<List<Bookmark>, int>((ref, collectionId) {
  ref.watch(_revisionProvider);
  return ref.read(bookmarksRepositoryProvider).bookmarks(collectionId: collectionId);
});

final surahBookmarksProvider = Provider.autoDispose.family<List<Bookmark>, int>((ref, surah) {
  ref.watch(_revisionProvider);
  return ref.read(bookmarksRepositoryProvider).bookmarksInSurah(surah);
});

/// All mutations go through here so every list stays in sync.
class BookmarkActions {
  BookmarkActions(this._ref);

  final Ref _ref;
  BookmarksRepository get _repo => _ref.read(bookmarksRepositoryProvider);
  void _changed() => _ref.read(_revisionProvider.notifier).bump();

  void ensureDefaults(List<String> names) {
    _repo.ensureDefaultCollections(names);
    _changed();
  }

  int createCollection(String name, int color) {
    final id = _repo.createCollection(name, color);
    _changed();
    return id;
  }

  void updateCollection(int id, {String? name, int? color}) {
    _repo.updateCollection(id, name: name, color: color);
    _changed();
  }

  void deleteCollection(int id) {
    _repo.deleteCollection(id);
    _changed();
  }

  int addBookmark({
    required int collectionId,
    required int surah,
    required int ayahStart,
    int? ayahEnd,
    String? note,
    int? color,
  }) {
    final id = _repo.addBookmark(
      collectionId: collectionId,
      surah: surah,
      ayahStart: ayahStart,
      ayahEnd: ayahEnd,
      note: note,
      color: color,
    );
    _changed();
    return id;
  }

  void updateBookmark(int id, {String? note, int? color, int? collectionId, bool clearNote = false}) {
    _repo.updateBookmark(id, note: note, color: color, collectionId: collectionId, clearNote: clearNote);
    _changed();
  }

  void deleteBookmark(int id) {
    _repo.deleteBookmark(id);
    _changed();
  }
}

final bookmarkActionsProvider = Provider<BookmarkActions>(BookmarkActions.new);
