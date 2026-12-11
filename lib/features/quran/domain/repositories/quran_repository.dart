import '../entities/quran_entities.dart';
import '../entities/search_results.dart';
import '../entities/tajweed.dart';

abstract interface class QuranRepository {
  List<Surah> surahs();
  Surah surah(int number);

  /// All verses of [surah] with translations for [languages] ('en', 'ta').
  List<Verse> versesOfSurah(int surah, {Set<String> languages = const {}});

  Verse verse(VerseRef ref, {Set<String> languages = const {}});

  /// Starts of every juz / quarter / manzil / ruku / page.
  List<Division> divisions(DivisionKind kind);

  /// Global verse id (1..6236) for a reference.
  int verseId(VerseRef ref);

  SearchResults search(String query, {int limit = 60});

  /// Tajweed annotations for every verse of [surah], keyed by ayah.
  /// Offsets refer to the Uthmani text.
  Map<int, List<TajweedSpan>> tajweedForSurah(int surah);

  QuranSourceInfo sources();
}
