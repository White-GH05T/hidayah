import 'package:meta/meta.dart';

enum NoteKind { question, note }

enum NoteCategory { salah, quran, hadith, history, daily, other }

/// A question or learning note written by the user. Answers are recorded by
/// the user from qualified sources; the app never generates religious answers.
@immutable
class StudyNote {
  const StudyNote({
    required this.id,
    required this.kind,
    required this.title,
    required this.category,
    this.body = '',
    this.references,
    this.answered = false,
    this.answer,
    this.important = false,
    this.updatedAt,
  });

  final int id;
  final NoteKind kind;
  final String title;
  final String body;
  final NoteCategory category;
  final String? references;
  final bool answered;
  final String? answer;
  final bool important;
  final DateTime? updatedAt;

  StudyNote copyWith({
    NoteKind? kind,
    String? title,
    String? body,
    NoteCategory? category,
    String? references,
    bool? answered,
    String? answer,
    bool? important,
  }) =>
      StudyNote(
        id: id,
        kind: kind ?? this.kind,
        title: title ?? this.title,
        body: body ?? this.body,
        category: category ?? this.category,
        references: references ?? this.references,
        answered: answered ?? this.answered,
        answer: answer ?? this.answer,
        important: important ?? this.important,
        updatedAt: updatedAt,
      );
}

enum NoteFilter { all, questions, unanswered, notes, important }
