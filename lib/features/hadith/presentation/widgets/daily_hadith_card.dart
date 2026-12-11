import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../hadith_providers.dart';
import 'hadith_card.dart';

/// Today's hadith (the Hadith tab of the dashboard's Daily Inspiration).
/// Shows a short note until the Hadith database is ready – it is unpacked in
/// the background on first use.
class DailyHadithBody extends ConsumerWidget {
  const DailyHadithBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hadith = ref.watch(dailyHadithProvider).value;
    final repo = ref.watch(hadithRepositoryProvider).value;
    final l10n = AppLocalizations.of(context);
    if (hadith == null || repo == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(l10n.hadithPreparing, style: Theme.of(context).textTheme.bodySmall),
      );
    }
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final display = ref.watch(hadithDisplayProvider);
    final translation = display.showTamil(lang) && hadith.textTa.isNotEmpty ? ('ta', hadith.textTa) : ('en', hadith.textEn);
    final reading = context.reading;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push(Routes.hadithBook(hadith.collection, hadith.book, focus: hadith.key)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hadith.textAr,
            textDirection: TextDirection.rtl,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 18, height: 1.8, color: reading.arabicInk),
          ),
          const SizedBox(height: 8),
          Text(
            translation.$2,
            maxLines: 5,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.translation(color: reading.translationInk, languageCode: translation.$1, fontSize: 14.5),
          ),
          const SizedBox(height: 10),
          Text(
            '${hadithReference(l10n, repo.collection(hadith.collection), hadith, lang)} · ${hadithInBook(l10n, hadith)}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
