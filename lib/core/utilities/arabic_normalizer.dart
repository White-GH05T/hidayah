/// Normalises Arabic for *search only*. Displayed Quran text is never passed
/// through this – it is always shown exactly as delivered by the source.
///
/// Pure Dart (no Flutter imports) so the database build tool uses the exact
/// same rules as the app, keeping indexed text and queries consistent.
abstract final class ArabicNormalizer {
  // Harakat, Quranic annotation marks, superscript alef, tatweel, etc.
  static final _marks = RegExp(
    '[ؐ-ًؚ-ٰٟۖ-ۜ۟-۪ۨ-ۭـ]',
  );
  static final _spaces = RegExp(r'\s+');

  static String normalize(String input) {
    var s = input.replaceAll(_marks, '');
    s = s
        .replaceAll(RegExp('[آأإٱٲٳ]'), 'ا') // alef forms -> ا
        .replaceAll('ى', 'ي') // ى -> ي
        .replaceAll('ی', 'ي') // Farsi yeh -> ي
        .replaceAll('ة', 'ه') // ة -> ه
        .replaceAll('ؤ', 'و') // ؤ -> و
        .replaceAll('ئ', 'ي') // ئ -> ي
        .replaceAll('ء', '') // standalone hamza
        .replaceAll(RegExp('[۝۞۩]'), ''); // ayah end, rub el hizb, sajdah signs
    return s.replaceAll(_spaces, ' ').trim();
  }

  /// Search forms of [input]. Uthmani spelling marks some long vowels with a
  /// superscript (dagger) alef where the simple spelling sometimes writes a
  /// full alef (ٱلْعَـٰلَمِينَ → العالمين) and sometimes none (ٱلرَّحْمَـٰنِ →
  /// الرحمن), so both readings are searched.
  static Set<String> searchVariants(String input) => {
        normalize(input),
        normalize(input.replaceAll('\u0670', '\u0627')),
      };

  static final _arabicLetter = RegExp('[؀-ۿ]');

  static bool containsArabic(String s) => _arabicLetter.hasMatch(s);
}
