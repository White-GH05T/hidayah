/// Pronunciation helpers built from a Latin transliteration of Arabic (the
/// Quran.com word transliteration, e.g. `al-ḥamdu`, `naʿbudu`).
///
/// * [tanglish]: the same, in plain English letters as Tamil speakers type
///   them (ā → aa, ī → ee, ū → oo, ḥ → h, ʿ → ').
/// * [tamilScript]: written in Tamil letters, following the usual Tamil
///   Muslim conventions (ஃப for f, ஃக for kh/gh, ள for ḍ/ẓ, ஸ for s-sounds,
///   ஃ for a silent ʿ). Tamil has no letters for several Arabic sounds, so
///   this is an approximate reading aid, never a substitute for the Arabic.
///
/// Pure Dart and rule-based: the same input always gives the same output.
abstract final class Transliteration {
  static const _tanglish = {
    'ā': 'aa', 'ī': 'ee', 'ū': 'oo',
    'Ā': 'Aa', 'Ī': 'Ee', 'Ū': 'Oo',
    'ḥ': 'h', 'Ḥ': 'H', 'ṣ': 's', 'Ṣ': 'S', 'ḍ': 'd', 'Ḍ': 'D',
    'ṭ': 't', 'Ṭ': 'T', 'ẓ': 'z', 'Ẓ': 'Z',
    'ʿ': "'", 'ʾ': "'",
  };

  static String tanglish(String latin) {
    final b = StringBuffer();
    for (final ch in latin.split('')) {
      b.write(_tanglish[ch] ?? ch);
    }
    return b.toString();
  }

  // Consonant phonemes, longest first, and their Tamil letters (without the
  // vowel). A leading ஃ marks sounds Tamil writes with the aytham.
  static const _consonants = <String, String>{
    'kh': 'ஃக', 'gh': 'ஃக', 'sh': 'ஷ', 'th': 'ஸ', 'dh': 'த',
    'b': 'ப', 't': 'த', 'j': 'ஜ', 'ḥ': 'ஹ', 'd': 'த', 'r': 'ர', 'z': 'ஸ',
    's': 'ஸ', 'ṣ': 'ஸ', 'ḍ': 'ள', 'ṭ': 'த', 'ẓ': 'ள', 'f': 'ஃப', 'q': 'க',
    'k': 'க', 'l': 'ல', 'm': 'ம', 'n': 'ன', 'h': 'ஹ', 'w': 'வ', 'y': 'ய',
    'g': 'க', 'p': 'ப', 'v': 'வ',
  };

  static const _vowelSigns = {'a': '', 'ā': 'ா', 'i': 'ி', 'ī': 'ீ', 'u': 'ு', 'ū': 'ூ', 'e': 'ெ', 'o': 'ொ'};
  static const _vowelLetters = {'a': 'அ', 'ā': 'ஆ', 'i': 'இ', 'ī': 'ஈ', 'u': 'உ', 'ū': 'ஊ', 'e': 'எ', 'o': 'ஒ'};
  static const _pulli = '்';

  static String tamilScript(String latin) =>
      latin.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).map(_tamilWord).join(' ');

  static String _tamilWord(String word) {
    // Hyphens join a prefix (al-, wa-, l-); apostrophes only separate
    // syllables (bis'mi). Neither is pronounced.
    final s = word.toLowerCase().replaceAll(RegExp(r"[-'’]"), '');
    final out = StringBuffer();
    var i = 0;
    var atStart = true;
    while (i < s.length) {
      final ch = s[i];
      if (ch == 'ʿ' || ch == 'ʾ') {
        // Glottal sounds: before a vowel the vowel stands alone; otherwise
        // ʿ is written ஃ.
        final next = i + 1 < s.length ? s[i + 1] : '';
        if (!_vowelLetters.containsKey(next) && ch == 'ʿ') out.write('ஃ');
        i++;
        atStart = false;
        if (_vowelLetters.containsKey(next)) {
          out.write(_vowelLetters[next]);
          i++;
        }
        continue;
      }
      if (_vowelLetters.containsKey(ch)) {
        out.write(_vowelLetters[ch]);
        i++;
        atStart = false;
        continue;
      }
      String? key;
      for (final k in [if (i + 1 < s.length) s.substring(i, i + 2), ch]) {
        if (_consonants.containsKey(k)) {
          key = k;
          break;
        }
      }
      if (key == null) {
        // Anything else (digits, punctuation) is kept as it is.
        out.write(ch);
        i++;
        continue;
      }
      var letter = _consonants[key]!;
      if (key == 'n' && atStart) letter = 'ந';
      i += key.length;
      final next = i < s.length ? s[i] : '';
      if (_vowelSigns.containsKey(next)) {
        out.write('$letter${_vowelSigns[next]}');
        i++;
      } else {
        out.write('$letter$_pulli');
      }
      atStart = false;
    }
    return out.toString();
  }
}
