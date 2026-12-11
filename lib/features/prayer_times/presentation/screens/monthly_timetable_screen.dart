import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/prayer_calculator.dart';
import '../../domain/prayer_models.dart';
import '../controllers/prayer_providers.dart';
import '../widgets/prayer_labels.dart';

/// A month of prayer times with Hijri dates; today highlighted.
class MonthlyTimetableScreen extends ConsumerStatefulWidget {
  const MonthlyTimetableScreen({super.key});

  @override
  ConsumerState<MonthlyTimetableScreen> createState() => _MonthlyTimetableScreenState();
}

class _MonthlyTimetableScreenState extends ConsumerState<MonthlyTimetableScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _month = DateTime(now.year, now.month);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final lang = Localizations.localeOf(context).languageCode;
    final config = ref.watch(prayerConfigProvider);
    if (config == null) {
      return Scaffold(appBar: AppBar(title: Text(l10n.monthlyTimetable)), body: Center(child: Text(l10n.prayerSetupTitle)));
    }
    final (location, settings) = config;
    final calc = ref.watch(prayerCalculatorProvider);
    final today = calc.localDate(ref.read(clockProvider)(), location);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final days = [
      for (var d = 1; d <= daysInMonth; d++) calc.day(DateTime(_month.year, _month.month, d), location, settings),
    ];

    TextStyle? cell([bool bold = false]) => theme.textTheme.bodySmall?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
          fontWeight: bold ? FontWeight.w700 : null,
          color: theme.colorScheme.onSurface,
        );

    String hm(PrayerDay day, PrayerName p) {
      final t = day[p];
      return DateFormat.Hm(locale).format(DateTime(t.year, t.month, t.day, t.hour, t.minute));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.monthlyTimetable),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.previousMonth,
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(locale).format(_month),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: l10n.nextMonth,
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            color: context.reading.surfaceAlt,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
              children: [
                SizedBox(width: 64, child: Text(l10n.dateColumn, style: theme.textTheme.labelSmall)),
                for (final p in PrayerName.values)
                  Expanded(
                    child: Text(
                      prayerLabel(l10n, p),
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 0),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: days.length,
              itemExtent: 52,
              itemBuilder: (context, i) {
                final day = days[i];
                final isToday = day.date == today;
                final hijri = HijriDate.from(day.date, adjustment: settings.hijriAdjustment);
                return Container(
                  color: isToday ? context.reading.verseHighlight : (i.isOdd ? context.reading.surfaceAlt.withValues(alpha: 0.4) : null),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 64,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(DateFormat('d EEE', locale).format(day.date), style: cell(true)),
                            Text(
                              '${hijri.day} ${hijri.monthName(lang)}',
                              style: theme.textTheme.labelSmall?.copyWith(letterSpacing: 0, fontSize: 9.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      for (final p in PrayerName.values)
                        Expanded(child: Text(hm(day, p), textAlign: TextAlign.center, style: cell(isToday))),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              '${location.label} · ${methodLabel(l10n, settings.method!)} · ${location.timezone}',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
