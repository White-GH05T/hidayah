import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../learning/presentation/pronunciation_guide.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../privacy/presentation/private_gate.dart';
import '../../../quran/presentation/widgets/reading_settings_sheet.dart';
import '../../../recitation/data/recitation_repository.dart';
import '../../../recitation/presentation/controllers/download_controller.dart';
import '../../../recitation/presentation/controllers/recitation_providers.dart';
import '../controllers/settings_controllers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final appearance = ref.watch(appearanceProvider);
    final locale = ref.watch(localeProvider);

    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
          child: Text(title.toUpperCase(), style: theme.textTheme.labelSmall),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          section(l10n.appearanceTitle),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SegmentedButton<AppAppearance>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: AppAppearance.system, label: Text(l10n.themeSystem)),
                ButtonSegment(value: AppAppearance.light, label: Text(l10n.themeLight)),
                ButtonSegment(value: AppAppearance.dark, label: Text(l10n.themeDark)),
                ButtonSegment(value: AppAppearance.sepia, label: Text(l10n.themeSepia)),
              ],
              selected: {appearance},
              onSelectionChanged: (s) => ref.read(appearanceProvider.notifier).set(s.first),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.text_fields_rounded),
            title: Text(l10n.readingSettingsTitle),
            subtitle: Text(l10n.readingSettingsSubtitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => showReadingSettingsSheet(context),
          ),
          if (RecitationRepository.supportsDownloads) const _DownloadedAudioTile(),
          ListTile(
            leading: const Icon(Icons.access_time_rounded),
            title: Text(l10n.prayerSettings),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.prayerSettings),
          ),
          ListTile(
            leading: const Icon(Icons.alarm_rounded),
            title: Text(l10n.remindersTitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.reminders),
          ),
          // Device biometrics/passcode are not available to web pages.
          if (!kIsWeb)
          Consumer(
            builder: (context, ref, _) {
              final lock = ref.watch(privacyLockProvider);
              return SwitchListTile(
                secondary: const Icon(Icons.lock_outline_rounded),
                title: Text(l10n.privacyLockTitle),
                subtitle: Text(l10n.privacyLockBody),
                value: lock.enabled,
                onChanged: (v) async {
                  final messenger = ScaffoldMessenger.of(context);
                  final ok = await ref.read(privacyLockProvider.notifier).setEnabled(v, l10n.unlockReason);
                  if (!ok) messenger.showSnackBar(SnackBar(content: Text(l10n.privacyLockUnavailable)));
                },
              );
            },
          ),
          section(l10n.languageTitle),
          RadioGroup<String>(
            groupValue: locale?.languageCode ?? '',
            onChanged: (code) => ref
                .read(localeProvider.notifier)
                .set(code == null || code.isEmpty ? null : Locale(code)),
            child: Column(
              children: [
                RadioListTile<String>(value: '', title: Text(l10n.languageSystem)),
                const RadioListTile<String>(value: 'en', title: Text('English')),
                const RadioListTile<String>(value: 'ta', title: Text('தமிழ்')),
                const RadioListTile<String>(value: 'ar', title: Text('العربية')),
              ],
            ),
          ),
          const PronunciationGuideTile(),
          section(l10n.introductionTitle),
          ListTile(
            leading: const Icon(Icons.auto_awesome_outlined),
            title: Text(l10n.revisitIntroTitle),
            subtitle: Text(l10n.revisitIntroBody),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.onboardingReplay),
          ),
          const Divider(indent: 20, endIndent: 20),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(l10n.aboutTitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(Routes.about),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

/// Storage used by downloaded recitations, with a way to free it.
class _DownloadedAudioTile extends ConsumerWidget {
  const _DownloadedAudioTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.watch(surahDownloadProvider);
    final repo = ref.read(recitationRepositoryProvider);
    final mb = repo.downloadedBytes() / (1024 * 1024);
    return ListTile(
      leading: const Icon(Icons.offline_pin_outlined),
      title: Text(l10n.downloadedRecitations),
      subtitle: Text(l10n.storageUsed(mb.toStringAsFixed(1))),
      trailing: mb == 0
          ? null
          : TextButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.deleteDownloadsTitle),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
                      FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete)),
                    ],
                  ),
                );
                if (ok == true) {
                  repo.deleteAll();
                  ref.read(surahDownloadProvider.notifier).refresh();
                }
              },
              child: Text(l10n.delete),
            ),
    );
  }
}
