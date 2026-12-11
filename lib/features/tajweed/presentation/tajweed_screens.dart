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
import '../../quran/domain/entities/tajweed.dart';
import '../data/tajweed_examples_repository.dart';

final tajweedExamplesRepositoryProvider = Provider<TajweedExamplesRepository>(
  (ref) => TajweedExamplesRepository(ref.watch(quranDatabaseProvider)),
);

/// Seed for practice questions: null in the app (a new set each time);
/// fixed in tests so a run is reproducible.
final practiceSeedProvider = Provider<int?>((ref) => null);

/// Examples are fixed for a given database, so each rule is queried once.
final ruleExamplesProvider = Provider.family<List<RuleExample>, String>(
  (ref, key) => ref.watch(tajweedExamplesRepositoryProvider).examplesForRule(key),
);

final curatedExamplesProvider = Provider.family<List<RuleExample>, String>((ref, lessonId) {
  final lesson = ref.watch(learningContentProvider).lesson(lessonId);
  final repo = ref.watch(tajweedExamplesRepositoryProvider);
  return [for (final e in lesson?.examples ?? const <CuratedExample>[]) ?repo.resolve(e)];
});

/// Rule names for annotated rules and for the three rules the annotation
/// dataset does not mark.
(String ar, String en, String ta) tajweedRuleNames(String key) =>
    TajweedRule.fromKey(key)?.names ??
    switch (key) {
      'izhar' => ('إظهار حلقي', 'Iẓhār ḥalqī (clear)', 'இழ்ஹார் ஹல்கீ (தெளிவு)'),
      'izhar_shafawi' => ('إظهار شفوي', 'Iẓhār shafawī (clear meem)', 'இழ்ஹார் ஷஃபவீ (தெளிவான மீம்)'),
      'lam_qamariyyah' => ('اللام القمرية', 'Lām qamariyyah (pronounced lām)', 'லாம் கமரிய்யா (ஒலிக்கும் லாம்)'),
      _ => (key, key, key),
    };

String tajweedRuleLabel(String key, String lang) {
  final (ar, en, ta) = tajweedRuleNames(key);
  return switch (lang) {
    'ar' => ar,
    'ta' => ta,
    _ => en,
  };
}

Color tajweedRuleColor(BuildContext context, String key) =>
    TajweedRule.fromKey(key)?.colorFor(Theme.of(context).brightness) ?? context.reading.accent;

class TajweedHomeScreen extends ConsumerWidget {
  const TajweedHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final content = ref.watch(learningContentProvider);
    final progress = ref.watch(moduleProgressProvider(LearningModules.tajweed));
    final lessons = content.tajweedLessons;
    final done = lessons.where((l) => progress['lesson:${l.id}']?.completed == true).length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moduleTajweed)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          ReviewNotice(review: content.tajweedReview),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.lessonsProgress(done, lessons.length), style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(value: lessons.isEmpty ? 0 : done / lessons.length),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: () => context.push(Routes.tajweedPractice()),
                    icon: const Icon(Icons.quiz_outlined),
                    label: Text(l10n.practiceAllRules),
                  ),
                ],
              ),
            ),
          ),
          for (final level in LearningLevel.values) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
              child: Text(levelLabel(l10n, level).toUpperCase(), style: theme.textTheme.labelSmall),
            ),
            for (final lesson in lessons.where((l) => l.level == level))
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(16, 6, 12, 6),
                  title: Text(lesson.title.of(lang)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        lesson.nameAr,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 15, color: context.reading.accent),
                      ),
                      Text(lesson.summary.of(lang)),
                    ],
                  ),
                  leading: Icon(
                    progress['lesson:${lesson.id}']?.completed == true ? Icons.check_circle_rounded : Icons.circle_outlined,
                    color: context.reading.accent,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push(Routes.tajweedLesson(lesson.id)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class TajweedLessonScreen extends ConsumerStatefulWidget {
  const TajweedLessonScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  ConsumerState<TajweedLessonScreen> createState() => _TajweedLessonScreenState();
}

class _TajweedLessonScreenState extends ConsumerState<TajweedLessonScreen> with StopsRecitationOnExit {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final content = ref.watch(learningContentProvider);
    final lesson = content.lesson(widget.lessonId);
    if (lesson == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.itemMissing)));
    final learned = ref.watch(moduleProgressProvider(LearningModules.tajweed))['lesson:${lesson.id}']?.completed == true;
    final reading = context.reading;

    Widget letters(String s, {double size = 26}) => Wrap(
          textDirection: TextDirection.rtl,
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final l in s.split(' '))
              Container(
                constraints: const BoxConstraints(minWidth: 44),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(color: reading.surfaceAlt, borderRadius: BorderRadius.circular(10)),
                child: Text(l,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: size, color: reading.arabicInk)),
              ),
          ],
        );

    final curated = ref.watch(curatedExamplesProvider(lesson.id));
    final curatedRules = {for (final e in curated) e.ruleKey};

    return Scaffold(
      appBar: AppBar(title: Text(lesson.title.of(lang))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(lesson.nameAr,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 30, color: reading.accent)),
          const SizedBox(height: 12),
          for (final p in lesson.body.of(lang))
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(p, style: theme.textTheme.bodyLarge)),
          for (final g in lesson.letters) ...[
            const SizedBox(height: 6),
            Text(g.label.of(lang), style: theme.textTheme.titleSmall),
            const SizedBox(height: 6),
            letters(g.letters),
            const SizedBox(height: 8),
          ],
          for (final s in lesson.sections)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(s.title.of(lang), style: theme.textTheme.titleSmall)),
                        Text(s.nameAr,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 17, color: reading.accent)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(s.text.of(lang), style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 10),
                    letters(s.letters, size: 22),
                  ],
                ),
              ),
            ),
          if (lesson.ruleKeys.isNotEmpty || curated.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(l10n.quranExamples.toUpperCase(), style: theme.textTheme.labelSmall),
            const SizedBox(height: 4),
            Text(l10n.quranExamplesNote, style: theme.textTheme.bodySmall),
          ],
          for (final key in [...curatedRules, ...lesson.ruleKeys]) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 6),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(color: tajweedRuleColor(context, key), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(tajweedRuleLabel(key, lang), style: theme.textTheme.titleSmall)),
                  Text(tajweedRuleNames(key).$1,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 15, color: reading.accent)),
                ],
              ),
            ),
            for (final ex in curatedRules.contains(key) ? curated.where((e) => e.ruleKey == key) : ref.watch(ruleExamplesProvider(key)))
              VerseExampleCard(
                surah: ex.surah,
                ayah: ex.ayah,
                text: ex.text,
                ranges: ex.ranges,
                highlight: tajweedRuleColor(context, key),
              ),
          ],
          const SizedBox(height: 20),
          if (lesson.hasPractice)
            FilledButton.icon(
              onPressed: () => context.push(Routes.tajweedPractice(lesson: lesson.id)),
              icon: const Icon(Icons.quiz_outlined),
              label: Text(l10n.practiceThisRule),
            ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => ref.setLearned(LearningModules.tajweed, 'lesson:${lesson.id}', !learned),
            icon: Icon(learned ? Icons.check_circle_rounded : Icons.check_circle_outline_rounded),
            label: Text(learned ? l10n.markedStudied : l10n.markStudied),
          ),
        ],
      ),
    );
  }
}

/// Identify-the-rule practice on real annotated verses.
class TajweedPracticeScreen extends ConsumerStatefulWidget {
  const TajweedPracticeScreen({super.key, this.lessonId, this.seed});

  /// Null: all annotated rules.
  final String? lessonId;

  /// Fixed in tests for reproducible questions.
  final int? seed;

  @override
  ConsumerState<TajweedPracticeScreen> createState() => _TajweedPracticeScreenState();
}

class _TajweedPracticeScreenState extends ConsumerState<TajweedPracticeScreen> with StopsRecitationOnExit {
  late List<PracticeQuestion> _questions = _generate();

  List<PracticeQuestion> _generate() {
    final content = ref.read(learningContentProvider);
    final lesson = widget.lessonId == null ? null : content.lesson(widget.lessonId!);
    // Grey "not pronounced" rules share one colour and are easy to confuse
    // with each other, so practice uses the rules that change the sound.
    const excluded = {'hamzat_wasl', 'silent', 'idghaam_mutajaanisain', 'idghaam_mutaqaaribain'};
    final all = [for (final r in TajweedRule.values) if (!excluded.contains(r.key)) r.key];
    final keys = lesson?.ruleKeys.where((k) => !excluded.contains(k)).toList() ?? all;
    return ref.read(tajweedExamplesRepositoryProvider).practice(
          keys.isEmpty ? all : keys,
          distractorPool: all,
          seed: widget.seed ?? ref.read(practiceSeedProvider) ?? DateTime.now().microsecondsSinceEpoch,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final item = 'practice:${widget.lessonId ?? 'all'}';
    final best = ref.watch(moduleProgressProvider(LearningModules.tajweed))[item]?.bestScore;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tajweedPractice)),
      body: QuizView(
        key: ObjectKey(_questions),
        questions: [
          for (final q in _questions)
            QuizQuestion(
              prompt: l10n.whichRuleApplies,
              body: (context) => VerseExampleCard(
                surah: q.example.surah,
                ayah: q.example.ayah,
                text: q.example.text,
                ranges: q.example.ranges,
                // A neutral highlight: the rule colour would give the answer away.
                highlight: context.reading.accent,
              ),
              options: [for (final o in q.options) tajweedRuleLabel(o, lang)],
              answer: q.options.indexOf(q.answer),
            ),
        ],
        bestScore: best,
        onFinished: (percent) => ref.recordScore(LearningModules.tajweed, item, percent),
        onRestart: () => setState(() => _questions = _generate()),
      ),
    );
  }
}
