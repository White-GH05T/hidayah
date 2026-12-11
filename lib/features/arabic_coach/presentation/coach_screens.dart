import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/services/database_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../learning/domain/learning_content.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../learning/presentation/verse_example_card.dart';
import '../../learning/presentation/widgets/quiz_view.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/controllers/quran_providers.dart';
import '../../recitation/presentation/controllers/recitation_providers.dart';
import '../data/quran_vocabulary_repository.dart';
import '../../../core/utilities/transliteration.dart';
import '../../learning/presentation/pronunciation_guide.dart';
import 'pronunciation.dart';

final quranVocabularyRepositoryProvider = Provider<QuranVocabularyRepository>(
  (ref) => QuranVocabularyRepository(ref.watch(quranDatabaseProvider)),
);

final wordInQuranProvider = Provider.family<WordInQuran?, String>(
  (ref, word) => ref.watch(quranVocabularyRepositoryProvider).lookup(word),
);

final simpleSpellingProvider = Provider.family<String?, String>(
  (ref, word) => ref.watch(quranVocabularyRepositoryProvider).simpleSpelling(word),
);

const _coach = LearningModules.coach;

TextStyle _arabic(BuildContext context, double size, {Color? color}) =>
    TextStyle(fontFamily: AppFonts.uiArabic, fontSize: size, height: 1.6, color: color ?? context.reading.arabicInk);

String makhrajLabel(AppLocalizations l10n, Makhraj m) => switch (m) {
      Makhraj.jawf => l10n.makhrajJawf,
      Makhraj.throat => l10n.makhrajThroat,
      Makhraj.tongue => l10n.makhrajTongue,
      Makhraj.lips => l10n.makhrajLips,
    };

/// Translation language for meanings and example verses.
String _meaningLang(String lang) => lang == 'ta' ? 'ta' : 'en';

class ArabicCoachScreen extends ConsumerWidget {
  const ArabicCoachScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final content = ref.watch(learningContentProvider).coach;
    final progress = ref.watch(moduleProgressProvider(_coach));
    final summary = ref.watch(learningSummaryProvider);
    int learned(String prefix) => progress.entries.where((e) => e.key.startsWith(prefix) && e.value.completed).length;
    int vocabLearned(LearningLevel level) =>
        content.vocabulary.where((v) => v.level == level && progress['vocab:${v.word}']?.completed == true).length;
    int vocabCount(LearningLevel level) => content.vocabulary.where((v) => v.level == level).length;
    int readingDone(LearningLevel level) =>
        content.reading.where((r) => r.level == level && progress['reading:${r.id}']?.completed == true).length;
    int readingCount(LearningLevel level) => content.reading.where((r) => r.level == level).length;
    String best(String item) {
      final b = progress[item]?.bestScore;
      return b == null ? l10n.notTriedYet : l10n.bestScore(b);
    }

    Widget tile(IconData icon, String title, String subtitle, String route) => Card(
          child: ListTile(
            leading: Icon(icon, color: context.reading.accent),
            title: Text(title),
            subtitle: Text(subtitle),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(route),
          ),
        );

    Widget header(LearningLevel level) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(levelLabel(l10n, level).toUpperCase(), style: theme.textTheme.labelSmall),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moduleArabicCoach)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ReviewNotice(review: content.review),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.local_fire_department_outlined, color: context.reading.accent, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.learnedToday(summary.today), style: theme.textTheme.titleMedium),
                        Text(l10n.learningStreak(summary.streakDays), style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          header(LearningLevel.beginner),
          tile(Icons.abc_rounded, l10n.coachAlphabet, l10n.progressOf(learned('letter:'), content.letters.length), Routes.coachAlphabet),
          tile(Icons.text_format_rounded, l10n.coachHarakat, l10n.progressOf(learned('harakah:'), content.harakat.length),
              Routes.coachHarakat),
          tile(Icons.quiz_outlined, l10n.quizLetters, best('quiz:letters'), Routes.coachQuiz('letters')),
          tile(Icons.quiz_outlined, l10n.quizHarakat, best('quiz:harakat'), Routes.coachQuiz('harakat')),
          tile(Icons.chrome_reader_mode_outlined, l10n.coachReading,
              l10n.progressOf(readingDone(LearningLevel.beginner), readingCount(LearningLevel.beginner)),
              Routes.coachReading(LearningLevel.beginner.name)),
          header(LearningLevel.intermediate),
          tile(Icons.link_rounded, l10n.coachJoining, l10n.progressOf(learned('join:'), content.joiningWords.length),
              Routes.coachJoining),
          tile(Icons.chrome_reader_mode_outlined, l10n.coachReading,
              l10n.progressOf(readingDone(LearningLevel.intermediate), readingCount(LearningLevel.intermediate)),
              Routes.coachReading(LearningLevel.intermediate.name)),
          tile(Icons.translate_rounded, l10n.coachVocabulary,
              l10n.progressOf(vocabLearned(LearningLevel.beginner), vocabCount(LearningLevel.beginner)),
              Routes.coachVocabulary(LearningLevel.beginner.name)),
          tile(Icons.quiz_outlined, l10n.quizVocabulary, best('quiz:vocab:beginner'), Routes.coachQuiz('vocab', level: 'beginner')),
          header(LearningLevel.advanced),
          for (final level in [LearningLevel.intermediate, LearningLevel.advanced]) ...[
            tile(Icons.translate_rounded, '${l10n.coachVocabulary} · ${levelLabel(l10n, level)}',
                l10n.progressOf(vocabLearned(level), vocabCount(level)), Routes.coachVocabulary(level.name)),
            tile(Icons.quiz_outlined, '${l10n.quizVocabulary} · ${levelLabel(l10n, level)}', best('quiz:vocab:${level.name}'),
                Routes.coachQuiz('vocab', level: level.name)),
          ],
          tile(Icons.chrome_reader_mode_outlined, l10n.coachReading,
              l10n.progressOf(readingDone(LearningLevel.advanced), readingCount(LearningLevel.advanced)),
              Routes.coachReading(LearningLevel.advanced.name)),
          const SizedBox(height: 12),
          Text(l10n.coachAudioNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Alphabet

class AlphabetScreen extends ConsumerStatefulWidget {
  const AlphabetScreen({super.key});

  @override
  ConsumerState<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends ConsumerState<AlphabetScreen> with StopsRecitationOnExit {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final letters = ref.watch(learningContentProvider).coach.letters;
    final progress = ref.watch(moduleProgressProvider(_coach));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.coachAlphabet)),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        // Tile height follows the text size so large text never overflows.
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 96,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          mainAxisExtent: MediaQuery.textScalerOf(context).scale(116),
        ),
        itemCount: letters.length,
        // Arabic order reads right to left.
        itemBuilder: (context, i) {
          final l = letters[i];
          final done = progress['letter:${l.letter}']?.completed == true;
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Card(
              margin: EdgeInsets.zero,
              color: done ? context.reading.verseHighlight : null,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => showLetterSheet(context, l),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l.letter, style: _arabic(context, 34)),
                    Text(l.name, style: Theme.of(context).textTheme.labelMedium),
                    if (done) Icon(Icons.check_rounded, size: 14, color: context.reading.accent),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

Future<void> showLetterSheet(BuildContext context, CoachLetter l) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Consumer(builder: (context, ref, _) {
        final l10n = AppLocalizations.of(context);
        final theme = Theme.of(context);
        final done = ref.watch(moduleProgressProvider(_coach))['letter:${l.letter}']?.completed == true;
        final harakat = ref.watch(learningContentProvider).coach.harakat.where((h) => h.isDrillable).take(3);
        final recited = l.recitedIn;
        Widget form(String label, String text) => Expanded(
              child: Column(
                children: [
                  Text(text, style: _arabic(context, 34), textDirection: TextDirection.rtl),
                  Text(label, style: theme.textTheme.labelSmall, textAlign: TextAlign.center),
                ],
              ),
            );
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.letter, textAlign: TextAlign.center, style: _arabic(context, 72, color: context.reading.accent)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text('${l.name} · ${l.nameAr}', textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
                    ),
                    IconButton(
                      tooltip: l10n.sayLetterName(l.name),
                      onPressed: () async {
                        final ok = await ref.read(letterVoiceProvider).speak(l.nameAr);
                        if (!ok && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.noArabicVoice)));
                        }
                      },
                      icon: Icon(Icons.volume_up_rounded, color: context.reading.accent),
                    ),
                  ],
                ),
                PronunciationGuideText(l.name, textAlign: TextAlign.center, fontSize: 16),
                Text(l10n.deviceVoiceNote, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                const SizedBox(height: 4),
                Text(l10n.letterSound(l.sound), textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                Text(l10n.letterMakhraj(makhrajLabel(l10n, l.makhraj)), textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                const SizedBox(height: 16),
                Text(l10n.letterForms.toUpperCase(), style: theme.textTheme.labelSmall),
                const SizedBox(height: 6),
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    form(l10n.formIsolated, l.isolated),
                    form(l10n.formInitial, l.initial),
                    form(l10n.formMedial, l.medial),
                    form(l10n.formFinal, l.finalForm),
                  ],
                ),
                if (!l.connects)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(l10n.letterNonConnector, style: theme.textTheme.bodySmall),
                  ),
                if (ref.watch(learningContentProvider).wordAudio.letters[l.letter] case final example?) ...[
                  const SizedBox(height: 16),
                  Text(l10n.hearInWord.toUpperCase(), style: theme.textTheme.labelSmall),
                  const SizedBox(height: 6),
                  WordExample(word: example, markFirstLetter: true),
                ],
                const SizedBox(height: 16),
                Text(l10n.withHarakat.toUpperCase(), style: theme.textTheme.labelSmall),
                const SizedBox(height: 6),
                Row(
                  textDirection: TextDirection.rtl,
                  children: [
                    for (final h in harakat)
                      Expanded(
                        child: Column(
                          children: [
                            Text('${l.vowelCarrier}${h.mark}', style: _arabic(context, 34)),
                            _SoundLabel('${l.sound}${h.sound}'),
                          ],
                        ),
                      ),
                  ],
                ),
                if (recited != null) ...[
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () {
                      final s = ref.read(quranRepositoryProvider).surah(recited.$1);
                      ref.read(quranAudioProvider.notifier).playVerse(recited.$1, recited.$2, verseCount: s.verseCount);
                    },
                    icon: const Icon(Icons.volume_up_outlined),
                    label: Text(l10n.hearLetterName(
                        '${ref.read(quranRepositoryProvider).surah(recited.$1).nameTransliterated} ${recited.$1}:${recited.$2}')),
                  ),
                ],
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => ref.setLearned(_coach, 'letter:${l.letter}', !done),
                  icon: Icon(done ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded),
                  label: Text(done ? l10n.markedLearned : l10n.markLearned),
                ),
              ],
            ),
          ),
        );
      }),
    );

// ----------------------------------------------------------------- Harakat

class HarakatScreen extends ConsumerWidget {
  const HarakatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final learning = ref.watch(learningContentProvider);
    final content = (coach: learning.coach, wordAudio: learning.wordAudio);
    final progress = ref.watch(moduleProgressProvider(_coach));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.coachHarakat)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          for (final h in content.coach.harakat)
            Card(
              child: ExpansionTile(
                leading: Text(h.example, style: _arabic(context, 30), textDirection: TextDirection.rtl),
                title: Text('${h.name} · ${h.nameAr}'),
                subtitle: Text('${h.translit} – ${h.description.of(lang)}'),
                trailing: progress['harakah:${h.id}']?.completed == true
                    ? Icon(Icons.check_circle_rounded, color: context.reading.accent)
                    : null,
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  if (content.wordAudio.harakat[h.id] case final example?) ...[
                    WordExample(word: example, caption: l10n.hearInWord),
                    const SizedBox(height: 12),
                  ],
                  if (h.isDrillable)
                    Wrap(
                      textDirection: TextDirection.rtl,
                      spacing: 10,
                      runSpacing: 6,
                      children: [
                        for (final l in content.coach.letters)
                          SizedBox(
                            width: 56,
                            child: Column(
                              children: [
                                Text('${l.vowelCarrier}${h.mark}', style: _arabic(context, 28)),
                                _SoundLabel('${l.sound}${h.sound}', small: true),
                              ],
                            ),
                          ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: () => ref.setLearned(
                          _coach, 'harakah:${h.id}', progress['harakah:${h.id}']?.completed != true),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(progress['harakah:${h.id}']?.completed == true ? l10n.markedLearned : l10n.markLearned),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- Joining

class JoiningScreen extends ConsumerStatefulWidget {
  const JoiningScreen({super.key});

  @override
  ConsumerState<JoiningScreen> createState() => _JoiningScreenState();
}

class _JoiningScreenState extends ConsumerState<JoiningScreen> {
  final _revealed = <String>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final content = ref.watch(learningContentProvider).coach;
    final vocab = ref.watch(quranVocabularyRepositoryProvider);
    final progress = ref.watch(moduleProgressProvider(_coach));
    final nonConnectors = content.letters.where((l) => !l.connects).map((l) => l.letter).join(' ');

    return Scaffold(
      appBar: AppBar(title: Text(l10n.coachJoining)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.joiningIntro, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text(l10n.joiningNonConnectors, style: theme.textTheme.bodyMedium),
          Text(nonConnectors, textDirection: TextDirection.rtl, style: _arabic(context, 30, color: context.reading.accent)),
          const SizedBox(height: 16),
          Text(l10n.joiningExercise.toUpperCase(), style: theme.textTheme.labelSmall),
          const SizedBox(height: 8),
          for (final w in content.joiningWords)
            if (ref.watch(simpleSpellingProvider(w)) case final spelled?)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        QuranVocabularyRepository.letters(spelled).join('  '),
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: _arabic(context, 30),
                      ),
                      if (_revealed.contains(w)) ...[
                        const Icon(Icons.arrow_downward_rounded, size: 18),
                        Text(spelled,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: _arabic(context, 38, color: context.reading.accent)),
                        if (ref.watch(learningContentProvider).wordAudio.joining[w] case final rec?)
                          PronunciationGuideText(
                            ref.watch(transliterationProvider).value?.word(rec.surah, rec.ayah, rec.word),
                            textAlign: TextAlign.center,
                            fontSize: 15,
                          ),
                        Text(l10n.wordOccurrences(vocab.occurrences(w)), textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                        if (ref.watch(learningContentProvider).wordAudio.joining[w] case final rec?)
                          Center(child: PronounceButton(word: rec, label: l10n.hearWord(spelled))),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (!_revealed.contains(w))
                            TextButton(
                              onPressed: () => setState(() => _revealed.add(w)),
                              child: Text(l10n.showJoined),
                            ),
                          TextButton.icon(
                            onPressed: () => ref.setLearned(_coach, 'join:$w', progress['join:$w']?.completed != true),
                            icon: Icon(progress['join:$w']?.completed == true ? Icons.check_circle_rounded : Icons.check_rounded),
                            label: Text(progress['join:$w']?.completed == true ? l10n.markedLearned : l10n.markLearned),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 16),
          Text(l10n.letterForms.toUpperCase(), style: theme.textTheme.labelSmall),
          Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(children: [
                for (final h in ['', l10n.formIsolated, l10n.formInitial, l10n.formMedial, l10n.formFinal])
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Text(h, style: theme.textTheme.labelSmall, textAlign: TextAlign.center),
                  ),
              ]),
              for (final l in content.letters)
                TableRow(children: [
                  Text(l.name, style: theme.textTheme.bodySmall),
                  for (final f in [l.isolated, l.initial, l.medial, l.finalForm])
                    Text(f, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: _arabic(context, 26)),
                ]),
            ],
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------- Reading

class ReadingExercisesScreen extends ConsumerWidget {
  const ReadingExercisesScreen({super.key, required this.level});

  final LearningLevel level;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final exercises = ref.watch(learningContentProvider).coach.reading.where((r) => r.level == level).toList();
    final progress = ref.watch(moduleProgressProvider(_coach));
    final repo = ref.watch(quranRepositoryProvider);
    return Scaffold(
      appBar: AppBar(title: Text('${l10n.coachReading} · ${levelLabel(l10n, level)}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.readingIntro, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 8),
          for (final e in exercises)
            Card(
              child: ListTile(
                leading: Icon(
                  progress['reading:${e.id}']?.completed == true ? Icons.check_circle_rounded : Icons.circle_outlined,
                  color: context.reading.accent,
                ),
                title: Text(repo.surah(e.surah).nameTransliterated),
                subtitle: Text(e.from == e.to ? '${e.surah}:${e.from}' : '${e.surah}:${e.from}–${e.to}'),
                trailing: Text(repo.surah(e.surah).nameArabic,
                    textDirection: TextDirection.rtl, style: _arabic(context, 18, color: context.reading.accent)),
                onTap: () => context.push(Routes.coachReadingExercise(e.id)),
              ),
            ),
        ],
      ),
    );
  }
}

class ReadingExerciseScreen extends ConsumerStatefulWidget {
  const ReadingExerciseScreen({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  ConsumerState<ReadingExerciseScreen> createState() => _ReadingExerciseScreenState();
}

class _ReadingExerciseScreenState extends ConsumerState<ReadingExerciseScreen> with StopsRecitationOnExit {
  bool _meaning = false;
  bool _wordByWord = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final e = ref.watch(learningContentProvider).coach.reading.where((r) => r.id == widget.exerciseId).firstOrNull;
    if (e == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.itemMissing)));
    final repo = ref.watch(quranRepositoryProvider);
    final s = repo.surah(e.surah);
    final done = ref.watch(moduleProgressProvider(_coach))['reading:${e.id}']?.completed == true;
    return Scaffold(
      appBar: AppBar(
        title: Text(s.nameTransliterated),
        actions: [
          IconButton(
            tooltip: l10n.listenFromStart,
            onPressed: () => ref.read(quranAudioProvider.notifier).playFrom(e.surah, e.from, verseCount: s.verseCount),
            icon: const Icon(Icons.play_circle_outline_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          Text(l10n.readingSteps, style: Theme.of(context).textTheme.bodyMedium),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.showMeaning),
            value: _meaning,
            onChanged: (v) => setState(() => _meaning = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.wordByWord),
            subtitle: Text(l10n.wordByWordHint),
            value: _wordByWord,
            onChanged: (v) => setState(() => _wordByWord = v),
          ),
          for (var a = e.from; a <= e.to; a++) ...[
            VerseExampleCard(
              surah: e.surah,
              ayah: a,
              text: repo.verse(VerseRef(e.surah, a)).textUthmani,
              translation: _meaning ? _meaningLang(lang) : null,
              fontSize: 28,
            ),
            if (_wordByWord)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
                child: WordByWord(surah: e.surah, ayah: a, text: repo.verse(VerseRef(e.surah, a)).textUthmani),
              ),
          ],
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => ref.setLearned(_coach, 'reading:${e.id}', !done),
            icon: Icon(done ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded),
            label: Text(done ? l10n.markedRead : l10n.markRead),
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- Vocabulary

class VocabularyScreen extends ConsumerStatefulWidget {
  const VocabularyScreen({super.key, required this.level});

  final LearningLevel level;

  @override
  ConsumerState<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends ConsumerState<VocabularyScreen> with StopsRecitationOnExit {
  String? _open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final content = ref.watch(learningContentProvider);
    final words = content.coach.vocabulary.where((v) => v.level == widget.level).toList();
    final progress = ref.watch(moduleProgressProvider(_coach));
    return Scaffold(
      appBar: AppBar(title: Text('${l10n.coachVocabulary} · ${levelLabel(l10n, widget.level)}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(l10n.vocabularyIntro, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          for (final v in words)
            if (ref.watch(wordInQuranProvider(v.word)) case final info?)
              Card(
                child: Column(
                  children: [
                    ListTile(
                      onTap: () => setState(() => _open = _open == v.word ? null : v.word),
                      leading: IconButton(
                        tooltip: progress['vocab:${v.word}']?.completed == true ? l10n.markedLearned : l10n.markLearned,
                        onPressed: () =>
                            ref.setLearned(_coach, 'vocab:${v.word}', progress['vocab:${v.word}']?.completed != true),
                        icon: Icon(
                          progress['vocab:${v.word}']?.completed == true ? Icons.check_circle_rounded : Icons.circle_outlined,
                          color: context.reading.accent,
                        ),
                      ),
                      title: Text(v.meaning.of(_meaningLang(lang))),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (content.wordAudio.vocabulary[v.word] case final rec?)
                            PronunciationGuideText(ref.watch(transliterationProvider).value?.word(rec.surah, rec.ayah, rec.word)),
                          Text(l10n.wordOccurrences(info.occurrences)),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            info.display,
                            textDirection: TextDirection.rtl,
                            style: AppTypography.quran(color: context.reading.arabicInk, fontSize: 26, height: 1.6),
                          ),
                          if (ref.watch(learningContentProvider).wordAudio.vocabulary[v.word] case final rec?)
                            PronounceButton(word: rec, label: l10n.hearWord(info.display)),
                        ],
                      ),
                    ),
                    if (_open == v.word)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                        child: VerseExampleCard(
                          surah: info.surah,
                          ayah: info.ayah,
                          text: info.text,
                          ranges: [?info.range],
                          translation: _meaningLang(lang),
                          caption: l10n.exampleVerse,
                          fontSize: 24,
                        ),
                      ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- Quiz

class CoachQuizScreen extends ConsumerStatefulWidget {
  const CoachQuizScreen({super.key, required this.kind, this.level, this.seed});

  /// `letters`, `harakat` or `vocab`.
  final String kind;
  final LearningLevel? level;
  final int? seed;

  @override
  ConsumerState<CoachQuizScreen> createState() => _CoachQuizScreenState();
}

class _CoachQuizScreenState extends ConsumerState<CoachQuizScreen> {
  late List<QuizQuestion> _questions = _build();

  String get _item => widget.kind == 'vocab' ? 'quiz:vocab:${(widget.level ?? LearningLevel.beginner).name}' : 'quiz:${widget.kind}';

  List<QuizQuestion> _build() {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final content = ref.read(learningContentProvider).coach;
    final random = Random(widget.seed ?? DateTime.now().microsecondsSinceEpoch);
    List<T> pick<T>(List<T> from, int n) => ([...from]..shuffle(random)).take(n).toList();
    List<String> options(String answer, List<String> pool) {
      final others = pool.where((o) => o != answer).toSet().toList()..shuffle(random);
      return [answer, ...others.take(3)]..shuffle(random);
    }

    switch (widget.kind) {
      case 'letters':
        final names = [for (final l in content.letters) l.name];
        return [
          for (final l in pick(content.letters, 10))
            () {
              final opts = options(l.name, names);
              return QuizQuestion(
                prompt: l10n.quizWhichLetter,
                body: (context) => Center(child: Text(l.letter, style: _arabic(context, 80))),
                options: opts,
                answer: opts.indexOf(l.name),
              );
            }(),
        ];
      case 'harakat':
        final drills = content.harakat.where((h) => h.isDrillable).toList();
        return [
          for (var i = 0; i < 10; i++)
            () {
              final l = content.letters[random.nextInt(content.letters.length)];
              final h = drills[random.nextInt(drills.length)];
              final answer = '${l.sound}${h.sound}';
              final opts = options(answer, [for (final d in drills) '${l.sound}${d.sound}']);
              return QuizQuestion(
                prompt: l10n.quizHowRead,
                body: (context) => Center(child: Text('${l.vowelCarrier}${h.mark}', style: _arabic(context, 80))),
                options: opts,
                answer: opts.indexOf(answer),
              );
            }(),
        ];
      default:
        final level = widget.level ?? LearningLevel.beginner;
        final vocab = ref.read(quranVocabularyRepositoryProvider);
        final words = content.vocabulary.where((v) => v.level == level).toList();
        final meanings = [for (final v in content.vocabulary) v.meaning.of(_meaningLang(lang))];
        return [
          for (final v in pick(words, min(10, words.length)))
            () {
              final answer = v.meaning.of(_meaningLang(lang));
              final opts = options(answer, meanings);
              final display = vocab.lookup(v.word)?.display ?? v.word;
              return QuizQuestion(
                prompt: l10n.quizWordMeaning,
                body: (context) => Center(
                  child: Text(display,
                      textDirection: TextDirection.rtl,
                      style: AppTypography.quran(color: context.reading.arabicInk, fontSize: 48, height: 1.8)),
                ),
                options: opts,
                answer: opts.indexOf(answer),
              );
            }(),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final best = ref.watch(moduleProgressProvider(_coach))[_item]?.bestScore;
    return Scaffold(
      appBar: AppBar(
        title: Text(switch (widget.kind) {
          'letters' => l10n.quizLetters,
          'harakat' => l10n.quizHarakat,
          _ => l10n.quizVocabulary,
        }),
      ),
      body: QuizView(
        key: ObjectKey(_questions),
        questions: _questions,
        bestScore: best,
        onFinished: (p) => ref.recordScore(_coach, _item, p),
        onRestart: () => setState(() => _questions = _build()),
      ),
    );
  }
}

/// A drill sound such as "ba": always shown in English letters (it is the
/// lesson itself), plus Tamil script when the pronunciation guide includes it.
class _SoundLabel extends ConsumerWidget {
  const _SoundLabel(this.latin, {this.small = false});

  final String latin;
  final bool small;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final guide = effectiveGuide(ref.watch(pronunciationGuideChoiceProvider), Localizations.localeOf(context).languageCode);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(Transliteration.tanglish(latin), style: small ? theme.textTheme.labelSmall : theme.textTheme.labelMedium),
        if (guide.showTamil)
          Text(
            Transliteration.tamilScript(latin),
            locale: const Locale('ta'),
            style: (small ? theme.textTheme.labelSmall : theme.textTheme.labelMedium)?.copyWith(color: context.reading.accent),
          ),
      ],
    );
  }
}
