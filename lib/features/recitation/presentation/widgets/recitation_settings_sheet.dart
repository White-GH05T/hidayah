import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/recitation_repository.dart';
import '../../domain/reciter.dart';
import '../controllers/download_controller.dart';
import '../controllers/recitation_providers.dart';

Future<void> showRecitationSettingsSheet(BuildContext context, {required int surah, required int verseCount}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _RecitationSettings(surah: surah, verseCount: verseCount),
    );

class _RecitationSettings extends ConsumerWidget {
  const _RecitationSettings({required this.surah, required this.verseCount});

  final int surah;
  final int verseCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(recitationPreferencesProvider);
    final audio = ref.read(quranAudioProvider.notifier);

    Widget heading(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(t.toUpperCase(), style: theme.textTheme.labelSmall),
        );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Text(l10n.recitationSettings, style: theme.textTheme.titleLarge),
          heading(l10n.reciterTitle),
          RadioGroup<String>(
            groupValue: prefs.reciterId,
            onChanged: (id) {
              if (id != null) audio.setReciter(id);
            },
            child: Column(
              children: [
                for (final r in reciters)
                  RadioListTile<String>(
                    value: r.id,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                    title: Text(r.name),
                    subtitle: Text(r.style),
                    secondary: Text(
                      r.nameArabic,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 15, color: context.reading.accent),
                    ),
                  ),
              ],
            ),
          ),
          heading(l10n.playbackSpeed),
          SegmentedButton<double>(
            showSelectedIcon: false,
            segments: [
              for (final s in RecitationPreferences.speeds) ButtonSegment(value: s, label: Text('$s×')),
            ],
            selected: {prefs.speed},
            onSelectionChanged: (s) => audio.setSpeed(s.first),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(l10n.followRecitation),
            subtitle: Text(l10n.followRecitationBody),
            value: prefs.followAudio,
            onChanged: (v) =>
                ref.read(recitationPreferencesProvider.notifier).update((p) => p.copyWith(followAudio: v)),
          ),
          heading(l10n.offlineAudio),
          if (RecitationRepository.supportsDownloads)
            _DownloadTile(reciter: prefs.reciter, surah: surah, verseCount: verseCount),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Text(l10n.recitationSourceNote, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

class _DownloadTile extends ConsumerWidget {
  const _DownloadTile({required this.reciter, required this.surah, required this.verseCount});

  final Reciter reciter;
  final int surah;
  final int verseCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progress = ref.watch(surahDownloadProvider)[SurahDownloadController.key(reciter, surah)];
    final controller = ref.read(surahDownloadProvider.notifier);
    final repo = ref.read(recitationRepositoryProvider);
    final downloaded = repo.downloadedCount(reciter, surah, verseCount);
    final complete = downloaded == verseCount;
    final failed = controller.hasError(reciter, surah);

    if (progress != null) {
      return ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        leading: const Icon(Icons.downloading_rounded),
        title: Text(l10n.downloadingVerses(progress, verseCount)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: LinearProgressIndicator(value: progress / verseCount),
        ),
        trailing: TextButton(onPressed: () => controller.cancel(reciter, surah), child: Text(l10n.cancel)),
      );
    }
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(complete ? Icons.offline_pin_rounded : Icons.download_rounded, color: context.reading.accent),
      title: Text(complete ? l10n.surahAvailableOffline : l10n.downloadSurahAudio),
      subtitle: Text(failed ? l10n.downloadFailed : l10n.versesDownloaded(downloaded, verseCount)),
      trailing: complete
          ? IconButton(
              tooltip: l10n.delete,
              onPressed: () {
                repo.deleteSurah(reciter, surah, verseCount);
                controller.refresh();
              },
              icon: const Icon(Icons.delete_outline_rounded),
            )
          : FilledButton.tonal(
              onPressed: () => controller.download(reciter, surah, verseCount),
              child: Text(l10n.download),
            ),
    );
  }
}
