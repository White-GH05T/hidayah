import 'package:meta/meta.dart';

/// Learning content bundled in `assets/data/learning/` (Tajweed lessons,
/// Arabic Coach, Bayan topics). Pure Dart so the content checks can run
/// without Flutter.
///
/// Explanations are written in English and Tamil; Arabic users see the
/// English text. Every file carries a review status so content that a
/// qualified teacher has not yet approved is labelled as such in the app.

enum LearningLevel {
  beginner,
  intermediate,
  advanced;

  static LearningLevel parse(String s) => values.byName(s);
}

/// English + Tamil text. Arabic falls back to English.
@immutable
class Localized {
  const Localized(this.en, this.ta);

  factory Localized.fromJson(Object? json) {
    final m = json! as Map<String, dynamic>;
    return Localized(m['en'] as String, m['ta'] as String);
  }

  final String en;
  final String ta;

  String of(String languageCode) => languageCode == 'ta' ? ta : en;
}

@immutable
class LocalizedList {
  const LocalizedList(this.en, this.ta);

  factory LocalizedList.fromJson(Object? json) {
    final m = json! as Map<String, dynamic>;
    return LocalizedList(
      [for (final s in m['en'] as List) s as String],
      [for (final s in m['ta'] as List) s as String],
    );
  }

  final List<String> en;
  final List<String> ta;

  List<String> of(String languageCode) => languageCode == 'ta' ? ta : en;
}

@immutable
class ReviewInfo {
  const ReviewInfo({required this.status, required this.note});

  factory ReviewInfo.fromJson(Map<String, dynamic> json) =>
      ReviewInfo(status: json['reviewStatus'] as String, note: json['reviewNote'] as String);

  /// `pending` until a qualified teacher has approved the file, then `reviewed`.
  final String status;
  final String note;

  bool get isReviewed => status == 'reviewed';
}

// ---------------------------------------------------------------- Tajweed

@immutable
class LetterGroup {
  const LetterGroup(this.label, this.letters);

  factory LetterGroup.fromJson(Map<String, dynamic> json) =>
      LetterGroup(Localized.fromJson(json['label']), json['letters'] as String);

  final Localized label;

  /// Space-separated Arabic letters.
  final String letters;
}

@immutable
class LessonSection {
  const LessonSection({required this.nameAr, required this.title, required this.text, required this.letters});

  factory LessonSection.fromJson(Map<String, dynamic> json) => LessonSection(
        nameAr: json['nameAr'] as String,
        title: Localized.fromJson(json['title']),
        text: Localized.fromJson(json['text']),
        letters: json['letters'] as String,
      );

  final String nameAr;
  final Localized title;
  final Localized text;
  final String letters;
}

/// A hand-picked example: the words (in search-normalised spelling) are
/// located in the verse's Uthmani text at runtime, and tests check that every
/// example resolves.
@immutable
class CuratedExample {
  const CuratedExample({required this.surah, required this.ayah, required this.words, required this.rule});

  factory CuratedExample.fromJson(Map<String, dynamic> json) {
    final [s, a] = (json['ref'] as String).split(':');
    return CuratedExample(
      surah: int.parse(s),
      ayah: int.parse(a),
      words: (json['words'] as String).split(' '),
      rule: json['rule'] as String,
    );
  }

  final int surah;
  final int ayah;
  final List<String> words;

  /// `izhar`, `izhar_shafawi` or `lam_qamariyyah` – rules the annotation
  /// dataset does not mark because nothing is added to the letter.
  final String rule;
}

@immutable
class TajweedLesson {
  const TajweedLesson({
    required this.id,
    required this.level,
    required this.nameAr,
    required this.title,
    required this.summary,
    required this.body,
    this.letters = const [],
    this.sections = const [],
    this.ruleKeys = const [],
    this.examples = const [],
  });

  factory TajweedLesson.fromJson(Map<String, dynamic> json) => TajweedLesson(
        id: json['id'] as String,
        level: LearningLevel.parse(json['level'] as String),
        nameAr: json['nameAr'] as String,
        title: Localized.fromJson(json['title']),
        summary: Localized.fromJson(json['summary']),
        body: LocalizedList.fromJson(json['body']),
        letters: [for (final l in (json['letters'] as List? ?? const [])) LetterGroup.fromJson(l as Map<String, dynamic>)],
        sections: [
          for (final s in (json['sections'] as List? ?? const [])) LessonSection.fromJson(s as Map<String, dynamic>),
        ],
        ruleKeys: [for (final r in (json['rules'] as List? ?? const [])) r as String],
        examples: [
          for (final e in (json['examples'] as List? ?? const [])) CuratedExample.fromJson(e as Map<String, dynamic>),
        ],
      );

  final String id;
  final LearningLevel level;
  final String nameAr;
  final Localized title;
  final Localized summary;
  final LocalizedList body;
  final List<LetterGroup> letters;
  final List<LessonSection> sections;

  /// Keys of annotated rules (see `TajweedRule.key`) whose real occurrences
  /// are shown as examples and used for practice.
  final List<String> ruleKeys;
  final List<CuratedExample> examples;

  bool get hasPractice => ruleKeys.isNotEmpty;
}

// ------------------------------------------------------------ Arabic Coach

enum Makhraj { jawf, throat, tongue, lips }

@immutable
class CoachLetter {
  const CoachLetter({
    required this.letter,
    required this.nameAr,
    required this.name,
    required this.sound,
    required this.makhraj,
    required this.connects,
    this.recitedIn,
  });

  factory CoachLetter.fromJson(Map<String, dynamic> json) => CoachLetter(
        letter: json['letter'] as String,
        nameAr: json['nameAr'] as String,
        name: json['name'] as String,
        sound: json['sound'] as String,
        makhraj: Makhraj.values.byName(json['makhraj'] as String),
        connects: json['connects'] as bool,
        recitedIn: switch (json['recitedIn']) {
          final String r => (int.parse(r.split(':')[0]), int.parse(r.split(':')[1])),
          _ => null,
        },
      );

  final String letter;
  final String nameAr;

  /// Transliterated name, e.g. "Bāʾ".
  final String name;

  /// Transliteration of the consonant, e.g. "b", "th", "ʿ".
  final String sound;
  final Makhraj makhraj;

  /// False for the six letters that never join to the letter after them.
  final bool connects;

  /// A verse in which the letter's name is recited (the disjointed letters
  /// that open some surahs), as (surah, ayah).
  final (int, int)? recitedIn;

  /// Letter that carries a vowel mark: alif takes its vowel on a hamzah.
  String get vowelCarrier => letter == 'ا' ? 'أ' : letter;

  // Joining forms. The font shapes the letter from its neighbours, so the
  // forms are produced with a zero-width joiner rather than stored.
  static const _zwj = '‍';
  String get isolated => letter;
  String get initial => connects ? '$letter$_zwj' : letter;
  String get medial => connects ? '$_zwj$letter$_zwj' : '$_zwj$letter';
  String get finalForm => '$_zwj$letter';
}

@immutable
class Harakah {
  const Harakah({
    required this.id,
    required this.mark,
    required this.nameAr,
    required this.name,
    required this.sound,
    required this.example,
    required this.translit,
    required this.description,
  });

  factory Harakah.fromJson(Map<String, dynamic> json) => Harakah(
        id: json['id'] as String,
        mark: json['mark'] as String,
        nameAr: json['nameAr'] as String,
        name: json['name'] as String,
        sound: json['sound'] as String,
        example: json['example'] as String,
        translit: json['translit'] as String,
        description: Localized(json['en'] as String, json['ta'] as String),
      );

  final String id;

  /// The combining mark, or empty for the long vowels (written with a letter).
  final String mark;
  final String nameAr;
  final String name;

  /// Vowel added after the consonant, e.g. "a", "an", "ā".
  final String sound;
  final String example;
  final String translit;
  final Localized description;

  /// The three short vowels and three tanween are the marks a learner applies
  /// to every letter in drills.
  bool get isDrillable => const {'fatha', 'kasra', 'damma', 'tanween_fath', 'tanween_kasr', 'tanween_damm'}.contains(id);
}

@immutable
class ReadingExercise {
  const ReadingExercise({required this.id, required this.level, required this.surah, required this.from, required this.to});

  factory ReadingExercise.fromJson(Map<String, dynamic> json) => ReadingExercise(
        id: json['id'] as String,
        level: LearningLevel.parse(json['level'] as String),
        surah: json['surah'] as int,
        from: json['from'] as int,
        to: json['to'] as int,
      );

  final String id;
  final LearningLevel level;
  final int surah;
  final int from;
  final int to;
}

@immutable
class VocabWord {
  const VocabWord({required this.word, required this.level, required this.meaning});

  factory VocabWord.fromJson(Map<String, dynamic> json) => VocabWord(
        word: json['word'] as String,
        level: LearningLevel.parse(json['level'] as String),
        meaning: Localized(json['en'] as String, json['ta'] as String),
      );

  /// Search-normalised spelling, as in the Quran database's search column.
  final String word;
  final LearningLevel level;
  final Localized meaning;
}

@immutable
class ArabicCoachContent {
  const ArabicCoachContent({
    required this.review,
    required this.letters,
    required this.harakat,
    required this.joiningWords,
    required this.reading,
    required this.vocabulary,
  });

  factory ArabicCoachContent.fromJson(Map<String, dynamic> json) => ArabicCoachContent(
        review: ReviewInfo.fromJson(json),
        letters: [for (final l in json['letters'] as List) CoachLetter.fromJson(l as Map<String, dynamic>)],
        harakat: [for (final h in json['harakat'] as List) Harakah.fromJson(h as Map<String, dynamic>)],
        joiningWords: [for (final w in json['joiningWords'] as List) w as String],
        reading: [for (final r in json['reading'] as List) ReadingExercise.fromJson(r as Map<String, dynamic>)],
        vocabulary: [for (final v in json['vocabulary'] as List) VocabWord.fromJson(v as Map<String, dynamic>)],
      );

  final ReviewInfo review;
  final List<CoachLetter> letters;
  final List<Harakah> harakat;
  final List<String> joiningWords;
  final List<ReadingExercise> reading;
  final List<VocabWord> vocabulary;

  CoachLetter? letter(String l) => letters.where((x) => x.letter == l).firstOrNull;
}

// ------------------------------------------------------- Word pronunciation

/// One recorded Quran word: the verse and the word's position among the
/// verse's words (pause marks excluded).
@immutable
class WordRef {
  const WordRef(this.surah, this.ayah, this.word, [this.text]);

  factory WordRef.fromJson(Map<String, dynamic> j) {
    final [s, a] = (j['ref'] as String).split(':');
    return WordRef(int.parse(s), int.parse(a), j['word'] as int, j['text'] as String?);
  }

  final int surah;
  final int ayah;
  final int word;

  /// The word as written in the Uthmani text (letter and vowel examples).
  final String? text;

  String get key => '$surah:$ayah:$word';
}

/// Word-by-word recitation recordings (Quran.com), matched word for word to
/// the app's Quran text by `tool/build_word_audio.dart`.
@immutable
class WordAudioIndex {
  const WordAudioIndex({
    this.source = '',
    this.sourceUrl = '',
    this.audioBase = '',
    this.verses = const {},
    this.letters = const {},
    this.harakat = const {},
    this.vocabulary = const {},
    this.joining = const {},
  });

  factory WordAudioIndex.fromJson(Map<String, dynamic> j) {
    Map<String, WordRef> refs(String k) => {
          for (final MapEntry(:key, :value) in (j[k] as Map<String, dynamic>? ?? const {}).entries)
            key: WordRef.fromJson(value as Map<String, dynamic>),
        };
    return WordAudioIndex(
      source: j['source'] as String,
      sourceUrl: j['sourceUrl'] as String,
      audioBase: j['audioBase'] as String,
      verses: {
        for (final MapEntry(:key, :value) in (j['verses'] as Map<String, dynamic>).entries)
          key: [for (final p in value as List) p as String],
      },
      letters: refs('letters'),
      harakat: refs('harakat'),
      vocabulary: refs('vocabulary'),
      joining: refs('joining'),
    );
  }

  final String source;
  final String sourceUrl;
  final String audioBase;

  /// "surah:ayah" → audio path of each word, in order.
  final Map<String, List<String>> verses;
  final Map<String, WordRef> letters;
  final Map<String, WordRef> harakat;
  final Map<String, WordRef> vocabulary;
  final Map<String, WordRef> joining;

  /// Relative audio path of [w], if recorded.
  String? pathOf(WordRef w) {
    final list = verses['${w.surah}:${w.ayah}'];
    return list == null || w.word < 0 || w.word >= list.length ? null : list[w.word];
  }

  bool hasVerse(int surah, int ayah) => verses.containsKey('$surah:$ayah');
}

// ------------------------------------------------------------------- Bayan

@immutable
class VerseRange {
  const VerseRange(this.surah, this.from, this.to);

  factory VerseRange.parse(String s) {
    final [surah, ayahs] = s.split(':');
    final parts = ayahs.split('-');
    return VerseRange(int.parse(surah), int.parse(parts.first), int.parse(parts.last));
  }

  final int surah;
  final int from;
  final int to;

  @override
  String toString() => from == to ? '$surah:$from' : '$surah:$from-$to';
}

@immutable
class BayanTopic {
  const BayanTopic({
    required this.id,
    required this.nameAr,
    required this.title,
    required this.description,
    required this.verses,
    required this.hadithSearch,
  });

  factory BayanTopic.fromJson(Map<String, dynamic> json) => BayanTopic(
        id: json['id'] as String,
        nameAr: json['nameAr'] as String,
        title: Localized.fromJson(json['title']),
        description: Localized.fromJson(json['description']),
        verses: [for (final v in json['verses'] as List) VerseRange.parse(v as String)],
        hadithSearch: Localized.fromJson(json['hadithSearch']),
      );

  final String id;
  final String nameAr;
  final Localized title;
  final Localized description;

  /// Reading material: verses shown from the app's Quran database.
  final List<VerseRange> verses;

  /// A search term that finds related hadith in the bundled collections.
  final Localized hadithSearch;
}

@immutable
class LearningContent {
  const LearningContent({
    required this.tajweedReview,
    required this.tajweedLessons,
    required this.coach,
    required this.bayanReview,
    required this.bayanTopics,
    this.dailyVerses = const [],
    this.dailyDuas = const [],
    this.wordAudio = const WordAudioIndex(),
  });

  factory LearningContent.fromJson({
    required Map<String, dynamic> tajweed,
    required Map<String, dynamic> coach,
    required Map<String, dynamic> bayan,
    Map<String, dynamic> daily = const {},
    Map<String, dynamic>? wordAudio,
  }) =>
      LearningContent(
        tajweedReview: ReviewInfo.fromJson(tajweed),
        tajweedLessons: [
          for (final l in tajweed['lessons'] as List) TajweedLesson.fromJson(l as Map<String, dynamic>),
        ],
        coach: ArabicCoachContent.fromJson(coach),
        bayanReview: ReviewInfo.fromJson(bayan),
        bayanTopics: [for (final t in bayan['topics'] as List) BayanTopic.fromJson(t as Map<String, dynamic>)],
        dailyVerses: [for (final r in (daily['verses'] as List? ?? const [])) _ref(r as String)],
        dailyDuas: [for (final r in (daily['duas'] as List? ?? const [])) _ref(r as String)],
        wordAudio: wordAudio == null ? const WordAudioIndex() : WordAudioIndex.fromJson(wordAudio),
      );

  static (int, int) _ref(String s) {
    final [a, b] = s.split(':');
    return (int.parse(a), int.parse(b));
  }

  static const tajweedAsset = 'assets/data/learning/tajweed_lessons.json';
  static const coachAsset = 'assets/data/learning/arabic_coach.json';
  static const bayanAsset = 'assets/data/learning/bayan_topics.json';
  static const dailyAsset = 'assets/data/learning/daily.json';
  static const wordAudioAsset = 'assets/data/learning/word_audio.json';

  final ReviewInfo tajweedReview;
  final List<TajweedLesson> tajweedLessons;
  final ArabicCoachContent coach;
  final ReviewInfo bayanReview;
  final List<BayanTopic> bayanTopics;

  /// Verse references for the dashboard's Daily Verse and Daily Dua.
  final List<(int, int)> dailyVerses;
  final List<(int, int)> dailyDuas;

  /// Word pronunciation recordings for the Arabic Coach.
  final WordAudioIndex wordAudio;

  TajweedLesson? lesson(String id) => tajweedLessons.where((l) => l.id == id).firstOrNull;
  BayanTopic? topic(String id) => bayanTopics.where((t) => t.id == id).firstOrNull;
}
