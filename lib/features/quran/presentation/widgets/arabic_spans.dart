import 'package:flutter/material.dart';

import '../../domain/entities/tajweed.dart';

/// Builds the Arabic text of a verse, colour-coding tajweed rules when
/// [tajweed] is given. Only the colour changes between child spans – font,
/// size and shaping attributes are inherited unchanged, so the text is laid
/// out exactly as without colouring.
///
/// Overlapping annotations: the narrower (more specific) one wins.
InlineSpan arabicSpan(String text, {List<TajweedSpan>? tajweed, Brightness brightness = Brightness.light}) {
  if (tajweed == null || tajweed.isEmpty) return TextSpan(text: text);
  final colors = List<Color?>.filled(text.length, null);
  final ordered = [...tajweed]..sort((a, b) => (b.end - b.start).compareTo(a.end - a.start));
  for (final s in ordered) {
    final color = s.rule.colorFor(brightness);
    for (var i = s.start.clamp(0, text.length); i < s.end.clamp(0, text.length); i++) {
      colors[i] = color;
    }
  }
  final children = <TextSpan>[];
  var start = 0;
  for (var i = 1; i <= text.length; i++) {
    if (i == text.length || colors[i] != colors[start]) {
      final c = colors[start];
      children.add(TextSpan(text: text.substring(start, i), style: c == null ? null : TextStyle(color: c)));
      start = i;
    }
  }
  return TextSpan(children: children);
}

/// Arabic-Indic digits for verse numbers inside Arabic text.
String arabicIndicDigits(int n) =>
    n.toString().split('').map((d) => String.fromCharCode(0x0660 + int.parse(d))).join();
