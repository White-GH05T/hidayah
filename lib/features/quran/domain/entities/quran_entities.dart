import 'package:flutter/foundation.dart';

/// A verse address, e.g. 2:255.
@immutable
class VerseRef implements Comparable<VerseRef> {
  const VerseRef(this.surah, this.ayah);

  final int surah;
  final int ayah;

  @override
  int compareTo(VerseRef other) =>
      surah != other.surah ? surah.compareTo(other.surah) : ayah.compareTo(other.ayah);

  @override
  bool operator ==(Object other) => other is VerseRef && other.surah == surah && other.ayah == ayah;

  @override
  int get hashCode => Object.hash(surah, ayah);

  @override
  String toString() => '$surah:$ayah';
}

enum RevelationType { meccan, medinan }

@immutable
class Surah {
  const Surah({
    required this.number,
    required this.nameArabic,
    required this.nameTransliterated,
    required this.nameEnglish,
    required this.revelationType,
    required this.revelationOrder,
    required this.verseCount,
    required this.rukuCount,
    required this.firstVerseId,
    required this.hasBismillahHeader,
  });

  final int number;
  final String nameArabic;
  final String nameTransliterated;
  final String nameEnglish;
  final RevelationType revelationType;
  final int revelationOrder;
  final int verseCount;
  final int rukuCount;

  /// Global verse id (1..6236) of this surah's first verse.
  final int firstVerseId;

  /// True for every surah except Al-Fatiha (where the Bismillah is verse 1)
  /// and At-Tawbah (which has none).
  final bool hasBismillahHeader;
}

/// Which Arabic text edition to display. Each pairs with compatible fonts.
enum ArabicScript { uthmani, simple }

@immutable
class VerseTranslation {
  const VerseTranslation({required this.text, this.footnotes});

  final String text;
  final String? footnotes;
}

@immutable
class Verse {
  const Verse({
    required this.id,
    required this.surah,
    required this.ayah,
    required this.textUthmani,
    required this.textSimple,
    required this.juz,
    required this.hizbQuarter,
    required this.manzil,
    required this.ruku,
    required this.page,
    this.sajdah,
    this.translations = const {},
  });

  final int id;
  final int surah;
  final int ayah;
  final String textUthmani;
  final String textSimple;
  final int juz;

  /// 1..240 (each hizb has four quarters; 8 quarters per juz).
  final int hizbQuarter;
  final int manzil;

  /// Global ruku number (1..556).
  final int ruku;

  /// Madani mushaf page (1..604).
  final int page;

  /// Tanzil sajdah classification ('recommended' / 'obligatory'), if any.
  final String? sajdah;

  /// Language code -> translation.
  final Map<String, VerseTranslation> translations;

  VerseRef get ref => VerseRef(surah, ayah);

  String arabic(ArabicScript script) => switch (script) {
        ArabicScript.uthmani => textUthmani,
        ArabicScript.simple => textSimple,
      };

  /// Hizb number (1..60) and quarter within it (1..4).
  int get hizb => (hizbQuarter - 1) ~/ 4 + 1;
  int get quarterInHizb => (hizbQuarter - 1) % 4 + 1;
}

enum DivisionKind { juz, quarter, manzil, ruku, page }

/// Start of a juz / hizb quarter / manzil / ruku / page.
@immutable
class Division {
  const Division({required this.kind, required this.number, required this.start});

  final DivisionKind kind;
  final int number;
  final VerseRef start;
}

@immutable
class TranslationSourceInfo {
  const TranslationSourceInfo({
    required this.language,
    required this.title,
    required this.translator,
    required this.version,
    required this.source,
    required this.url,
  });

  final String language;
  final String title;
  final String translator;
  final String version;
  final String source;
  final String url;
}

@immutable
class QuranSourceInfo {
  const QuranSourceInfo({
    required this.arabicSource,
    required this.arabicEdition,
    required this.arabicLicense,
    required this.arabicUrl,
    required this.arabicNotice,
    required this.translations,
    required this.contentVersion,
    this.tajweedSource,
    this.tajweedUrl,
  });

  final String arabicSource;
  final String arabicEdition;
  final String arabicLicense;
  final String arabicUrl;
  final String arabicNotice;
  final List<TranslationSourceInfo> translations;
  final String contentVersion;
  final String? tajweedSource;
  final String? tajweedUrl;
}

/// Total number of verses in the Quran.
const quranVerseCount = 6236;
