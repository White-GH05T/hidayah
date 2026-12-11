import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_typography.dart';

/// User-selectable appearance. [sepia] is a warm light variant intended for
/// long reading sessions.
enum AppAppearance { system, light, dark, sepia }

/// Colours specific to reading surfaces, exposed as a [ThemeExtension] so
/// every reading widget adapts to light / dark / sepia automatically.
@immutable
class ReadingPalette extends ThemeExtension<ReadingPalette> {
  const ReadingPalette({
    required this.arabicInk,
    required this.translationInk,
    required this.accent,
    required this.verseHighlight,
    required this.verseHighlightBorder,
    required this.pattern,
    required this.surfaceAlt,
  });

  final Color arabicInk;
  final Color translationInk;
  final Color accent;
  final Color verseHighlight;
  final Color verseHighlightBorder;
  final Color pattern;
  final Color surfaceAlt;

  @override
  ReadingPalette copyWith({
    Color? arabicInk,
    Color? translationInk,
    Color? accent,
    Color? verseHighlight,
    Color? verseHighlightBorder,
    Color? pattern,
    Color? surfaceAlt,
  }) =>
      ReadingPalette(
        arabicInk: arabicInk ?? this.arabicInk,
        translationInk: translationInk ?? this.translationInk,
        accent: accent ?? this.accent,
        verseHighlight: verseHighlight ?? this.verseHighlight,
        verseHighlightBorder: verseHighlightBorder ?? this.verseHighlightBorder,
        pattern: pattern ?? this.pattern,
        surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      );

  @override
  ReadingPalette lerp(ReadingPalette? other, double t) {
    if (other == null) return this;
    return ReadingPalette(
      arabicInk: Color.lerp(arabicInk, other.arabicInk, t)!,
      translationInk: Color.lerp(translationInk, other.translationInk, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      verseHighlight: Color.lerp(verseHighlight, other.verseHighlight, t)!,
      verseHighlightBorder: Color.lerp(verseHighlightBorder, other.verseHighlightBorder, t)!,
      pattern: Color.lerp(pattern, other.pattern, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
    );
  }
}

extension ReadingPaletteX on BuildContext {
  ReadingPalette get reading => Theme.of(this).extension<ReadingPalette>()!;
}

abstract final class AppTheme {
  static ThemeData get light => _build(
        brightness: Brightness.light,
        primary: AppColors.emerald,
        onPrimary: AppColors.ivory,
        background: AppColors.lightBackground,
        surface: AppColors.lightSurface,
        surfaceAlt: AppColors.lightSurfaceAlt,
        ink: AppColors.lightInk,
        muted: AppColors.lightInkMuted,
        outline: AppColors.lightOutline,
        reading: const ReadingPalette(
          arabicInk: Color(0xFF0F1F1A),
          translationInk: AppColors.lightInkMuted,
          // Text-safe gold: at least 4.5:1 on every light surface (WCAG AA).
          accent: Color(0xFF7E5F26),
          verseHighlight: Color(0xFFF4EBD6),
          verseHighlightBorder: AppColors.gold,
          pattern: Color(0x0F0E4D3B),
          surfaceAlt: AppColors.lightSurfaceAlt,
        ),
      );

  static ThemeData get sepia => _build(
        brightness: Brightness.light,
        primary: const Color(0xFF6B4F22),
        onPrimary: AppColors.sepiaSurface,
        background: AppColors.sepiaBackground,
        surface: AppColors.sepiaSurface,
        surfaceAlt: AppColors.sepiaSurfaceAlt,
        ink: AppColors.sepiaInk,
        muted: AppColors.sepiaInkMuted,
        outline: AppColors.sepiaOutline,
        reading: const ReadingPalette(
          arabicInk: Color(0xFF2E2416),
          translationInk: AppColors.sepiaInkMuted,
          accent: Color(0xFF76591F),
          verseHighlight: Color(0xFFEBDAB6),
          verseHighlightBorder: Color(0xFFB08A45),
          pattern: Color(0x146B4F22),
          surfaceAlt: AppColors.sepiaSurfaceAlt,
        ),
      );

  static ThemeData get dark => _build(
        brightness: Brightness.dark,
        primary: AppColors.gold,
        onPrimary: AppColors.emeraldDeep,
        background: AppColors.darkBackground,
        surface: AppColors.darkSurface,
        surfaceAlt: AppColors.darkSurfaceAlt,
        ink: AppColors.darkInk,
        muted: AppColors.darkInkMuted,
        outline: AppColors.darkOutline,
        reading: const ReadingPalette(
          arabicInk: Color(0xFFF3EEE2),
          translationInk: AppColors.darkInkMuted,
          accent: AppColors.gold,
          verseHighlight: Color(0xFF1F362E),
          verseHighlightBorder: Color(0xFFB8955A),
          pattern: Color(0x0FC6A15B),
          surfaceAlt: AppColors.darkSurfaceAlt,
        ),
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color background,
    required Color surface,
    required Color surfaceAlt,
    required Color ink,
    required Color muted,
    required Color outline,
    required ReadingPalette reading,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: AppColors.gold,
      onSecondary: AppColors.emeraldDeep,
      tertiary: AppColors.emeraldSoft,
      onTertiary: AppColors.ivory,
      error: const Color(0xFFB3261E),
      onError: Colors.white,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: surface,
      surfaceContainerHigh: surfaceAlt,
      surfaceContainerHighest: surfaceAlt,
      outline: outline,
      outlineVariant: outline,
    );
    final text = AppTypography.textTheme(ink, muted);
    const radius = BorderRadius.all(Radius.circular(20));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: AppFonts.latin,
      fontFamilyFallback: AppFonts.fallback,
      textTheme: text,
      extensions: [reading],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: outline)),
      ),
      dividerTheme: DividerThemeData(color: outline, thickness: 1, space: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(64, 56),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          textStyle: text.labelLarge,
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size(64, 52),
          side: BorderSide(color: outline),
          textStyle: text.labelLarge,
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: brightness == Brightness.dark ? AppColors.gold : primary,
          minimumSize: const Size(48, 48),
          textStyle: text.labelLarge,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: primary,
          selectedForegroundColor: onPrimary,
          side: BorderSide(color: outline),
          textStyle: text.labelMedium,
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: brightness == Brightness.dark ? AppColors.gold : primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
        minVerticalPadding: 12,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: background),
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      }),
    );
  }
}
