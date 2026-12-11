import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utilities/arabic_normalizer.dart';
import '../../learning/domain/learning_content.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../learning/presentation/pronunciation_guide.dart';
import '../../recitation/domain/recitation_player.dart';
import '../../recitation/presentation/controllers/recitation_providers.dart';

/// Downloads one recording to [target]. Replaced in tests.
typedef WordAudioFetcher = Future<void> Function(Uri source, File target);

Future<void> _httpFetch(Uri source, File target) async {
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
  try {
    final res = await (await client.getUrl(source)).close();
    if (res.statusCode != 200) throw HttpException('HTTP ${res.statusCode}', uri: source);
    final tmp = File('${target.path}.part');
    await tmp.parent.create(recursive: true);
    await res.pipe(tmp.openWrite());
    await tmp.rename(target.path);
  } finally {
    client.close();
  }
}

final wordAudioFetcherProvider = Provider<WordAudioFetcher>((ref) => _httpFetch);

@immutable
class PronunciationState {
  const PronunciationState({this.playing, this.loading, this.failed});

  /// [WordRef.key] being played, loaded, or that failed to load.
  final String? playing;
  final String? loading;
  final String? failed;
}

/// Plays single recorded Quran words. Each recording (a few kilobytes) is
/// downloaded the first time and kept, so words heard once also work offline.
class PronunciationController extends Notifier<PronunciationState> {
  RecitationPlayer? _player;
  StreamSubscription<RecitationPlaybackState>? _sub;

  @override
  PronunciationState build() {
    ref.onDispose(() {
      _sub?.cancel();
      _player?.dispose();
    });
    return const PronunciationState();
  }

  Future<void> play(WordRef word) async {
    final index = ref.read(learningContentProvider).wordAudio;
    final path = index.pathOf(word);
    if (path == null) return;
    await ref.read(quranAudioProvider.notifier).stop();
    // The browser streams the recording; the service worker caches it.
    if (kIsWeb) return _start(word, UrlTrack(Uri.parse('${index.audioBase}$path')));
    final file = File('${ref.read(appSupportDirectoryProvider).path}/word_audio/$path');
    if (!file.existsSync()) {
      state = PronunciationState(loading: word.key);
      try {
        await ref.read(wordAudioFetcherProvider)(Uri.parse('${index.audioBase}$path'), file);
      } catch (_) {
        if (ref.mounted) state = PronunciationState(failed: word.key);
        return;
      }
    }
    await _start(word, FileTrack(file.path));
  }

  Future<void> _start(WordRef word, AudioTrack track) async {
    if (!ref.mounted) return;
    final player = _player ??= ref.read(recitationPlayerFactoryProvider)();
    _sub ??= player.states.listen((s) {
      if (!ref.mounted) return;
      if (s.hasCompleted || s.hasError) {
        state = const PronunciationState();
      }
    });
    state = PronunciationState(playing: word.key);
    await player.load([track]);
    await player.play();
  }
}

final pronunciationProvider =
    NotifierProvider<PronunciationController, PronunciationState>(PronunciationController.new);

/// Speaker button that plays one recorded word.
class PronounceButton extends ConsumerWidget {
  const PronounceButton({super.key, required this.word, this.label});

  final WordRef word;

  /// Read by screen readers, e.g. "Hear رَبِّ".
  final String? label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final s = ref.watch(pronunciationProvider);
    ref.listen(pronunciationProvider.select((s) => s.failed), (_, failed) {
      if (failed == word.key && context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.pronunciationOffline)));
      }
    });
    if (s.loading == word.key) {
      return const SizedBox.square(
        dimension: 48,
        child: Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator(strokeWidth: 2.5)),
      );
    }
    final active = s.playing == word.key;
    return IconButton(
      tooltip: label ?? l10n.pronounce,
      onPressed: () => ref.read(pronunciationProvider.notifier).play(word),
      icon: Icon(active ? Icons.volume_up_rounded : Icons.volume_up_outlined, color: context.reading.accent),
    );
  }
}

/// A recorded word, large, with its reference and a play button. The first
/// letter can be marked to show which letter the example is for.
class WordExample extends ConsumerWidget {
  const WordExample({super.key, required this.word, this.markFirstLetter = false, this.caption});

  final WordRef word;
  final bool markFirstLetter;
  final String? caption;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final text = word.text ?? '';
    // First letter with its marks.
    final first = RegExp('^.[ً-ٰٟۖ-ۭ]*').firstMatch(text)?.group(0) ?? '';
    final style = AppTypography.quran(color: reading.arabicInk, fontSize: 34, height: 1.7);
    return Material(
      color: reading.surfaceAlt,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => ref.read(pronunciationProvider.notifier).play(word),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (caption != null) Text(caption!, style: theme.textTheme.labelMedium),
                    PronunciationGuideText(
                      ref.watch(transliterationProvider).value?.word(word.surah, word.ayah, word.word),
                      fontSize: 15,
                    ),
                    Text(l10n.wordFromVerse('${word.surah}:${word.ayah}'), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Text.rich(
                markFirstLetter && first.isNotEmpty
                    ? TextSpan(children: [
                        TextSpan(text: first, style: TextStyle(color: reading.accent)),
                        TextSpan(text: text.substring(first.length)),
                      ])
                    : TextSpan(text: text),
                textDirection: TextDirection.rtl,
                locale: const Locale('ar'),
                style: style,
              ),
              PronounceButton(word: word, label: l10n.hearWord(text)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The words of a verse as chips; tap one to hear it on its own.
class WordByWord extends ConsumerWidget {
  const WordByWord({super.key, required this.surah, required this.ayah, required this.text});

  final int surah;
  final int ayah;

  /// Uthmani text of the verse.
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(learningContentProvider).wordAudio;
    if (!index.hasVerse(surah, ayah)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final reading = context.reading;
    final s = ref.watch(pronunciationProvider);
    final guide = ref.watch(transliterationProvider).value;
    // Same word split as tool/build_word_audio.dart: stand-alone pause
    // marks are not words.
    final words = [
      for (final w in text.split(RegExp(r'\s+')))
        if (ArabicNormalizer.normalize(w).isNotEmpty) w,
    ];
    return Wrap(
      textDirection: TextDirection.rtl,
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final (i, w) in words.indexed)
          Semantics(
            button: true,
            label: l10n.hearWord(w),
            excludeSemantics: true,
            child: Material(
              color: s.playing == '$surah:$ayah:$i' ? reading.verseHighlight : reading.surfaceAlt,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => ref.read(pronunciationProvider.notifier).play(WordRef(surah, ayah, i, w)),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Center(
                      widthFactor: 1,
                      child: s.loading == '$surah:$ayah:$i'
                          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  w,
                                  textDirection: TextDirection.rtl,
                                  locale: const Locale('ar'),
                                  style: AppTypography.quran(color: reading.arabicInk, fontSize: 22, height: 1.8),
                                ),
                                PronunciationGuideText(guide?.word(surah, ayah, i), fontSize: 11.5, textAlign: TextAlign.center),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
