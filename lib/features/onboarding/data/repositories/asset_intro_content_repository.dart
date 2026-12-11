import 'dart:convert';

import 'package:flutter/services.dart';

import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/intro_content.dart';
import '../../domain/repositories/intro_content_repository.dart';

/// Reads `assets/data/onboarding/al_alaq_intro.json`, produced by
/// `tool/fetch_onboarding_content.dart` from Tanzil and QuranEnc.
class AssetIntroContentRepository implements IntroContentRepository {
  AssetIntroContentRepository(this._bundle);

  final AssetBundle _bundle;

  @override
  Future<IntroContent> load() async {
    final raw = await _bundle.loadString(ContentAssets.onboardingIntro);
    return parseIntroContent(jsonDecode(raw) as Map<String, dynamic>);
  }
}

// QuranEnc embeds footnote references such as "[861]" in translation text.
// Footnotes are not shown in the introduction, so the dangling markers are
// removed. This never touches the Arabic text.
final _footnoteMarker = RegExp(r'\[\d+\]');

Map<String, String> _translations(Object? json) => {
      for (final e in (json as Map<String, dynamic>).entries)
        e.key: (e.value as String).replaceAll(_footnoteMarker, '').trim(),
    };

IntroVerse _verse(Map<String, dynamic> j, {int? surah, int? ayah}) => IntroVerse(
      surah: surah ?? j['surah'] as int,
      ayah: ayah ?? j['ayah'] as int,
      arabic: j['arabic'] as String,
      translations: j.containsKey('translations') ? _translations(j['translations']) : const {},
      audioAsset: j['audio'] as String?,
    );

IntroContent parseIntroContent(Map<String, dynamic> json) {
  final surah = json['surah'] as Map<String, dynamic>;
  final attribution = json['attribution'] as Map<String, dynamic>;
  final arabic = attribution['arabic'] as Map<String, dynamic>;
  final recitation = attribution['recitation'] as Map<String, dynamic>;
  final translations = (attribution['translations'] as Map<String, dynamic>).map(
    (lang, t) {
      final m = t as Map<String, dynamic>;
      return MapEntry(
        lang,
        TranslationSource(
          languageCode: lang,
          title: m['title'] as String,
          translator: m['translator'] as String,
          version: m['version'] as String,
          source: m['source'] as String,
          url: m['url'] as String,
        ),
      );
    },
  );

  return IntroContent(
    surahNumber: surah['number'] as int,
    surahNameArabic: surah['nameArabic'] as String,
    surahNameTransliterated: surah['nameTransliterated'] as String,
    surahNameEnglish: surah['nameEnglish'] as String,
    bismillah: _verse(json['bismillah'] as Map<String, dynamic>, surah: 1, ayah: 1),
    verses: [
      for (final v in json['verses'] as List) _verse(v as Map<String, dynamic>),
    ],
    duaSourceVerse: _verse(json['duaSourceVerse'] as Map<String, dynamic>),
    attribution: ContentAttribution(
      arabicSource: arabic['source'] as String,
      arabicEdition: arabic['edition'] as String,
      arabicLicense: arabic['license'] as String,
      arabicUrl: arabic['url'] as String,
      arabicNotice: arabic['notice'] as String,
      translations: translations,
      reciter: recitation['reciter'] as String,
      recitationSource: recitation['source'] as String,
      recitationUrl: recitation['url'] as String,
    ),
  );
}
