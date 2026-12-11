import 'package:meta/meta.dart';

enum DuaCategory { family, health, knowledge, work, protection, gratitude, personal }

/// A personal dua written by the user. Stored only on this device.
@immutable
class Dua {
  const Dua({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    this.body = '',
    this.privateNotes,
    this.answered = false,
    this.answeredAt,
    this.important = false,
    this.updatedAt,
  });

  final int id;
  final String title;
  final String body;
  final DuaCategory category;
  final String? privateNotes;

  /// The date the user associates with the dua.
  final DateTime date;
  final bool answered;
  final DateTime? answeredAt;
  final bool important;
  final DateTime? updatedAt;

  Dua copyWith({
    String? title,
    String? body,
    DuaCategory? category,
    String? privateNotes,
    DateTime? date,
    bool? answered,
    DateTime? answeredAt,
    bool clearAnsweredAt = false,
    bool? important,
  }) =>
      Dua(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        category: category ?? this.category,
        privateNotes: privateNotes ?? this.privateNotes,
        date: date ?? this.date,
        answered: answered ?? this.answered,
        answeredAt: clearAnsweredAt ? null : answeredAt ?? this.answeredAt,
        important: important ?? this.important,
        updatedAt: updatedAt,
      );
}

enum DuaFilter { all, active, answered, important }
