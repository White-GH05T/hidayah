import 'package:meta/meta.dart';

@immutable
class HadithCollection {
  const HadithCollection({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.nameTa,
    required this.hadithCount,
    required this.bookCount,
    required this.translatorEn,
    required this.translatorTa,
    required this.numbering,
  });

  /// `bukhari` or `muslim`.
  final String id;
  final String nameEn;
  final String nameAr;
  final String nameTa;
  final int hadithCount;
  final int bookCount;
  final String translatorEn;

  /// Null: the source edition does not name the Tamil translator.
  final String? translatorTa;

  /// `standard` (Bukhari) or `fuad_abd_al_baqi` (Muslim).
  final String numbering;

  String name(String languageCode) => switch (languageCode) {
        'ar' => nameAr,
        'ta' => nameTa,
        _ => nameEn,
      };
}

@immutable
class HadithBook {
  const HadithBook({required this.collection, required this.number, required this.nameEn, required this.hadithCount});

  final String collection;

  /// Book number as in the source (Sahih Muslim's Introduction is book 0).
  final int number;

  /// Book title. The source gives English titles only.
  final String nameEn;
  final int hadithCount;
}

@immutable
class Hadith {
  const Hadith({
    required this.id,
    required this.collection,
    required this.number,
    required this.editionNumber,
    required this.book,
    required this.inBook,
    required this.textAr,
    required this.textEn,
    required this.textTa,
  });

  /// Row id in the bundled database. Not stable across content versions –
  /// use [key] for anything stored.
  final int id;
  final String collection;

  /// Reference as cited: "1" for Sahih al-Bukhari 1, "8a" for Sahih Muslim
  /// 8a, "Introduction 3". Null when the source gives no reference.
  final String? number;

  /// The source edition's running number, stable across rebuilds.
  final String editionNumber;
  final int book;

  /// Position within the book. Null when the source gives none.
  final int? inBook;
  final String textAr;
  final String textEn;
  final String textTa;

  /// Stable identity for bookmarks and notes.
  String get key => '$collection:$editionNumber';

  String text(String languageCode) => switch (languageCode) {
        'ta' => textTa,
        'ar' => textAr,
        _ => textEn,
      };
}

@immutable
class HadithSearchHit {
  const HadithSearchHit({required this.hadith, required this.snippet, required this.field});

  final Hadith hadith;

  /// Matched text with [highlightStart]/[highlightEnd] markers, or the start
  /// of the hadith when the matched text is not stored (Arabic).
  final String snippet;

  /// 'ar', 'en' or 'ta'.
  final String field;

  static const highlightStart = '\u0002';
  static const highlightEnd = '\u0003';
}

@immutable
class HadithSearchResults {
  const HadithSearchResults({required this.query, this.numberMatches = const [], this.hits = const [], this.hasMore = false});

  final String query;

  /// Hadith whose reference matches the query (e.g. "Bukhari 1", "8a").
  final List<Hadith> numberMatches;
  final List<HadithSearchHit> hits;
  final bool hasMore;

  bool get isEmpty => numberMatches.isEmpty && hits.isEmpty;
}

@immutable
class HadithSourceInfo {
  const HadithSourceInfo({
    required this.source,
    required this.url,
    required this.commit,
    required this.license,
    required this.contentVersion,
  });

  final String source;
  final String url;
  final String commit;
  final String license;
  final String contentVersion;
}

@immutable
class HadithMark {
  const HadithMark({required this.key, required this.bookmarked, this.note, required this.updatedAt});

  final String key;
  final bool bookmarked;
  final String? note;
  final DateTime updatedAt;

  bool get hasNote => note != null && note!.trim().isNotEmpty;
}
