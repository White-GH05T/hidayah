import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/entities/tajweed.dart';
import '../controllers/quran_providers.dart';
import '../controllers/reading_preferences.dart';

Future<void> showTajweedLegend(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _TajweedLegend(),
    );

class _TajweedLegend extends ConsumerWidget {
  const _TajweedLegend();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(readingPreferencesProvider);
    final sources = ref.watch(quranSourcesProvider);
    final lang = Localizations.localeOf(context).languageCode;

    // Grey rules share a colour; show each colour once with all its names.
    final groups = <Color, List<TajweedRule>>{};
    for (final r in TajweedRule.values) {
      (groups[r.colorFor(theme.brightness)] ??= []).add(r);
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text(l10n.tajweedLegend, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(l10n.tajweedColours),
            subtitle: Text(
              prefs.arabicStyle.script == ArabicScript.uthmani ? l10n.tajweedColoursBody : l10n.tajweedUthmaniOnly,
            ),
            value: prefs.tajweed,
            onChanged: (v) => ref.read(readingPreferencesProvider.notifier).update((p) => p.copyWith(tajweed: v)),
          ),
          const Divider(),
          for (final MapEntry(key: color, value: rules) in groups.entries)
            for (final rule in rules)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                ),
                title: Text(switch (lang) {
                  'ta' => rule.names.$3,
                  'ar' => rule.names.$1,
                  _ => rule.names.$2,
                }),
                trailing: lang == 'ar'
                    ? null
                    : Text(
                        rule.names.$1,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 17, color: color),
                      ),
              ),
          const SizedBox(height: 12),
          Text(l10n.tajweedDisclaimer, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          if (sources.tajweedSource != null) ...[
            const SizedBox(height: 8),
            SelectableText('${sources.tajweedSource}\n${sources.tajweedUrl ?? ''}', style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}
