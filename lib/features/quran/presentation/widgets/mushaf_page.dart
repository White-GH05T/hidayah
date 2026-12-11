import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../finger_reading/presentation/widgets/highlightable_arabic_text.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/entities/tajweed.dart';
import '../controllers/reading_preferences.dart';
import 'arabic_spans.dart';

/// Mushaf-inspired page: the verses of one Madani page as continuous,
/// justified Arabic with ayah-end markers, inside a framed page.
///
/// Page boundaries follow the Madani mushaf; line breaks follow the screen
/// width (this is not a page-exact facsimile).
class MushafPage extends StatelessWidget {
  const MushafPage({
    super.key,
    required this.page,
    required this.verses,
    required this.preferences,
    required this.onTapAt,
    this.bismillah,
    this.tajweed = const {},
    this.verseHighlights = const {},
    this.word,
    this.wordColor,
    this.bookmarked = const {},
  });

  final int page;
  final List<Verse> verses;
  final ReadingPreferences preferences;

  /// Called with the global tap position; the reader resolves the verse.
  final ValueChanged<Offset> onTapAt;

  /// Shown above the first verse when the surah starts on this page.
  final String? bismillah;
  final Map<int, List<TajweedSpan>> tajweed;

  /// ayah -> background colour.
  final Map<int, Color> verseHighlights;

  /// (ayah, word range within that verse's Arabic).
  final (int, TextRange)? word;
  final Color? wordColor;
  final Set<int> bookmarked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = context.reading;
    final l10n = AppLocalizations.of(context);
    final p = preferences;
    final script = p.arabicStyle.script;

    final children = <InlineSpan>[];
    final segments = <VerseSegment>[];
    final highlights = <(TextRange, Color)>[];
    var offset = 0;
    for (final v in verses) {
      final text = v.arabic(script);
      final start = offset;
      children.add(arabicSpan(text, tajweed: p.tajweedActive ? tajweed[v.ayah] : null, brightness: theme.brightness));
      offset += text.length;
      // U+06DD ARABIC END OF AYAH encloses the following digits.
      final marker = ' ۝${arabicIndicDigits(v.ayah)} ';
      children.add(TextSpan(
        text: marker,
        style: TextStyle(color: bookmarked.contains(v.ayah) ? reading.accent : reading.verseHighlightBorder),
      ));
      offset += marker.length;
      segments.add(VerseSegment(v.ayah, start, offset));
      if (verseHighlights[v.ayah] case final c?) highlights.add((TextRange(start: start, end: offset - 1), c));
      if (word case (final ayah, final range) when ayah == v.ayah && wordColor != null) {
        highlights.add((TextRange(start: start + range.start, end: start + range.end), wordColor!));
      }
    }

    final first = verses.first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: reading.verseHighlightBorder.withValues(alpha: 0.55), width: 1.2),
        ),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: reading.verseHighlightBorder.withValues(alpha: 0.25)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Text(l10n.juzNumber(first.juz), style: theme.textTheme.labelSmall?.copyWith(color: reading.accent)),
                      const Spacer(),
                      Text(l10n.hizbQuarter(first.hizb, first.quarterInHizb),
                          style: theme.textTheme.labelSmall?.copyWith(color: reading.accent)),
                    ],
                  ),
                  if (bismillah != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        bismillah!,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: AppTypography.quran(
                          color: reading.arabicInk,
                          fontSize: p.arabicFontSize * 0.92,
                          fontFamily: p.arabicStyle.fontFamily,
                          height: p.lineHeight,
                        ),
                      ),
                    ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapUp: (d) => onTapAt(d.globalPosition),
                    child: HighlightableArabicText(
                      span: TextSpan(children: children),
                      segments: segments,
                      highlights: highlights,
                      textAlign: TextAlign.justify,
                      style: AppTypography.quran(
                        color: reading.arabicInk,
                        fontSize: p.arabicFontSize,
                        fontFamily: p.arabicStyle.fontFamily,
                        height: p.lineHeight,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      '$page',
                      style: theme.textTheme.labelMedium?.copyWith(color: reading.accent),
                      semanticsLabel: l10n.pageNumber(page),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
