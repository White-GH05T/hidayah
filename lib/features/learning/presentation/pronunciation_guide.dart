import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utilities/transliteration.dart';

/// How Arabic is spelled out for the reader under letters, words and verses.
enum PronunciationGuide {
  off,
  tamil,
  tanglish,
  both;

  bool get showTamil => this == tamil || this == both;
  bool get showTanglish => this == tanglish || this == both;
}

/// The reader's choice, or by app language until they choose: Tamil shows
/// Tamil script and Tanglish, English shows Tanglish, Arabic shows nothing.
class PronunciationGuideController extends Notifier<PronunciationGuide?> {
  @override
  PronunciationGuide? build() {
    final raw = ref.read(preferencesServiceProvider).pronunciationGuide;
    return PronunciationGuide.values.where((g) => g.name == raw).firstOrNull;
  }

  Future<void> set(PronunciationGuide guide) async {
    state = guide;
    await ref
        .read(preferencesServiceProvider)
        .setPronunciationGuide(guide.name);
  }
}

final pronunciationGuideChoiceProvider =
    NotifierProvider<PronunciationGuideController, PronunciationGuide?>(
      PronunciationGuideController.new,
    );

PronunciationGuide effectiveGuide(
  PronunciationGuide? choice,
  String languageCode,
) =>
    choice ??
    switch (languageCode) {
      'ta' => PronunciationGuide.both,
      'ar' => PronunciationGuide.off,
      _ => PronunciationGuide.tanglish,
    };

String guideLabel(AppLocalizations l10n, PronunciationGuide g) => switch (g) {
  PronunciationGuide.off => l10n.guideOff,
  PronunciationGuide.tamil => l10n.guideTamil,
  PronunciationGuide.tanglish => l10n.guideTanglish,
  PronunciationGuide.both => l10n.guideBoth,
};

// ------------------------------------------------------------ word data

/// Word-by-word Latin transliteration of the Quran (Quran.com), matched word
/// for word to the app's text by `tool/build_transliteration.dart`.
@immutable
class TransliterationIndex {
  const TransliterationIndex(this.verses);

  final Map<String, List<String>> verses;

  List<String>? words(int surah, int ayah) => verses['$surah:$ayah'];

  String? verse(int surah, int ayah) => words(surah, ayah)?.join(' ');

  String? word(int surah, int ayah, int index) {
    final w = words(surah, ayah);
    return w == null || index < 0 || index >= w.length ? null : w[index];
  }

  static TransliterationIndex parse(String json) {
    final verses =
        (jsonDecode(json) as Map<String, dynamic>)['verses']
            as Map<String, dynamic>;
    return TransliterationIndex({
      for (final e in verses.entries) e.key: (e.value as String).split('|'),
    });
  }
}

const transliterationAsset = 'assets/data/transliteration.json';

/// Loaded on first use (0.7 MB), parsed off the UI thread.
final transliterationProvider = FutureProvider<TransliterationIndex>((
  ref,
) async {
  final raw = await rootBundle.loadString(transliterationAsset);
  return compute(TransliterationIndex.parse, raw);
});

// ------------------------------------------------------------- display

/// Tamil-script and/or Tanglish lines for [latin], per the reader's setting.
class PronunciationGuideText extends ConsumerWidget {
  const PronunciationGuideText(
    this.latin, {
    super.key,
    this.textAlign = TextAlign.start,
    this.fontSize = 14,
    this.maxLines,
  });

  final String? latin;
  final TextAlign textAlign;
  final double fontSize;
  final int? maxLines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = latin;
    if (source == null || source.trim().isEmpty) return const SizedBox.shrink();
    final guide = effectiveGuide(
      ref.watch(pronunciationGuideChoiceProvider),
      Localizations.localeOf(context).languageCode,
    );
    if (guide == PronunciationGuide.off) return const SizedBox.shrink();
    final reading = context.reading;
    final align = switch (textAlign) {
      TextAlign.center => CrossAxisAlignment.center,
      TextAlign.right || TextAlign.end => CrossAxisAlignment.end,
      _ => CrossAxisAlignment.start,
    };
    return Column(
      crossAxisAlignment: align,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (guide.showTamil)
          Text(
            Transliteration.tamilScript(source),
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            locale: const Locale('ta'),
            style: AppTypography.translation(
              color: reading.accent,
              languageCode: 'ta',
              fontSize: fontSize,
            ),
          ),
        if (guide.showTanglish)
          Text(
            Transliteration.tanglish(source),
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: AppTypography.translation(
              color: reading.translationInk,
              languageCode: 'en',
              fontSize: fontSize,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
      ],
    );
  }
}

/// Setting tile: choose the pronunciation guide.
class PronunciationGuideTile extends ConsumerWidget {
  const PronunciationGuideTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final current = effectiveGuide(
      ref.watch(pronunciationGuideChoiceProvider),
      lang,
    );
    return ListTile(
      leading: const Icon(Icons.record_voice_over_outlined),
      title: Text(l10n.pronunciationGuideTitle),
      subtitle: Text(
        '${guideLabel(l10n, current)} · ${l10n.pronunciationGuideExample(_example(current))}',
      ),
      onTap: () => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        // Sized to its content (four options with examples) and scrollable,
        // so no option is cut off on short screens or with large text.
        isScrollControlled: true,
        builder: (context) => SafeArea(
          child: Consumer(
            builder: (context, ref, _) {
              final selected = effectiveGuide(
                ref.watch(pronunciationGuideChoiceProvider),
                lang,
              );
              return RadioGroup<PronunciationGuide>(
                groupValue: selected,
                onChanged: (g) {
                  if (g != null) {
                    ref.read(pronunciationGuideChoiceProvider.notifier).set(g);
                  }
                },
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                        child: Text(
                          l10n.pronunciationGuideBody,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      for (final g in PronunciationGuide.values)
                        RadioListTile<PronunciationGuide>(
                          value: g,
                          title: Text(guideLabel(l10n, g)),
                          subtitle: g == PronunciationGuide.off
                              ? null
                              : Text(_example(g)),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  static String _example(PronunciationGuide g) {
    const sample = 'rabbi l-ʿālamīna';
    return switch (g) {
      PronunciationGuide.off => 'رَبِّ ٱلْعَٰلَمِينَ',
      PronunciationGuide.tamil => Transliteration.tamilScript(sample),
      PronunciationGuide.tanglish => Transliteration.tanglish(sample),
      PronunciationGuide.both =>
        '${Transliteration.tamilScript(sample)} · ${Transliteration.tanglish(sample)}',
    };
  }
}

// ---------------------------------------------------------- letter voice

/// Says a letter's Arabic name with the phone's own Arabic voice.
abstract interface class LetterVoice {
  /// False when the device has no Arabic voice.
  Future<bool> speak(String arabic);
}

class DeviceLetterVoice implements LetterVoice {
  FlutterTts? _tts;

  @override
  Future<bool> speak(String arabic) async {
    try {
      final tts = _tts ??= FlutterTts();
      final available = await tts.isLanguageAvailable('ar');
      if (available != true) return false;
      await tts.setLanguage('ar');
      await tts.setSpeechRate(0.35);
      await tts.stop();
      await tts.speak(arabic);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final letterVoiceProvider = Provider<LetterVoice>((ref) => DeviceLetterVoice());
