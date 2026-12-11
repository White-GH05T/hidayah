import 'package:flutter/material.dart';

/// Brand palette for Hidayah. Every colour used in the UI comes from here
/// (directly or through [ThemeData]) so the identity stays consistent.
abstract final class AppColors {
  // Brand
  static const emerald = Color(0xFF0E4D3B);
  static const emeraldDeep = Color(0xFF08261D);
  static const emeraldSoft = Color(0xFF2E6B58);
  static const gold = Color(0xFFC6A15B);
  static const goldSoft = Color(0xFFE8D7B0);
  static const ivory = Color(0xFFF7F1E3);

  // Light
  static const lightBackground = Color(0xFFFBF8F1);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceAlt = Color(0xFFF3EEE2);
  static const lightInk = Color(0xFF1C2622);
  static const lightInkMuted = Color(0xFF5E6B65);
  static const lightOutline = Color(0xFFE2DACA);

  // Dark
  static const darkBackground = Color(0xFF0B1714);
  static const darkSurface = Color(0xFF13231E);
  static const darkSurfaceAlt = Color(0xFF1A2E27);
  static const darkInk = Color(0xFFECE6D8);
  static const darkInkMuted = Color(0xFFA6B2AB);
  static const darkOutline = Color(0xFF2A3F37);

  // Sepia
  static const sepiaBackground = Color(0xFFF4E9D3);
  static const sepiaSurface = Color(0xFFFAF2E2);
  static const sepiaSurfaceAlt = Color(0xFFEDDFC2);
  static const sepiaInk = Color(0xFF3F3220);
  static const sepiaInkMuted = Color(0xFF6E5C3C); // 4.5:1+ on every sepia surface
  static const sepiaOutline = Color(0xFFDCC9A4);
}
