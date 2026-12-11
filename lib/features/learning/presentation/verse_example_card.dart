import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/controllers/quran_providers.dart';
import '../../quran/presentation/widgets/verse_view.dart';
import 'pronunciation_guide.dart';
import '../../recitation/presentation/controllers/recitation_providers.dart';

/// Quran text with some letters coloured. Only the colour changes between
/// spans, so shaping and layout are exactly those of the plain text.
InlineSpan highlightedSpan(String text, List<(int, int)> ranges, Color color) {
  final sorted = [...ranges]..sort((a, b) => a.$1.compareTo(b.$1));
  final children = <TextSpan>[];
  var pos = 0;
  for (final (s, e) in sorted) {
    final start = s.clamp(pos, text.length), end = e.clamp(start, text.length);
    if (start > pos) children.add(TextSpan(text: text.substring(pos, start)));
    if (end > start) {
      children.add(TextSpan(text: text.substring(start, end), style: TextStyle(color: color)));
    }
    pos = end;
  }
  if (pos < text.length) children.add(TextSpan(text: text.substring(pos)));
  return TextSpan(children: children);
}

/// Stops verse recitation started from a learning screen when it closes.
mixin StopsRecitationOnExit<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  QuranAudioController? _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(quranAudioProvider.notifier);
  }

  @override
  void dispose() {
    _audio?.stop();
    super.dispose();
  }
}

/// A real verse used as an example: highlighted Arabic, reference, recitation
/// and a link to the verse in the reader.
class VerseExampleCard extends ConsumerWidget {
  const VerseExampleCard({
    super.key,
    required this.surah,
    required this.ayah,
    required this.text,
    this.ranges = const [],
    this.highlight,
    this.caption,
    this.translation,
    this.fontSize = 26,
  });

  final int surah;
  final int ayah;
  final String text;
  final List<(int, int)> ranges;
  final Color? highlight;
  final String? caption;

  /// Language code of a translation to show under the Arabic.
  final String? translation;
  final double fontSize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final repo = ref.watch(quranRepositoryProvider);
    final s = repo.surah(surah);
    final audio = ref.watch(quranAudioProvider);
    final playing = audio.surah == surah && audio.ayah == ayah && audio.isPlaying;
    final translated = translation == null
        ? null
        : repo.verse(VerseRef(surah, ayah), languages: {translation!}).translations[translation]?.text;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    [?caption, '${s.nameTransliterated} $surah:$ayah'].join(' · '),
                    style: theme.textTheme.labelMedium?.copyWith(color: reading.accent),
                  ),
                ),
                IconButton(
                  tooltip: playing ? l10n.pause : l10n.listen,
                  onPressed: () => playing
                      ? ref.read(quranAudioProvider.notifier).pause()
                      : ref.read(quranAudioProvider.notifier).playVerse(surah, ayah, verseCount: s.verseCount),
                  icon: Icon(playing ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded),
                ),
                IconButton(
                  tooltip: l10n.openInReader,
                  onPressed: () => context.push(Routes.reader(surah, ayah: ayah, highlight: true)),
                  icon: const Icon(Icons.menu_book_outlined),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text.rich(
                highlightedSpan(text, ranges, highlight ?? reading.accent),
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                locale: const Locale('ar'),
                style: AppTypography.quran(color: reading.arabicInk, fontSize: fontSize),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: PronunciationGuideText(ref.watch(transliterationProvider).value?.verse(surah, ayah), fontSize: 13.5),
            ),
            if (translated != null && translated.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: VerseTranslationText(text: translated, language: translation!, fontSize: 14),
              ),
          ],
        ),
      ),
    );
  }
}
