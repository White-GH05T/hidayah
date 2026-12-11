import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/quran_entities.dart';
import '../controllers/quran_providers.dart';

/// Resume card: surah, verse and position through the whole Quran.
class ContinueReadingCard extends ConsumerWidget {
  const ContinueReadingCard({super.key, required this.position, this.compact = false});

  final VerseRef position;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final repo = ref.watch(quranRepositoryProvider);
    final surah = repo.surah(position.surah);
    final progress = repo.verseId(position) / quranVerseCount;
    final dark = theme.brightness == Brightness.dark;
    final bg = dark ? context.reading.surfaceAlt : theme.colorScheme.primary;
    final fg = dark ? theme.colorScheme.onSurface : theme.colorScheme.onPrimary;
    final accent = dark ? context.reading.accent : AppColors.goldSoft;

    return Semantics(
      button: true,
      label: '${l10n.continueReading}: ${surah.nameTransliterated} ${position.surah}:${position.ayah}',
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(Routes.reader(position.surah, ayah: position.ayah)),
          child: Padding(
            padding: EdgeInsets.all(compact ? 16 : 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.continueReading.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(color: accent)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(surah.nameTransliterated,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleLarge?.copyWith(color: fg)),
                          Text(
                            '${l10n.verseOf(position.ayah, surah.verseCount)} · ${surah.nameEnglish}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(color: fg.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      surah.nameArabic,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 24, color: accent),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: fg.withValues(alpha: 0.15),
                    color: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.quranProgress((progress * 100).toStringAsFixed(1)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(color: fg.withValues(alpha: 0.8)),
                      ),
                    ),
                    Text(l10n.resume, style: theme.textTheme.labelLarge?.copyWith(color: fg)),
                    Icon(Icons.arrow_forward_rounded, size: 18, color: fg),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
