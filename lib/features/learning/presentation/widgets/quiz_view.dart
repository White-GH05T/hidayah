import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';

@immutable
class QuizQuestion {
  const QuizQuestion({required this.prompt, required this.body, required this.options, required this.answer, this.optionStyle});

  final String prompt;
  final WidgetBuilder body;
  final List<String> options;

  /// Index of the correct option.
  final int answer;

  /// e.g. an Arabic font when the options are Arabic.
  final TextStyle? optionStyle;
}

/// Multiple-choice quiz: one question at a time, immediate feedback with the
/// correct answer shown, and a score at the end.
class QuizView extends StatefulWidget {
  const QuizView({
    super.key,
    required this.questions,
    required this.onFinished,
    required this.onRestart,
    this.bestScore,
  });

  final List<QuizQuestion> questions;

  /// Called once with the score in percent.
  final ValueChanged<int> onFinished;
  final VoidCallback onRestart;
  final int? bestScore;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _index = 0;
  int _correct = 0;
  int? _chosen;
  bool _finished = false;

  void _choose(int i) {
    if (_chosen != null) return;
    setState(() {
      _chosen = i;
      if (i == widget.questions[_index].answer) _correct++;
    });
  }

  void _next() {
    setState(() {
      if (_index + 1 >= widget.questions.length) {
        _finished = true;
        widget.onFinished((_correct * 100 / widget.questions.length).round());
      } else {
        _index++;
        _chosen = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    if (widget.questions.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(l10n.quizUnavailable)));
    }
    if (_finished) {
      final percent = (_correct * 100 / widget.questions.length).round();
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(percent >= 80 ? Icons.emoji_events_outlined : Icons.school_outlined, size: 56, color: reading.accent),
              const SizedBox(height: 16),
              Text(l10n.quizScore(_correct, widget.questions.length), style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              if (widget.bestScore != null) Text(l10n.bestScore(widget.bestScore!), style: theme.textTheme.bodySmall),
              const SizedBox(height: 24),
              FilledButton.icon(onPressed: widget.onRestart, icon: const Icon(Icons.replay_rounded), label: Text(l10n.tryAgain)),
            ],
          ),
        ),
      );
    }

    final q = widget.questions[_index];
    const good = Color(0xFF2E9E6A), bad = Color(0xFFC0392B);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [
        LinearProgressIndicator(value: (_index + 1) / widget.questions.length),
        const SizedBox(height: 8),
        Text(l10n.questionOf(_index + 1, widget.questions.length), style: theme.textTheme.labelSmall),
        const SizedBox(height: 12),
        Text(q.prompt, style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        q.body(context),
        const SizedBox(height: 12),
        for (final (i, option) in q.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                backgroundColor: _chosen == null
                    ? null
                    : i == q.answer
                        ? good.withValues(alpha: 0.14)
                        : i == _chosen
                            ? bad.withValues(alpha: 0.12)
                            : null,
                side: BorderSide(
                  color: _chosen == null
                      ? theme.colorScheme.outlineVariant
                      : i == q.answer
                          ? good
                          : i == _chosen
                              ? bad
                              : theme.colorScheme.outlineVariant,
                ),
              ),
              onPressed: () => _choose(i),
              child: Row(
                children: [
                  Expanded(child: Text(option, style: q.optionStyle)),
                  if (_chosen != null && i == q.answer) const Icon(Icons.check_rounded, color: good),
                  if (_chosen == i && i != q.answer) const Icon(Icons.close_rounded, color: bad),
                ],
              ),
            ),
          ),
        if (_chosen != null) ...[
          const SizedBox(height: 4),
          Text(
            _chosen == q.answer ? l10n.answerCorrect : l10n.answerWrong(q.options[q.answer]),
            style: theme.textTheme.bodyMedium?.copyWith(color: _chosen == q.answer ? good : bad),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _next,
            child: Text(_index + 1 >= widget.questions.length ? l10n.seeScore : l10n.nextQuestion),
          ),
        ],
      ],
    );
  }
}
