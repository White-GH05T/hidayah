import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/brand_logo.dart';
import '../../../../shared/widgets/geometric_pattern.dart';
import '../../../prayer_times/domain/prayer_calculator.dart';
import '../widgets/daily_inspiration_card.dart';
import '../../../prayer_times/domain/prayer_models.dart';
import '../../../prayer_times/presentation/controllers/prayer_providers.dart';
import '../../../prayer_times/presentation/widgets/next_prayer_card.dart';
import '../../../prayer_times/presentation/widgets/prayer_labels.dart';
import '../../../quran/presentation/controllers/quran_providers.dart';
import '../../../quran/presentation/widgets/continue_reading_card.dart';

/// Dashboard. Each module tile is wired up as its phase lands; cards that
/// need real data (prayer times, daily progress) are not shown with
/// placeholder values before that data exists.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lastRead = ref.watch(lastReadProvider);
    final prayerConfig = ref.watch(prayerConfigProvider);
    final lang = Localizations.localeOf(context).languageCode;
    final now = ref.watch(clockProvider)();
    final localToday = prayerConfig == null
        ? DateTime(now.year, now.month, now.day)
        : ref.watch(prayerCalculatorProvider).localDate(now, prayerConfig.$1);
    final hijri = HijriDate.from(
      localToday,
      adjustment: ref.watch(prayerSettingsProvider).hijriAdjustment,
    );
    final today = prayerConfig == null
        ? null
        : ref.watch(prayerDayProvider(localToday));

    final modules = <(IconData, String, String?)>[
      (Icons.menu_book_rounded, l10n.moduleQuran, Routes.quran),
      (Icons.bookmarks_outlined, l10n.bookmarksTitle, Routes.bookmarks),
      (Icons.access_time_rounded, l10n.modulePrayerTimes, Routes.prayer),
      (Icons.explore_outlined, l10n.moduleQibla, Routes.qibla),
      (Icons.volunteer_activism_outlined, l10n.moduleDuaDiary, Routes.duas),
      (Icons.sticky_note_2_outlined, l10n.moduleNotes, Routes.notes),
      (Icons.alarm_rounded, l10n.remindersTitle, Routes.reminders),
      (Icons.record_voice_over_outlined, l10n.moduleTajweed, Routes.tajweed),
      (Icons.translate_rounded, l10n.moduleArabicCoach, Routes.coach),
      (Icons.auto_stories_outlined, l10n.moduleHadith, Routes.hadith),
      (Icons.podcasts_rounded, l10n.moduleBayan, Routes.bayan),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: GeometricPatternBackground(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 8, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const BrandLogo(symbolSize: 40, showTagline: false),
                          const Spacer(),
                          IconButton(
                            tooltip: l10n.search,
                            onPressed: () => context.push(Routes.search),
                            icon: const Icon(Icons.search_rounded),
                          ),
                          IconButton(
                            tooltip: l10n.settingsTitle,
                            onPressed: () => context.push(Routes.settings),
                            icon: const Icon(Icons.settings_outlined),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(
                        l10n.homeGreeting,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        hijri.format(lang),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: context.reading.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            sliver: SliverToBoxAdapter(
              child: prayerConfig == null || today == null
                  ? _IntroCard(
                      title: l10n.prayerSetupTitle,
                      body: l10n.prayerSetupShort,
                      subtle: true,
                      icon: Icons.access_time_rounded,
                      onTap: () => context.push(Routes.prayer),
                    )
                  : Column(
                      children: [
                        NextPrayerCard(
                          compact: true,
                          onTap: () => context.push(Routes.prayer),
                        ),
                        const SizedBox(height: 8),
                        _TodayStrip(day: today),
                      ],
                    ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: lastRead != null
                  ? ContinueReadingCard(position: lastRead)
                  : _IntroCard(
                      title: l10n.startReadingTitle,
                      body: l10n.startReadingBody,
                      onTap: () => context.push(Routes.quran),
                    ),
            ),
          ),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
            sliver: SliverToBoxAdapter(child: TodayProgressCard()),
          ),
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 0),
            sliver: SliverToBoxAdapter(child: DailyInspirationCard()),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            sliver: SliverToBoxAdapter(
              child: _IntroCard(
                title: l10n.revisitIntroTitle,
                body: l10n.revisitIntroBody,
                subtle: true,
                onTap: () => context.push(Routes.onboardingReplay),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            sliver: SliverToBoxAdapter(
              child: Text(
                l10n.quickAccess.toUpperCase(),
                style: theme.textTheme.labelSmall,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 140,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent: 136,
              ),
              itemCount: modules.length,
              itemBuilder: (context, i) {
                final (icon, label, route) = modules[i];
                return _ModuleTile(
                  icon: icon,
                  label: label,
                  onTap: route == null ? null : () => context.push(route),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({
    required this.title,
    required this.body,
    required this.onTap,
    this.subtle = false,
    this.icon,
  });

  final String title;
  final String body;
  final VoidCallback onTap;

  /// Outlined surface instead of the filled brand colour.
  final bool subtle;

  /// Shown instead of the Quranic "ٱقْرَأْ" ornament (used on Quran cards).
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final filled = !subtle && !dark;
    final bg = subtle
        ? theme.colorScheme.surface
        : dark
        ? context.reading.surfaceAlt
        : theme.colorScheme.primary;
    final fg = filled
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: subtle
            ? BorderSide(color: theme.colorScheme.outline)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (icon != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Icon(
                          icon,
                          color: filled
                              ? AppColors.goldSoft
                              : context.reading.accent,
                          size: 30,
                        ),
                      )
                    else
                      Text(
                        'ٱقْرَأْ',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: AppFonts.quranArabic,
                          fontSize: 30,
                          height: 1.6,
                          color: filled
                              ? AppColors.goldSoft
                              : context.reading.accent,
                        ),
                      ),
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(color: fg),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: fg.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.arrow_forward_rounded, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModuleTile extends StatelessWidget {
  const _ModuleTile({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;

  /// Null while the module is not available yet.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;

    return Semantics(
      button: true,
      label: onTap == null ? '$label, ${l10n.comingSoon}' : label,
      excludeSemantics: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap:
              onTap ??
              () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(l10n.moduleComingSoon(label))),
                ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: reading.surfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: reading.accent),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onTap == null)
                  Text(
                    l10n.comingSoon,
                    style: theme.textTheme.bodySmall?.copyWith(fontSize: 10.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Today's five prayers in one compact row.
class _TodayStrip extends StatelessWidget {
  const _TodayStrip({required this.day});

  final PrayerDay day;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            for (final p in PrayerName.prayers)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      prayerLabel(l10n, p),
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatPrayerTimeCompact(context, day[p]),
                      style: theme.textTheme.labelMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
