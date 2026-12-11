import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

/// Quranic Arabic. Always right-to-left, always in a Quran font, and always
/// rendered exactly as delivered – this widget never transforms the text.
class QuranText extends StatelessWidget {
  const QuranText(this.text, {super.key, this.fontSize = 30, this.textAlign = TextAlign.center});

  final String text;
  final double fontSize;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textDirection: TextDirection.rtl,
      textAlign: textAlign,
      locale: const Locale('ar'),
      style: AppTypography.quran(color: context.reading.arabicInk, fontSize: fontSize),
    );
  }
}

/// A translation, visually distinct from the Arabic and labelled with its
/// language so it is never mistaken for the Quran itself.
class TranslationText extends StatelessWidget {
  const TranslationText({
    super.key,
    required this.text,
    required this.languageCode,
    this.label,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final String languageCode;
  final String? label;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = context.reading;
    return Column(
      crossAxisAlignment: switch (textAlign) {
        TextAlign.center => CrossAxisAlignment.center,
        _ => CrossAxisAlignment.start,
      },
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              label!.toUpperCase(),
              style: theme.textTheme.labelSmall?.copyWith(color: reading.accent),
            ),
          ),
        Text(
          text,
          textAlign: textAlign,
          locale: Locale(languageCode),
          textDirection: TextDirection.ltr,
          style: AppTypography.translation(color: reading.translationInk, languageCode: languageCode),
        ),
      ],
    );
  }
}
