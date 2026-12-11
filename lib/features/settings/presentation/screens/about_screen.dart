import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/brand_logo.dart';
import '../../../../shared/widgets/geometric_pattern.dart';
import '../../../hadith/presentation/hadith_providers.dart';
import '../../../learning/presentation/learning_providers.dart';
import '../../../onboarding/presentation/controllers/intro_providers.dart';
import '../../../quran/presentation/controllers/quran_providers.dart';

/// About + sources. Source attribution is read from the bundled data files so
/// it always matches the content actually shipped.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final recitation = ref.watch(introContentProvider).value?.attribution;
    final q = ref.watch(quranSourcesProvider);
    final hadith = ref.watch(hadithRepositoryProvider).value;
    final learning = ref.watch(learningContentProvider);

    Widget source(String title, List<String> lines) => Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: context.reading.accent,
            ),
          ),
          const SizedBox(height: 4),
          for (final l in lines) Text(l, style: theme.textTheme.bodyMedium),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutTitle)),
      // One selectable region for the whole page (copyable source details)
      // rather than a focusable text field per line.
      body: SelectionArea(
        child: ListView(
          children: [
            GeometricPatternBackground(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 36,
                  horizontal: 24,
                ),
                child: Column(
                  children: [
                    const BrandLogo(
                      layout: BrandLogoLayout.stacked,
                      symbolSize: 88,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.aboutMission,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.version(AppInfo.version),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.sourcesTitle.toUpperCase(),
                    style: theme.textTheme.labelSmall,
                  ),
                  const SizedBox(height: 16),
                  source(l10n.sourceQuranText, [
                    '${q.arabicSource} – ${q.arabicEdition}',
                    q.arabicLicense,
                    q.arabicUrl,
                    l10n.sourceMetadata,
                  ]),
                  source(l10n.sourceTranslations, [
                    for (final t in q.translations)
                      '${t.title} (v${t.version}) – ${t.translator} – ${t.source}',
                  ]),
                  if (recitation != null)
                    source(l10n.sourceRecitation, [
                      '${recitation.reciter} – ${recitation.recitationSource}',
                      recitation.recitationUrl,
                    ]),
                  source(l10n.sourcePrayerData, const [
                    'Adhan (Dart) – prayer-time calculation, MIT licence',
                    'Hijri dates – Umm al-Qura calendar (hijri package)',
                    'Cities – GeoNames, CC BY 4.0 (geonames.org)',
                    'Qibla – great-circle bearing to the Kaaba (21.4225° N, 39.8262° E)',
                  ]),
                  if (hadith != null)
                    source(l10n.sourceHadith, [
                      for (final c in hadith.collections())
                        '${c.nameEn} – English: ${c.translatorEn}; Tamil: ${c.translatorTa ?? l10n.translatorNotNamed}',
                      '${hadith.sources().source} (${hadith.sources().url}), ${hadith.sources().commit.substring(0, 12)}',
                      hadith.sources().license,
                    ]),
                  source(l10n.sourceWordAudio, [
                  '${learning.wordAudio.source} – ${learning.wordAudio.sourceUrl}',
                  learning.wordAudio.audioBase,
                ]),
                source(l10n.sourceLearning, [
                    learning.tajweedReview.note,
                    learning.coach.review.note,
                    learning.bayanReview.note,
                  ]),
                  if (q.tajweedSource != null)
                    source(l10n.tajweedLegend, [
                      q.tajweedSource!,
                      q.tajweedUrl ?? '',
                    ]),
                  source(l10n.sourceFonts, const [
                    'Amiri Quran – The Amiri Project Authors (SIL OFL 1.1)',
                    'Scheherazade New – SIL Global (SIL OFL 1.1)',
                    'Noto Sans, Noto Sans Tamil, Noto Naskh Arabic – The Noto Project Authors (SIL OFL 1.1)',
                  ]),
                  Text(
                    l10n.translationNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.contentVersion(q.contentVersion),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 20),
                  // Required verbatim by the Tanzil licence.
                  Text(
                    q.arabicNotice.replaceAll('#', '').trim(),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
