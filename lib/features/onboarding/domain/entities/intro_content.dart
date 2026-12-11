import 'package:flutter/foundation.dart';

/// A single Quranic verse with its translations, as delivered by the
/// verified sources. The Arabic is never altered by the app.
@immutable
class IntroVerse {
  const IntroVerse({
    required this.surah,
    required this.ayah,
    required this.arabic,
    required this.translations,
    this.audioAsset,
  });

  final int surah;
  final int ayah;
  final String arabic;

  /// Language code ('en', 'ta') -> translation text.
  final Map<String, String> translations;
  final String? audioAsset;

  String get reference => '$surah:$ayah';
}

@immutable
class TranslationSource {
  const TranslationSource({
    required this.languageCode,
    required this.title,
    required this.translator,
    required this.version,
    required this.source,
    required this.url,
  });

  final String languageCode;
  final String title;
  final String translator;
  final String version;
  final String source;
  final String url;
}

@immutable
class ContentAttribution {
  const ContentAttribution({
    required this.arabicSource,
    required this.arabicEdition,
    required this.arabicLicense,
    required this.arabicUrl,
    required this.arabicNotice,
    required this.translations,
    required this.reciter,
    required this.recitationSource,
    required this.recitationUrl,
  });

  final String arabicSource;
  final String arabicEdition;
  final String arabicLicense;
  final String arabicUrl;

  /// The Tanzil copyright notice, reproduced verbatim as its licence requires.
  final String arabicNotice;
  final Map<String, TranslationSource> translations;
  final String reciter;
  final String recitationSource;
  final String recitationUrl;
}

/// Everything shown by the first-launch introduction.
@immutable
class IntroContent {
  const IntroContent({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameTransliterated,
    required this.surahNameEnglish,
    required this.bismillah,
    required this.verses,
    required this.duaSourceVerse,
    required this.attribution,
  });

  final int surahNumber;
  final String surahNameArabic;
  final String surahNameTransliterated;
  final String surahNameEnglish;

  /// Bismillah (Al-Fatiha 1:1); recited before the surah, not numbered in it.
  final IntroVerse bismillah;
  final List<IntroVerse> verses;

  /// Ta-Ha 20:114, the verse that contains "Rabbi zidni ilma".
  final IntroVerse duaSourceVerse;
  final ContentAttribution attribution;

  /// Audio tracks in playback order: Bismillah first, then each verse.
  List<String> get recitationTracks => [
        if (bismillah.audioAsset != null) bismillah.audioAsset!,
        for (final v in verses)
          if (v.audioAsset != null) v.audioAsset!,
      ];
}

/// The dua itself as the user-facing phrase. The Arabic is the standalone
/// form of the dua from Ta-Ha 20:114 (رَبِّ زِدْنِي عِلْمًا – in the verse it
/// follows "وَقُل", which is why the verse spelling begins with رَّبِّ).
@immutable
class IntroDua {
  const IntroDua._();

  static const arabic = 'رَبِّ زِدْنِي عِلْمًا';
  static const transliteration = 'Rabbi Zidni Ilma';
  static const english = 'My Lord, increase me in knowledge.';
  static const tamil = 'என் இறைவா! எனக்கு கல்வி ஞானத்தை அதிகப்படுத்துவாயாக.';
}
