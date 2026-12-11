import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/recitation_player.dart';
import '../controllers/recitation_providers.dart';
import 'recitation_settings_sheet.dart';

/// Bottom player for verse-by-verse recitation in the reader.
class RecitationPlayerBar extends ConsumerWidget {
  const RecitationPlayerBar({super.key, required this.surah, required this.surahName, required this.verseCount});

  final int surah;
  final String surahName;
  final int verseCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final audio = ref.watch(quranAudioProvider);
    final prefs = ref.watch(recitationPreferencesProvider);
    final controller = ref.read(quranAudioProvider.notifier);
    final ayah = audio.surah == surah ? audio.ayah : null;

    final (loopIcon, loopLabel) = switch (audio.loop) {
      RecitationLoop.off => (Icons.repeat_rounded, l10n.repeatOff),
      RecitationLoop.verse => (Icons.repeat_one_rounded, l10n.repeatVerse),
      RecitationLoop.all => (Icons.repeat_on_rounded, l10n.repeatSurah),
    };

    return Material(
      color: reading.surfaceAlt,
      elevation: 0,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
          child: Row(
            children: [
              IconButton(
                tooltip: l10n.previousVerse,
                onPressed: ayah != null && ayah > 1 ? controller.previous : null,
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              SizedBox.square(
                dimension: 52,
                child: audio.isBuffering && audio.isPlaying
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: CircularProgressIndicator(strokeWidth: 3, color: reading.accent),
                      )
                    : IconButton.filled(
                        tooltip: audio.isPlaying ? l10n.pause : l10n.play,
                        onPressed: () => audio.isActive && audio.surah == surah
                            ? controller.toggle()
                            : controller.playFrom(surah, 1, verseCount: verseCount),
                        icon: Icon(audio.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 28),
                      ),
              ),
              IconButton(
                tooltip: l10n.nextVerse,
                onPressed: ayah != null && ayah < verseCount ? controller.next : null,
                icon: const Icon(Icons.skip_next_rounded),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      audio.hasError
                          ? l10n.recitationUnavailable
                          : ayah == null
                              ? surahName
                              : '$surahName · ${l10n.verseShort(ayah)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(color: audio.hasError ? theme.colorScheme.error : null),
                    ),
                    Text(
                      prefs.reciter.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: loopLabel,
                isSelected: audio.loop != RecitationLoop.off,
                onPressed: () => controller.setLoop(
                  RecitationLoop.values[(audio.loop.index + 1) % RecitationLoop.values.length],
                ),
                icon: Icon(loopIcon, color: audio.loop == RecitationLoop.off ? null : reading.accent),
              ),
              IconButton(
                tooltip: l10n.recitationSettings,
                onPressed: () => showRecitationSettingsSheet(context, surah: surah, verseCount: verseCount),
                icon: const Icon(Icons.tune_rounded),
              ),
              IconButton(
                tooltip: l10n.close,
                onPressed: controller.stop,
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
