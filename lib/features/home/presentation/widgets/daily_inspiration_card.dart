import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../hadith/presentation/widgets/daily_hadith_card.dart';
import '../../../learning/presentation/learning_providers.dart';
import '../../../prayer_times/presentation/controllers/prayer_providers.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/presentation/controllers/quran_providers.dart';
import '../../../quran/presentation/widgets/verse_view.dart';

enum _Tab { verse, hadith, dua }

/// The same entry for everyone on a given day, cycling through [count].
int dailyIndex(DateTime date, int count, {int salt = 0}) {
  final day = DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  return ((day + salt) * 31) % count;
}

/// Daily Quran verse, hadith and Quranic dua in one card.
class DailyInspirationCard extends ConsumerStatefulWidget {
  const DailyInspirationCard({super.key});

  @override
  ConsumerState<DailyInspirationCard> createState() => _DailyInspirationCardState();
}

class _DailyInspirationCardState extends ConsumerState<DailyInspirationCard> {
  _Tab _tab = _Tab.verse;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final content = ref.watch(learningContentProvider);
    final now = ref.watch(clockProvider)();

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.dailyInspiration.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: reading.accent)),
            const SizedBox(height: 10),
            SegmentedButton<_Tab>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: _Tab.verse, label: Text(l10n.dailyVerse)),
                ButtonSegment(value: _Tab.hadith, label: Text(l10n.moduleHadith)),
                ButtonSegment(value: _Tab.dua, label: Text(l10n.dailyDua)),
              ],
              selected: {_tab},
              onSelectionChanged: (s) => setState(() => _tab = s.first),
            ),
            const SizedBox(height: 14),
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
              child: switch (_tab) {
                _Tab.verse when content.dailyVerses.isNotEmpty => _DailyVerse(
                    key: const ValueKey('verse'),
                    ref_: content.dailyVerses[dailyIndex(now, content.dailyVerses.length)],
                  ),
                _Tab.dua when content.dailyDuas.isNotEmpty => _DailyVerse(
                    key: const ValueKey('dua'),
                    ref_: content.dailyDuas[dailyIndex(now, content.dailyDuas.length, salt: 17)],
                  ),
                _Tab.hadith => const DailyHadithBody(key: ValueKey('hadith')),
                _ => const SizedBox.shrink(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyVerse extends ConsumerWidget {
  const _DailyVerse({super.key, required this.ref_});

  final (int, int) ref_;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode == 'ta' ? 'ta' : 'en';
    final repo = ref.watch(quranRepositoryProvider);
    final (s, a) = ref_;
    final verse = repo.verse(VerseRef(s, a), languages: {lang});
    final reading = context.reading;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => context.push(Routes.reader(s, ayah: a, highlight: true)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            verse.textUthmani,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            locale: const Locale('ar'),
            style: AppTypography.quran(color: reading.arabicInk, fontSize: 24),
          ),
          if (verse.translations[lang] case final t?)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: VerseTranslationText(text: t.text, language: lang, fontSize: 14.5, showLabel: false),
            ),
          const SizedBox(height: 8),
          Text('${repo.surah(s).nameTransliterated} $s:$a', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Reading and learning today; shown once there is something to show.
class TodayProgressCard extends ConsumerWidget {
  const TodayProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = ref.watch(readingStatsProvider);
    final learning = ref.watch(learningSummaryProvider);
    if (reading.isEmpty && learning.isEmpty) return const SizedBox.shrink();
    final minutes = (reading.secondsToday / 60).floor();

    Widget stat(IconData icon, String value, String label) => Expanded(
          child: Semantics(
            label: '$value $label',
            excludeSemantics: true,
            child: Column(
              children: [
                Icon(icon, color: context.reading.accent, size: 22),
                const SizedBox(height: 4),
                Text(value, style: theme.textTheme.titleLarge),
                Text(label, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
              ],
            ),
          ),
        );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(l10n.todayProgress.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: context.reading.accent)),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                stat(Icons.menu_book_outlined, '${reading.versesToday}', l10n.statVersesToday),
                stat(Icons.timer_outlined, '$minutes', l10n.statMinutesToday),
                stat(Icons.local_fire_department_outlined, '${reading.streakDays}', l10n.statReadingStreak),
              ],
            ),
            if (!learning.isEmpty)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Icon(Icons.school_outlined, color: context.reading.accent),
                title: Text(l10n.learningProgressTitle),
                subtitle: Text(
                  '${l10n.learnedToday(learning.today)} · ${l10n.learningStreak(learning.streakDays)} · '
                  '${l10n.learnedTotal(learning.completed)}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(Routes.coach),
              ),
          ],
        ),
      ),
    );
  }
}
