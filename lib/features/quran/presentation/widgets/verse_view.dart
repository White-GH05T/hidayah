import 'package:flutter/material.dart';

import '../../../learning/presentation/pronunciation_guide.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/verse_number_badge.dart';
import '../../../finger_reading/presentation/widgets/highlightable_arabic_text.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/entities/tajweed.dart';
import '../controllers/reading_preferences.dart';
import 'arabic_spans.dart';

/// Language labels for translations, each written in its own language.
const translationLabels = {'en': 'English', 'ta': 'தமிழ்'};

/// One verse in the reader: markers (juz / hizb / page / ruku / sajdah),
/// the Arabic in the chosen style, then the selected translations.
class VerseView extends StatelessWidget {
  const VerseView({
    super.key,
    required this.verse,
    required this.preferences,
    required this.onTap,
    this.markers = const [],
    this.bookmarkColor,
    this.highlightColor,
    this.wordHighlight,
    this.wordHighlightColor,
    this.tajweed,
    this.showTranslations = true,
    this.transliteration,
  });

  final Verse verse;
  final ReadingPreferences preferences;
  final VoidCallback? onTap;
  final List<String> markers;
  final Color? bookmarkColor;

  /// Background for the whole verse (recitation, search jump, finger).
  final Color? highlightColor;

  /// Word under the reader's finger (offsets in the displayed Arabic).
  final TextRange? wordHighlight;
  final Color? wordHighlightColor;
  final List<TajweedSpan>? tajweed;
  final bool showTranslations;

  /// Latin word transliteration, shown as the pronunciation guide.
  final String? transliteration;

  bool get highlighted => highlightColor != null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = context.reading;
    final l10n = AppLocalizations.of(context);
    final p = preferences;
    final minimal = p.layout == ReadingLayout.minimal;
    final arabic = verse.arabic(p.arabicStyle.script);

    final arabicText = HighlightableArabicText(
      span: arabicSpan(arabic, tajweed: tajweed, brightness: theme.brightness),
      segments: [VerseSegment(verse.ayah, 0, arabic.length)],
      highlights: [
        if (wordHighlight case final w? when wordHighlightColor != null) (w, wordHighlightColor!),
      ],
      style: AppTypography.quran(
        color: reading.arabicInk,
        fontSize: p.arabicFontSize,
        fontFamily: p.arabicStyle.fontFamily,
        height: p.lineHeight,
      ),
    );

    return Semantics(
      container: true,
      label: '${l10n.verseNumber(verse.ayah)}${bookmarkColor != null ? ', ${l10n.bookmarked}' : ''}',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        color: highlightColor ?? Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(minimal ? 28 : 20, p.verseSpacing, minimal ? 28 : 20, p.verseSpacing),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!minimal)
                  Row(
                    children: [
                      VerseNumberBadge(number: verse.ayah),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            for (final m in markers) _MarkerChip(label: m),
                            if (verse.sajdah != null) _MarkerChip(label: '۩ ${l10n.sajdah}', emphasised: true),
                          ],
                        ),
                      ),
                      if (bookmarkColor != null)
                        Icon(Icons.bookmark_rounded, color: bookmarkColor, size: 22, semanticLabel: l10n.bookmarked),
                    ],
                  ),
                if (!minimal) SizedBox(height: p.verseSpacing / 2 + 4),
                if (minimal)
                  Row(
                    children: [
                      Text(
                        '${verse.ayah}',
                        style: theme.textTheme.labelSmall?.copyWith(color: reading.accent, letterSpacing: 0),
                      ),
                      if (verse.sajdah != null) Text('  ۩', style: TextStyle(color: reading.accent)),
                      const Spacer(),
                      if (bookmarkColor != null) Icon(Icons.bookmark_rounded, color: bookmarkColor, size: 16),
                    ],
                  ),
                arabicText,
                if (transliteration != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: PronunciationGuideText(transliteration, fontSize: p.translationFontSize - 1),
                  ),
                if (showTranslations)
                  for (final lang in p.translationMode.languages.toList()..sort())
                    if (verse.translations[lang] case final t?)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: VerseTranslationText(
                          text: t.text,
                          language: lang,
                          fontSize: p.translationFontSize,
                          showLabel: !minimal,
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MarkerChip extends StatelessWidget {
  const _MarkerChip({required this.label, this.emphasised = false});

  final String label;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final reading = context.reading;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: emphasised ? reading.verseHighlight : reading.surfaceAlt,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: reading.accent,
              letterSpacing: 0.3,
              fontSize: 11,
            ),
      ),
    );
  }
}

/// Translation with footnote references ("[98]") shown as small superscripts.
class VerseTranslationText extends StatelessWidget {
  const VerseTranslationText({
    super.key,
    required this.text,
    required this.language,
    required this.fontSize,
    this.showLabel = true,
  });

  final String text;
  final String language;
  final double fontSize;
  final bool showLabel;

  static final _marker = RegExp(r'\[(\d+)\]');

  @override
  Widget build(BuildContext context) {
    final reading = context.reading;
    final base = AppTypography.translation(color: reading.translationInk, languageCode: language, fontSize: fontSize);
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _marker.allMatches(text)) {
      spans.add(TextSpan(text: text.substring(last, m.start)));
      spans.add(TextSpan(
        text: m.group(1),
        style: base.copyWith(
          fontSize: fontSize * 0.62,
          color: reading.accent,
          fontFeatures: const [FontFeature.superscripts()],
        ),
      ));
      last = m.end;
    }
    spans.add(TextSpan(text: text.substring(last)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showLabel) ...[
          Text(
            translationLabels[language]!.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: reading.accent, fontSize: 10.5),
          ),
          const SizedBox(height: 2),
        ],
        Text.rich(TextSpan(children: spans), style: base, locale: Locale(language)),
      ],
    );
  }
}
