import 'package:flutter/material.dart';

/// Font families bundled with the app (see pubspec.yaml). Everything is
/// bundled – no runtime font downloads – so reading works fully offline.
abstract final class AppFonts {
  /// Quranic Arabic (Amiri Quran, SIL OFL). Supports full Uthmani marks.
  /// Reader font choices are defined by `ArabicStyle` (font + text edition).
  static const quranArabic = 'AmiriQuran';

  /// Second Uthmani-capable Quran font (Scheherazade New, SIL OFL).
  static const quranScheherazade = 'ScheherazadeNew';

  /// Arabic for interface text (headings, the dua, wordmark).
  static const uiArabic = 'NotoNaskhArabic';

  /// Latin interface text.
  static const latin = 'NotoSans';

  /// Tamil interface and translation text.
  static const tamil = 'NotoSansTamil';

  /// Fallback chain so mixed-script strings always find a glyph.
  static const fallback = [tamil, uiArabic];
}

/// Reading-specific text styles that sit outside Material's [TextTheme].
abstract final class AppTypography {
  static TextTheme textTheme(Color ink, Color muted) {
    TextStyle s(double size, FontWeight w, {double? height, Color? color, double? spacing}) =>
        TextStyle(
          fontFamily: AppFonts.latin,
          fontFamilyFallback: AppFonts.fallback,
          fontSize: size,
          fontWeight: w,
          height: height,
          letterSpacing: spacing,
          color: color ?? ink,
        );
    return TextTheme(
      displaySmall: s(34, FontWeight.w600, height: 1.15, spacing: -0.5),
      headlineMedium: s(28, FontWeight.w600, height: 1.2, spacing: -0.3),
      headlineSmall: s(23, FontWeight.w600, height: 1.25),
      titleLarge: s(20, FontWeight.w600, height: 1.3),
      titleMedium: s(16, FontWeight.w600, height: 1.35),
      titleSmall: s(14, FontWeight.w600, height: 1.35),
      bodyLarge: s(16, FontWeight.w400, height: 1.55),
      bodyMedium: s(14, FontWeight.w400, height: 1.5),
      bodySmall: s(12.5, FontWeight.w400, height: 1.45, color: muted),
      labelLarge: s(15, FontWeight.w600, spacing: 0.2),
      labelMedium: s(13, FontWeight.w500, spacing: 0.2),
      labelSmall: s(11.5, FontWeight.w600, spacing: 1.2, color: muted),
    );
  }

  /// Quranic Arabic. Amiri Quran needs generous line height so stacked
  /// diacritics and Quranic annotation marks never collide between lines.
  static TextStyle quran({
    required Color color,
    double fontSize = 30,
    String fontFamily = AppFonts.quranArabic,
    double height = 2.1,
  }) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        height: height,
        color: color,
      );

  /// Translation text; Tamil gets slightly more line height for its
  /// tall conjuncts and vowel signs.
  static TextStyle translation({
    required Color color,
    required String languageCode,
    double fontSize = 16,
  }) =>
      TextStyle(
        fontFamily: languageCode == 'ta' ? AppFonts.tamil : AppFonts.latin,
        fontFamilyFallback: AppFonts.fallback,
        fontSize: languageCode == 'ta' ? fontSize - 0.5 : fontSize,
        height: languageCode == 'ta' ? 1.75 : 1.6,
        color: color,
      );
}
