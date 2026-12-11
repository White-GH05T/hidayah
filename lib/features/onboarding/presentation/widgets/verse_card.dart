import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/quran_text.dart';
import '../../../../shared/widgets/verse_number_badge.dart';
import '../../domain/entities/intro_content.dart';

/// One verse: number medallion, Arabic, then labelled translations.
/// Tapping recites the verse; [isActive] highlights it during recitation.
class VerseCard extends StatelessWidget {
  const VerseCard({
    super.key,
    required this.verse,
    required this.isActive,
    required this.onTap,
    required this.translationLabels,
  });

  final IntroVerse verse;
  final bool isActive;
  final VoidCallback onTap;

  /// Language code -> label shown above that translation.
  final Map<String, String> translationLabels;

  @override
  Widget build(BuildContext context) {
    final reading = context.reading;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320);

    return Semantics(
      button: true,
      selected: isActive,
      label: l10n.playVerse(verse.ayah),
      child: AnimatedContainer(
        duration: duration,
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: isActive ? reading.verseHighlight : theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: isActive ? reading.verseHighlightBorder : theme.colorScheme.outline,
            width: isActive ? 1.5 : 1,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      VerseNumberBadge(number: verse.ayah, active: isActive),
                      const SizedBox(width: 10),
                      Text(
                        l10n.verseNumber(verse.ayah),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const Spacer(),
                      AnimatedOpacity(
                        duration: duration,
                        opacity: isActive ? 1 : 0.55,
                        child: Icon(
                          isActive ? Icons.graphic_eq_rounded : Icons.play_circle_outline_rounded,
                          color: reading.accent,
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ExcludeSemantics(child: QuranText(verse.arabic, fontSize: 30)),
                  const SizedBox(height: 10),
                  for (final entry in translationLabels.entries)
                    if (verse.translations[entry.key] case final text?)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: TranslationText(
                          text: text,
                          languageCode: entry.key,
                          label: entry.value,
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
