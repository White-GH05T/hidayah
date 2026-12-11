import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/quran_entities.dart';

/// An Arabic reading style = a text edition + a font designed for it.
/// Fonts are only ever paired with text they render correctly: Uthmani
/// orthography needs a Quran-aware font, the Simple (imla'i) text suits Naskh.
///
/// Planned (need licensed sources): KFGQPC Uthmani Hafs, Indo-Pak script
/// (requires the Indo-Pak text edition) and page-exact Madani mushaf fonts.
enum ArabicStyle {
  uthmaniAmiri(ArabicScript.uthmani, AppFonts.quranArabic),
  uthmaniScheherazade(ArabicScript.uthmani, AppFonts.quranScheherazade),
  naskh(ArabicScript.simple, AppFonts.uiArabic);

  const ArabicStyle(this.script, this.fontFamily);

  final ArabicScript script;
  final String fontFamily;
}

/// Which translations accompany the Arabic.
enum TranslationMode {
  arabicOnly(<String>{}),
  english({'en'}),
  tamil({'ta'}),
  englishAndTamil({'en', 'ta'});

  const TranslationMode(this.languages);
  final Set<String> languages;
}

/// How verses are laid out in the reader.
enum ReadingLayout {
  /// One verse per block with translations and markers.
  verseByVerse,

  /// Continuous Arabic grouped by Madani page, with ayah-end markers.
  mushaf,

  /// Verse by verse without badges, markers or dividers.
  minimal,
}

@immutable
class ReadingPreferences {
  const ReadingPreferences({
    this.arabicStyle = ArabicStyle.uthmaniAmiri,
    this.translationMode = TranslationMode.englishAndTamil,
    this.arabicFontSize = 30,
    this.translationFontSize = 16,
    this.lineHeight = 2.1,
    this.verseSpacing = 16,
    this.layout = ReadingLayout.verseByVerse,
    this.tajweed = false,
  });

  final ArabicStyle arabicStyle;
  final TranslationMode translationMode;
  final double arabicFontSize;
  final double translationFontSize;

  /// Arabic line height multiplier.
  final double lineHeight;

  /// Extra vertical space between verses (logical pixels).
  final double verseSpacing;

  final ReadingLayout layout;

  /// Colour-code tajweed rules (Uthmani styles only).
  final bool tajweed;

  /// Tajweed annotations index the Uthmani text, so they only apply there.
  bool get tajweedActive => tajweed && arabicStyle.script == ArabicScript.uthmani;

  static const arabicSizeRange = (min: 22.0, max: 52.0);
  static const translationSizeRange = (min: 13.0, max: 24.0);
  static const lineHeightRange = (min: 1.6, max: 2.8);
  static const verseSpacingRange = (min: 4.0, max: 40.0);

  ReadingPreferences copyWith({
    ArabicStyle? arabicStyle,
    TranslationMode? translationMode,
    double? arabicFontSize,
    double? translationFontSize,
    double? lineHeight,
    double? verseSpacing,
    ReadingLayout? layout,
    bool? tajweed,
  }) =>
      ReadingPreferences(
        arabicStyle: arabicStyle ?? this.arabicStyle,
        translationMode: translationMode ?? this.translationMode,
        arabicFontSize: arabicFontSize ?? this.arabicFontSize,
        translationFontSize: translationFontSize ?? this.translationFontSize,
        lineHeight: lineHeight ?? this.lineHeight,
        verseSpacing: verseSpacing ?? this.verseSpacing,
        layout: layout ?? this.layout,
        tajweed: tajweed ?? this.tajweed,
      );

  Map<String, Object> toJson() => {
        'arabicStyle': arabicStyle.name,
        'translationMode': translationMode.name,
        'arabicFontSize': arabicFontSize,
        'translationFontSize': translationFontSize,
        'lineHeight': lineHeight,
        'verseSpacing': verseSpacing,
        'layout': layout.name,
        'tajweed': tajweed,
      };

  factory ReadingPreferences.fromJson(Map<String, dynamic> j) {
    const d = ReadingPreferences();
    T byName<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.firstWhere((v) => v.name == name, orElse: () => fallback);
    double number(Object? v, double fallback, ({double min, double max}) range) =>
        v is num ? v.toDouble().clamp(range.min, range.max) : fallback;
    return ReadingPreferences(
      arabicStyle: byName(ArabicStyle.values, j['arabicStyle'], d.arabicStyle),
      translationMode: byName(TranslationMode.values, j['translationMode'], d.translationMode),
      arabicFontSize: number(j['arabicFontSize'], d.arabicFontSize, arabicSizeRange),
      translationFontSize: number(j['translationFontSize'], d.translationFontSize, translationSizeRange),
      lineHeight: number(j['lineHeight'], d.lineHeight, lineHeightRange),
      verseSpacing: number(j['verseSpacing'], d.verseSpacing, verseSpacingRange),
      layout: byName(ReadingLayout.values, j['layout'], d.layout),
      tajweed: j['tajweed'] is bool ? j['tajweed'] as bool : d.tajweed,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is ReadingPreferences &&
      other.arabicStyle == arabicStyle &&
      other.translationMode == translationMode &&
      other.arabicFontSize == arabicFontSize &&
      other.translationFontSize == translationFontSize &&
      other.lineHeight == lineHeight &&
      other.verseSpacing == verseSpacing &&
      other.layout == layout &&
      other.tajweed == tajweed;

  @override
  int get hashCode =>
      Object.hash(arabicStyle, translationMode, arabicFontSize, translationFontSize, lineHeight, verseSpacing, layout, tajweed);
}

class ReadingPreferencesController extends Notifier<ReadingPreferences> {
  @override
  ReadingPreferences build() {
    final raw = ref.read(preferencesServiceProvider).readingPreferences;
    if (raw == null) return const ReadingPreferences();
    try {
      return ReadingPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return const ReadingPreferences();
    }
  }

  Future<void> update(ReadingPreferences Function(ReadingPreferences) change) async {
    state = change(state);
    await ref.read(preferencesServiceProvider).setReadingPreferences(jsonEncode(state.toJson()));
  }

  Future<void> reset() => update((_) => const ReadingPreferences());
}

final readingPreferencesProvider =
    NotifierProvider<ReadingPreferencesController, ReadingPreferences>(ReadingPreferencesController.new);
