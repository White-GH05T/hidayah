import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// The Hidayah symbol: an arch framing a single eight-point guiding star over an
/// open book. Picks the light or dark colourway from the current theme, or a
/// single tint when [monochromeColor] is set.
class BrandSymbol extends StatelessWidget {
  const BrandSymbol({super.key, this.size = 48, this.monochromeColor});

  final double size;
  final Color? monochromeColor;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final mono = monochromeColor;
    return Semantics(
      label: AppInfo.name,
      image: true,
      child: SvgPicture.asset(
        mono != null
            ? BrandAssets.symbolMono
            : dark
                ? BrandAssets.symbolDark
                : BrandAssets.symbolLight,
        width: size,
        height: size,
        colorFilter: mono == null ? null : ColorFilter.mode(mono, BlendMode.srcIn),
      ),
    );
  }
}

enum BrandLogoLayout { horizontal, stacked }

/// Primary logo: symbol + "Hidayah" wordmark + "هداية" + tagline.
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    this.layout = BrandLogoLayout.horizontal,
    this.symbolSize = 56,
    this.showTagline = true,
  });

  final BrandLogoLayout layout;
  final double symbolSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? AppColors.ivory : AppColors.emerald;
    final scale = symbolSize / 56;

    final words = Column(
      crossAxisAlignment: layout == BrandLogoLayout.horizontal
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          AppInfo.name,
          style: TextStyle(
            fontFamily: AppFonts.latin,
            fontSize: 26 * scale,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.4,
            height: 1.1,
            color: ink,
          ),
        ),
        if (showTagline)
          Padding(
            padding: EdgeInsets.only(top: 3 * scale),
            child: Text(
              AppInfo.tagline.toUpperCase(),
              style: TextStyle(
                fontFamily: AppFonts.latin,
                fontSize: 9.5 * scale,
                fontWeight: FontWeight.w600,
                letterSpacing: 2.6 * scale,
                color: AppColors.gold,
              ),
            ),
          ),
      ],
    );

    return Semantics(
      label: AppInfo.fullName,
      container: true,
      excludeSemantics: true,
      child: layout == BrandLogoLayout.horizontal
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrandSymbol(size: symbolSize),
                SizedBox(width: 12 * scale),
                words,
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BrandSymbol(size: symbolSize),
                SizedBox(height: 14 * scale),
                words,
                SizedBox(height: 6 * scale),
                Text(
                  AppInfo.nameArabic,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    fontFamily: AppFonts.uiArabic,
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
    );
  }
}
