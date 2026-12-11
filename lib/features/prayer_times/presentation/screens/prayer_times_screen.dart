import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/geometric_pattern.dart';
import '../../domain/prayer_calculator.dart';
import '../../domain/prayer_models.dart';
import '../controllers/prayer_providers.dart';
import '../widgets/next_prayer_card.dart';
import '../widgets/prayer_labels.dart';
import 'location_setup.dart';

/// Today's prayer times for the configured location and method.
class PrayerTimesScreen extends ConsumerWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final config = ref.watch(prayerConfigProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.modulePrayerTimes),
        actions: [
          IconButton(
            tooltip: l10n.moduleQibla,
            onPressed: () => context.push(Routes.qibla),
            icon: const Icon(Icons.explore_outlined),
          ),
          IconButton(
            tooltip: l10n.prayerSettings,
            onPressed: () => context.push(Routes.prayerSettings),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      body: config == null ? const PrayerSetupView() : _Today(location: config.$1, settings: config.$2),
    );
  }
}

class _Today extends ConsumerWidget {
  const _Today({required this.location, required this.settings});

  final SavedLocation location;
  final PrayerSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final lang = Localizations.localeOf(context).languageCode;
    final now = ref.watch(clockProvider)();
    final calc = ref.watch(prayerCalculatorProvider);
    final today = calc.localDate(now, location);
    final day = ref.watch(prayerDayProvider(today))!;
    final current = calc.current(tz.TZDateTime.from(now, tz.getLocation(location.timezone)), day);
    final alerts = ref.watch(prayerAlertsProvider);
    final hijri = HijriDate.from(today, adjustment: settings.hijriAdjustment);
    final deviceZone = tz.local.name;

    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        GeometricPatternBackground(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.push(Routes.prayerLocation),
                  child: Row(
                    children: [
                      Icon(location.source == LocationSource.gps ? Icons.my_location_rounded : Icons.location_city_rounded,
                          size: 18, color: reading.accent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(location.label, style: theme.textTheme.titleMedium, maxLines: 2),
                      ),
                      const Icon(Icons.edit_location_alt_outlined, size: 20),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${DateFormat.yMMMMEEEEd(Localizations.localeOf(context).toLanguageTag()).format(today)} · ${hijri.format(lang)}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 16),
                NextPrayerCard(onTap: null),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Card(
            child: Column(
              children: [
                for (final p in PrayerName.values)
                  _PrayerRow(
                    prayer: p,
                    time: formatPrayerTime(context, day[p]),
                    isCurrent: current == p,
                    alertOn: alerts.isOn(p),
                    onToggleAlert: p.isPrayer ? (on) => togglePrayerAlert(context, ref, p, on) : null,
                  ),
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Text(
            [
              l10n.calculatedWith(methodLabel(l10n, settings.method!)),
              if (settings.asr == AsrMethod.hanafi) l10n.asrHanafi,
              if (location.timezone != deviceZone) l10n.timesInZone(location.timezone),
            ].join(' · '),
            style: theme.textTheme.bodySmall,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(Routes.prayerMonth),
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: Text(l10n.monthlyTimetable),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push(Routes.qibla),
                  icon: const Icon(Icons.explore_outlined),
                  label: Text(l10n.moduleQibla),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text(l10n.prayerAccuracyNote, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
        ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayer,
    required this.time,
    required this.isCurrent,
    required this.alertOn,
    required this.onToggleAlert,
  });

  final PrayerName prayer;
  final String time;
  final bool isCurrent;
  final bool alertOn;
  final ValueChanged<bool>? onToggleAlert;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    return Container(
      color: isCurrent ? reading.verseHighlight : null,
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 4),
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(
            child: Text(
              prayerLabel(l10n, prayer),
              style: theme.textTheme.titleMedium?.copyWith(
                color: prayer.isPrayer ? null : theme.colorScheme.onSurfaceVariant,
                fontWeight: isCurrent ? FontWeight.w700 : null,
              ),
            ),
          ),
          Text(
            time,
            style: theme.textTheme.titleMedium?.copyWith(
              fontFeatures: const [FontFeature.tabularFigures()],
              color: prayer.isPrayer ? null : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(
            width: 48,
            child: onToggleAlert == null
                ? null
                : IconButton(
                    tooltip: alertOn ? l10n.alertOnFor(prayerLabel(l10n, prayer)) : l10n.alertOffFor(prayerLabel(l10n, prayer)),
                    onPressed: () => onToggleAlert!(!alertOn),
                    icon: Icon(
                      alertOn ? Icons.notifications_active_rounded : Icons.notifications_off_outlined,
                      color: alertOn ? reading.accent : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Turns a prayer alert on/off, asking for notification permission first.
Future<void> togglePrayerAlert(BuildContext context, WidgetRef ref, PrayerName prayer, bool on) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  if (on) {
    final granted = await ref.read(notificationServiceProvider).requestPermission(exactAlarms: true);
    if (!granted) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.notificationPermissionDenied)));
      return;
    }
  }
  await ref.read(prayerAlertsProvider.notifier).update((a) => a.copyWith(
        enabled: on ? {...a.enabled, prayer} : ({...a.enabled}..remove(prayer)),
      ));
  await ref.read(notificationSchedulerProvider).reschedule();
}
