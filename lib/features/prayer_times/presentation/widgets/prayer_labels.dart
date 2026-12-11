import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/l10n/app_localizations.dart';
import '../../domain/prayer_models.dart';

String prayerLabel(AppLocalizations l10n, PrayerName p) => switch (p) {
      PrayerName.fajr => l10n.prayerFajr,
      PrayerName.sunrise => l10n.prayerSunrise,
      PrayerName.dhuhr => l10n.prayerDhuhr,
      PrayerName.asr => l10n.prayerAsr,
      PrayerName.maghrib => l10n.prayerMaghrib,
      PrayerName.isha => l10n.prayerIsha,
    };

String methodLabel(AppLocalizations l10n, PrayerMethod m) => switch (m) {
      PrayerMethod.muslimWorldLeague => l10n.methodMwl,
      PrayerMethod.karachi => l10n.methodKarachi,
      PrayerMethod.ummAlQura => l10n.methodUmmAlQura,
      PrayerMethod.egyptian => l10n.methodEgyptian,
      PrayerMethod.northAmerica => l10n.methodIsna,
      PrayerMethod.dubai => l10n.methodDubai,
      PrayerMethod.qatar => l10n.methodQatar,
      PrayerMethod.kuwait => l10n.methodKuwait,
      PrayerMethod.moonsightingCommittee => l10n.methodMoonsighting,
      PrayerMethod.singapore => l10n.methodSingapore,
      PrayerMethod.turkey => l10n.methodTurkey,
      PrayerMethod.tehran => l10n.methodTehran,
    };

/// Formats a location-zone time by its wall-clock fields (never converted
/// to the device's timezone).
String formatPrayerTime(BuildContext context, tz.TZDateTime t) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  final wall = DateTime(t.year, t.month, t.day, t.hour, t.minute);
  return MediaQuery.alwaysUse24HourFormatOf(context) ? DateFormat.Hm(locale).format(wall) : DateFormat.jm(locale).format(wall);
}

String formatCountdown(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60, s = d.inSeconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

/// Compact 24-hour time for tight layouts (e.g. the dashboard strip), where
/// localised AM/PM words would not fit.
String formatPrayerTimeCompact(BuildContext context, tz.TZDateTime t) =>
    DateFormat.Hm(Localizations.localeOf(context).toLanguageTag()).format(DateTime(t.year, t.month, t.day, t.hour, t.minute));
