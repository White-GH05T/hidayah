import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../settings/presentation/controllers/settings_controllers.dart';
import '../../domain/entities/quran_entities.dart';
import '../controllers/quran_providers.dart';
import '../controllers/reading_preferences.dart';
import 'tajweed_legend_sheet.dart';

Future<void> showReadingSettingsSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const ReadingSettingsSheet(),
    );

/// Reading customisation: Arabic style, translations, sizes, spacing, theme.
class ReadingSettingsSheet extends ConsumerWidget {
  const ReadingSettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(readingPreferencesProvider);
    final controller = ref.read(readingPreferencesProvider.notifier);
    // Preview uses a real verse from the database (Al-Fatiha 1:2).
    final sample = ref.watch(quranRepositoryProvider).verse(const VerseRef(1, 2));

    Widget heading(String text) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(text.toUpperCase(), style: theme.textTheme.labelSmall),
        );

    Widget slider({
      required String label,
      required double value,
      required ({double min, double max}) range,
      required ValueChanged<double> onChanged,
      int? divisions,
      String Function(double)? format,
    }) =>
        Row(
          children: [
            SizedBox(width: 120, child: Text(label, style: theme.textTheme.bodyMedium)),
            Expanded(
              child: Slider(
                value: value,
                min: range.min,
                max: range.max,
                divisions: divisions,
                label: format?.call(value) ?? value.round().toString(),
                onChanged: onChanged,
              ),
            ),
            SizedBox(
              width: 36,
              child: Text(format?.call(value) ?? value.round().toString(),
                  textAlign: TextAlign.end, style: theme.textTheme.labelMedium),
            ),
          ],
        );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text(l10n.readingSettingsTitle, style: theme.textTheme.titleLarge),
          heading(l10n.layoutTitle),
          SegmentedButton<ReadingLayout>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: ReadingLayout.verseByVerse,
                icon: const Icon(Icons.view_agenda_outlined),
                label: Text(l10n.layoutVerses),
              ),
              ButtonSegment(
                value: ReadingLayout.mushaf,
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(l10n.layoutMushaf),
              ),
              ButtonSegment(
                value: ReadingLayout.minimal,
                icon: const Icon(Icons.notes_rounded),
                label: Text(l10n.layoutMinimal),
              ),
            ],
            selected: {prefs.layout},
            onSelectionChanged: (s) => controller.update((p) => p.copyWith(layout: s.first)),
          ),
          if (prefs.layout == ReadingLayout.mushaf)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
              child: Text(l10n.layoutMushafNote, style: theme.textTheme.bodySmall),
            ),
          heading(l10n.arabicStyleTitle),
          for (final style in ArabicStyle.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _StyleOption(
                selected: prefs.arabicStyle == style,
                title: _styleName(l10n, style),
                subtitle: _styleDescription(l10n, style),
                preview: sample.arabic(style.script),
                fontFamily: style.fontFamily,
                onTap: () => controller.update((p) => p.copyWith(arabicStyle: style)),
              ),
            ),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(l10n.tajweedColours),
            subtitle: Text(prefs.arabicStyle.script == ArabicScript.uthmani
                ? l10n.tajweedColoursBody
                : l10n.tajweedUthmaniOnly),
            value: prefs.tajweed,
            onChanged: (v) => controller.update((p) => p.copyWith(tajweed: v)),
            secondary: IconButton(
              tooltip: l10n.tajweedLegend,
              onPressed: () => showTajweedLegend(context),
              icon: const Icon(Icons.palette_outlined),
            ),
          ),
          heading(l10n.translationTitle),
          SegmentedButton<TranslationMode>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: TranslationMode.arabicOnly, label: Text(l10n.modeArabicOnly)),
              const ButtonSegment(value: TranslationMode.english, label: Text('+ EN')),
              const ButtonSegment(value: TranslationMode.tamil, label: Text('+ தமிழ்')),
              ButtonSegment(value: TranslationMode.englishAndTamil, label: Text(l10n.modeAll)),
            ],
            selected: {prefs.translationMode},
            onSelectionChanged: (s) => controller.update((p) => p.copyWith(translationMode: s.first)),
          ),
          heading(l10n.textSizeTitle),
          slider(
            label: l10n.arabicSize,
            value: prefs.arabicFontSize,
            range: ReadingPreferences.arabicSizeRange,
            divisions: 15,
            onChanged: (v) => controller.update((p) => p.copyWith(arabicFontSize: v)),
          ),
          slider(
            label: l10n.translationSize,
            value: prefs.translationFontSize,
            range: ReadingPreferences.translationSizeRange,
            divisions: 11,
            onChanged: (v) => controller.update((p) => p.copyWith(translationFontSize: v)),
          ),
          slider(
            label: l10n.lineSpacing,
            value: prefs.lineHeight,
            range: ReadingPreferences.lineHeightRange,
            divisions: 12,
            format: (v) => v.toStringAsFixed(1),
            onChanged: (v) => controller.update((p) => p.copyWith(lineHeight: v)),
          ),
          slider(
            label: l10n.verseSpacing,
            value: prefs.verseSpacing,
            range: ReadingPreferences.verseSpacingRange,
            divisions: 9,
            onChanged: (v) => controller.update((p) => p.copyWith(verseSpacing: v)),
          ),
          heading(l10n.appearanceTitle),
          Consumer(
            builder: (context, ref, _) {
              final appearance = ref.watch(appearanceProvider);
              return SegmentedButton(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: AppAppearance.system, label: Text(l10n.themeSystem)),
                  ButtonSegment(value: AppAppearance.light, label: Text(l10n.themeLight)),
                  ButtonSegment(value: AppAppearance.dark, label: Text(l10n.themeDark)),
                  ButtonSegment(value: AppAppearance.sepia, label: Text(l10n.themeSepia)),
                ],
                selected: {appearance},
                onSelectionChanged: (s) => ref.read(appearanceProvider.notifier).set(s.first),
              );
            },
          ),
          const SizedBox(height: 16),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: controller.reset,
              icon: const Icon(Icons.restart_alt_rounded),
              label: Text(l10n.resetReadingSettings),
            ),
          ),
        ],
      ),
    );
  }
}

String _styleName(AppLocalizations l10n, ArabicStyle s) => switch (s) {
      ArabicStyle.uthmaniAmiri => l10n.styleUthmaniAmiri,
      ArabicStyle.uthmaniScheherazade => l10n.styleUthmaniScheherazade,
      ArabicStyle.naskh => l10n.styleNaskh,
    };

String _styleDescription(AppLocalizations l10n, ArabicStyle s) => switch (s) {
      ArabicStyle.uthmaniAmiri || ArabicStyle.uthmaniScheherazade => l10n.styleUthmaniDescription,
      ArabicStyle.naskh => l10n.styleNaskhDescription,
    };

class _StyleOption extends StatelessWidget {
  const _StyleOption({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.preview,
    required this.fontFamily,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final String preview;
  final String fontFamily;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = context.reading;
    return Semantics(
      selected: selected,
      button: true,
      label: title,
      child: Material(
        color: selected ? reading.verseHighlight : theme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? reading.verseHighlightBorder : theme.colorScheme.outline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
                    if (selected) Icon(Icons.check_circle_rounded, color: reading.accent, size: 20),
                  ],
                ),
                Text(subtitle, style: theme.textTheme.bodySmall),
                ExcludeSemantics(
                  child: Text(
                    preview,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.right,
                    style: AppTypography.quran(color: reading.arabicInk, fontSize: 24, fontFamily: fontFamily, height: 1.9),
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
