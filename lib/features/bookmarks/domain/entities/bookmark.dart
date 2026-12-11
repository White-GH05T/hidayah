import 'package:flutter/foundation.dart';

import '../../../quran/domain/entities/quran_entities.dart';

@immutable
class BookmarkCollection {
  const BookmarkCollection({
    required this.id,
    required this.name,
    required this.color,
    required this.bookmarkCount,
  });

  final int id;
  final String name;

  /// ARGB colour value.
  final int color;
  final int bookmarkCount;
}

/// A bookmark covers one verse or a contiguous range within a surah.
@immutable
class Bookmark {
  const Bookmark({
    required this.id,
    required this.collectionId,
    required this.surah,
    required this.ayahStart,
    required this.ayahEnd,
    required this.createdAt,
    required this.updatedAt,
    this.note,
    this.color,
  });

  final int id;
  final int collectionId;
  final int surah;
  final int ayahStart;
  final int ayahEnd;
  final String? note;

  /// Optional per-bookmark colour; falls back to the collection colour.
  final int? color;
  final DateTime createdAt;
  final DateTime updatedAt;

  VerseRef get start => VerseRef(surah, ayahStart);
  bool get isRange => ayahEnd > ayahStart;
  bool contains(VerseRef ref) => ref.surah == surah && ref.ayah >= ayahStart && ref.ayah <= ayahEnd;

  String get reference => isRange ? '$surah:$ayahStart–$ayahEnd' : '$surah:$ayahStart';
}

/// Palette offered for collections and bookmarks (muted, works in all themes).
const bookmarkPalette = <int>[
  0xFF0E4D3B, // emerald
  0xFFC6A15B, // gold
  0xFF2F6690, // blue
  0xFF8C3B5A, // plum
  0xFFB5651D, // amber
  0xFF5B7553, // sage
  0xFF6D5BA3, // violet
  0xFF9A3B3B, // brick
];

/// Bookmark colour, falling back to its collection's colour.
int bookmarkColorValue(Bookmark b, Map<int, int> collectionColors) =>
    b.color ?? collectionColors[b.collectionId] ?? bookmarkPalette[1];
