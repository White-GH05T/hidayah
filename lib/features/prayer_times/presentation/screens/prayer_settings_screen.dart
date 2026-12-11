import 'package:adhan/adhan.dart' show CalculationMethodExtensions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/notification_service.dart';
import '../../domain/prayer_models.dart';
import '../controllers/prayer_providers.dart';
import '../widgets/prayer_labels.dart';
import 'prayer_times_screen.dart';

/// Calculation method, Asr, high-latitude rule, per-prayer adjustments,
/// Hijri adjustment and prayer notifications.
class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final settings = ref.watch(prayerSettingsProvider);
    final location = ref.watch(savedLocationProvider);
    final alerts = ref.watch(prayerAlertsProvider);
    final controller = ref.read(prayerSettingsProvider.notifier);

    Future<void> update(PrayerSettings Function(PrayerSettings) change) async {
      await controller.update(change);
      await ref.read(notificationSchedulerProvider).reschedule();
    }

    Widget section(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(t.toUpperCase(), style: theme.textTheme.labelSmall),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayerSettings)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(location?.label ?? l10n.noLocationYet),
            subtitle: location == null ? null : Text(location.timezone),
            trailing: TextButton(onPressed: () => context.push(Routes.prayerLocation), child: Text(l10n.change)),
          ),
          section(l10n.calculationMethod),
          if (settings.method == null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(l10n.chooseMethodHint, style: theme.textTheme.bodySmall),
            ),
          RadioGroup<PrayerMethod>(
            groupValue: settings.method,
            onChanged: (m) {
              if (m != null) update((s) => s.copyWith(method: m));
            },
            child: Column(
              children: [
                for (final m in PrayerMethod.values)
                  RadioListTile<PrayerMethod>(
                    value: m,
                    title: Text(methodLabel(l10n, m)),
                    subtitle: _methodDetails(m),
                    secondary: location != null && PrayerMethod.suggestedFor(location.countryCode) == m
                        ? Chip(label: Text(l10n.commonHere), visualDensity: VisualDensity.compact)
                        : null,
                  ),
              ],
            ),
          ),
          section(l10n.asrTitle),
          RadioGroup<AsrMethod>(
            groupValue: settings.asr,
            onChanged: (a) {
              if (a != null) update((s) => s.copyWith(asr: a));
            },
            child: Column(
              children: [
                RadioListTile(value: AsrMethod.standard, title: Text(l10n.asrStandard)),
                RadioListTile(value: AsrMethod.hanafi, title: Text(l10n.asrHanafi)),
              ],
            ),
          ),
          section(l10n.highLatitudeTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(l10n.highLatitudeBody, style: theme.textTheme.bodySmall),
          ),
          RadioGroup<HighLatitudeMethod>(
            groupValue: settings.highLatitude,
            onChanged: (h) {
              if (h != null) update((s) => s.copyWith(highLatitude: h));
            },
            child: Column(
              children: [
                RadioListTile(value: HighLatitudeMethod.middleOfTheNight, title: Text(l10n.highLatMiddle)),
                RadioListTile(value: HighLatitudeMethod.seventhOfTheNight, title: Text(l10n.highLatSeventh)),
                RadioListTile(value: HighLatitudeMethod.twilightAngle, title: Text(l10n.highLatAngle)),
              ],
            ),
          ),
          section(l10n.adjustmentsTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(l10n.adjustmentsBody, style: theme.textTheme.bodySmall),
          ),
          for (final p in PrayerName.values)
            _Stepper(
              label: prayerLabel(l10n, p),
              value: settings.adjustments[p] ?? 0,
              unit: l10n.minutesShort,
              min: -30,
              max: 30,
              onChanged: (v) => update((s) => s.copyWith(adjustments: {...s.adjustments, p: v})),
            ),
          section(l10n.hijriDateTitle),
          _Stepper(
            label: l10n.hijriAdjustment,
            value: settings.hijriAdjustment,
            unit: l10n.daysShort,
            min: -2,
            max: 2,
            onChanged: (v) => update((s) => s.copyWith(hijriAdjustment: v)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(l10n.hijriNote, style: theme.textTheme.bodySmall),
          ),
          section(l10n.prayerNotifications),
          for (final p in PrayerName.prayers)
            SwitchListTile(
              title: Text(prayerLabel(l10n, p)),
              value: alerts.isOn(p),
              onChanged: (on) => togglePrayerAlert(context, ref, p, on),
            ),
          SwitchListTile(
            title: Text(l10n.notificationSound),
            subtitle: Text(l10n.notificationSoundBody),
            value: alerts.sound,
            onChanged: (v) async {
              await ref.read(prayerAlertsProvider.notifier).update((a) => a.copyWith(sound: v));
              await ref.read(notificationSchedulerProvider).reschedule();
            },
          ),
          ListTile(
            title: Text(l10n.remindBefore),
            trailing: DropdownButton<int>(
              value: alerts.minutesBefore,
              underline: const SizedBox.shrink(),
              items: [
                for (final m in const [0, 5, 10, 15, 30])
                  DropdownMenuItem(value: m, child: Text(m == 0 ? l10n.atPrayerTime : l10n.minutesBefore(m))),
              ],
              onChanged: (m) async {
                if (m == null) return;
                await ref.read(prayerAlertsProvider.notifier).update((a) => a.copyWith(minutesBefore: m));
                await ref.read(notificationSchedulerProvider).reschedule();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _methodDetails(PrayerMethod m) {
    final p = m.adhanMethod.getParameters();
    final isha = p.ishaInterval > 0 ? '${p.ishaInterval} min' : '${p.ishaAngle}°';
    return Text('Fajr ${p.fajrAngle}° · Isha $isha');
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.unit,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final String unit;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: l10n.decrease,
            onPressed: value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_circle_outline_rounded),
          ),
          SizedBox(
            width: 64,
            child: Text('${value > 0 ? '+' : ''}$value $unit', textAlign: TextAlign.center),
          ),
          IconButton(
            tooltip: l10n.increase,
            onPressed: value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_circle_outline_rounded),
          ),
        ],
      ),
    );
  }
}
