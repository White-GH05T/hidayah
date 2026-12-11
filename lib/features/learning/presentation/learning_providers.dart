import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/services/database_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../prayer_times/presentation/controllers/prayer_providers.dart';
import '../data/learning_progress_repository.dart';
import '../domain/learning_content.dart';

/// Loaded in `main()` (it is small) and injected, so every learning screen
/// can read it synchronously.
final learningContentProvider = Provider<LearningContent>(
  (ref) => throw UnimplementedError('learningContentProvider must be overridden'),
);

Future<LearningContent> loadLearningContent([AssetBundle? bundle]) async {
  final b = bundle ?? rootBundle;
  final (t, c, y, d, w) = await (
    b.loadString(LearningContent.tajweedAsset),
    b.loadString(LearningContent.coachAsset),
    b.loadString(LearningContent.bayanAsset),
    b.loadString(LearningContent.dailyAsset),
    b.loadString(LearningContent.wordAudioAsset),
  ).wait;
  return LearningContent.fromJson(
    tajweed: jsonDecode(t) as Map<String, dynamic>,
    coach: jsonDecode(c) as Map<String, dynamic>,
    bayan: jsonDecode(y) as Map<String, dynamic>,
    daily: jsonDecode(d) as Map<String, dynamic>,
    wordAudio: jsonDecode(w) as Map<String, dynamic>,
  );
}

final learningProgressRepositoryProvider = Provider<LearningProgressRepository>(
  (ref) => LearningProgressRepository(ref.watch(userDatabaseProvider), ref.watch(clockProvider)),
);

class _Revision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

/// Bumped after every progress write so progress views rebuild.
final learningRevisionProvider = NotifierProvider<_Revision, int>(_Revision.new);

final moduleProgressProvider = Provider.family<Map<String, ProgressEntry>, String>((ref, module) {
  ref.watch(learningRevisionProvider);
  return ref.read(learningProgressRepositoryProvider).module(module);
});

final learningSummaryProvider = Provider<LearningSummary>((ref) {
  ref.watch(learningRevisionProvider);
  return ref.read(learningProgressRepositoryProvider).summary();
});

abstract final class LearningModules {
  static const tajweed = 'tajweed';
  static const coach = 'coach';
}

extension LearningProgressActions on WidgetRef {
  void setLearned(String module, String item, bool learned) {
    read(learningProgressRepositoryProvider).setCompleted(module, item, learned);
    read(learningRevisionProvider.notifier).bump();
  }

  void recordScore(String module, String item, int percent) {
    read(learningProgressRepositoryProvider).recordScore(module, item, percent);
    read(learningRevisionProvider.notifier).bump();
  }
}

String levelLabel(AppLocalizations l10n, LearningLevel level) => switch (level) {
      LearningLevel.beginner => l10n.levelBeginner,
      LearningLevel.intermediate => l10n.levelIntermediate,
      LearningLevel.advanced => l10n.levelAdvanced,
    };

/// Shown on learning screens until a qualified teacher approves the content.
class ReviewNotice extends StatelessWidget {
  const ReviewNotice({super.key, required this.review});

  final ReviewInfo review;

  @override
  Widget build(BuildContext context) {
    if (review.isReviewed) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      color: context.reading.surfaceAlt,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.fact_check_outlined, size: 18, color: context.reading.accent),
            const SizedBox(width: 8),
            Expanded(child: Text(l10n.contentPendingReview, style: theme.textTheme.bodySmall)),
          ],
        ),
      ),
    );
  }
}
