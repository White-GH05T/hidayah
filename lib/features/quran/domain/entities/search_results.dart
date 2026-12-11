import 'package:flutter/foundation.dart';

import 'quran_entities.dart';

/// Which text a verse result matched.
enum SearchField { arabic, english, tamil }

@immutable
class VerseSearchHit {
  const VerseSearchHit({
    required this.ref,
    required this.surahName,
    required this.field,
    required this.snippet,
    required this.arabic,
  });

  final VerseRef ref;
  final String surahName;
  final SearchField field;

  /// Matching text with matches wrapped in [highlightStart]/[highlightEnd].
  final String snippet;

  /// The verse's Uthmani text (for display alongside a translation match).
  final String arabic;

  static const highlightStart = '\u0002';
  static const highlightEnd = '\u0003';
}

/// A direct navigation suggestion: a surah, a verse reference, a juz or a page.
sealed class SearchShortcut {
  const SearchShortcut();
}

class SurahShortcut extends SearchShortcut {
  const SurahShortcut(this.surah);
  final Surah surah;
}

class VerseShortcut extends SearchShortcut {
  const VerseShortcut(this.ref, this.surahName);
  final VerseRef ref;
  final String surahName;
}

class DivisionShortcut extends SearchShortcut {
  const DivisionShortcut(this.division, this.surahName);
  final Division division;
  final String surahName;
}

@immutable
class SearchResults {
  const SearchResults({
    required this.query,
    this.shortcuts = const [],
    this.verses = const [],
    this.hasMoreVerses = false,
  });

  final String query;
  final List<SearchShortcut> shortcuts;
  final List<VerseSearchHit> verses;

  /// True when more verses matched than were returned (best matches first).
  final bool hasMoreVerses;

  bool get isEmpty => shortcuts.isEmpty && verses.isEmpty;
}
