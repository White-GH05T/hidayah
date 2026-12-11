import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/preferences_service.dart';

/// What happens when the finger reaches a verse.
enum FingerReadingAction {
  /// Only highlight the verse and the word under the finger.
  highlightOnly,

  /// Highlight and recite that verse once.
  highlightAndRecite,

  /// Highlight and show the verse's translation.
  highlightAndTranslation,

  /// Recite from that verse onwards; the highlight follows the recitation.
  reciteAndAdvance,
}

/// Highlight colours, chosen to stay readable under dark Arabic ink and in
/// dark mode (they are applied with transparency).
const fingerHighlightColors = <Color>[
  Color(0xFFE2B857), // gold
  Color(0xFF6FC2A0), // mint
  Color(0xFF7DB4E6), // sky
  Color(0xFFE79AA8), // rose
  Color(0xFFB59BE0), // lavender
];

@immutable
class FingerReadingPreferences {
  const FingerReadingPreferences({
    this.action = FingerReadingAction.highlightOnly,
    this.colorIndex = 0,
    this.haptics = true,
    this.highlightWord = true,
  });

  final FingerReadingAction action;
  final int colorIndex;

  /// A gentle tick when the finger moves onto a new verse.
  final bool haptics;

  /// Also mark the word under the finger (in addition to the verse).
  final bool highlightWord;

  Color get color => fingerHighlightColors[colorIndex.clamp(0, fingerHighlightColors.length - 1)];

  FingerReadingPreferences copyWith({
    FingerReadingAction? action,
    int? colorIndex,
    bool? haptics,
    bool? highlightWord,
  }) =>
      FingerReadingPreferences(
        action: action ?? this.action,
        colorIndex: colorIndex ?? this.colorIndex,
        haptics: haptics ?? this.haptics,
        highlightWord: highlightWord ?? this.highlightWord,
      );

  Map<String, Object> toJson() =>
      {'action': action.name, 'colorIndex': colorIndex, 'haptics': haptics, 'highlightWord': highlightWord};

  factory FingerReadingPreferences.fromJson(Map<String, dynamic> j) => FingerReadingPreferences(
        action: FingerReadingAction.values
            .firstWhere((a) => a.name == j['action'], orElse: () => FingerReadingAction.highlightOnly),
        colorIndex: (j['colorIndex'] as int? ?? 0).clamp(0, fingerHighlightColors.length - 1),
        haptics: j['haptics'] as bool? ?? true,
        highlightWord: j['highlightWord'] as bool? ?? true,
      );
}

class FingerReadingPreferencesController extends Notifier<FingerReadingPreferences> {
  @override
  FingerReadingPreferences build() {
    final raw = ref.read(preferencesServiceProvider).fingerReadingPreferences;
    if (raw == null) return const FingerReadingPreferences();
    try {
      return FingerReadingPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return const FingerReadingPreferences();
    }
  }

  Future<void> update(FingerReadingPreferences Function(FingerReadingPreferences) change) async {
    state = change(state);
    await ref.read(preferencesServiceProvider).setFingerReadingPreferences(jsonEncode(state.toJson()));
  }
}

final fingerReadingPreferencesProvider =
    NotifierProvider<FingerReadingPreferencesController, FingerReadingPreferences>(
  FingerReadingPreferencesController.new,
);

/// Where the finger is: a verse, and optionally a word range in its Arabic.
@immutable
class FingerPosition {
  const FingerPosition(this.ayah, [this.word]);

  final int ayah;

  /// UTF-16 range of the word under the finger in the displayed Arabic.
  final TextRange? word;

  @override
  bool operator ==(Object other) => other is FingerPosition && other.ayah == ayah && other.word == word;

  @override
  int get hashCode => Object.hash(ayah, word);
}
