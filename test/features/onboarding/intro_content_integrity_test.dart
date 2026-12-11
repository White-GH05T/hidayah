import 'dart:convert';
import 'dart:io';

import 'package:hidayah/features/onboarding/data/repositories/asset_intro_content_repository.dart';
import 'package:hidayah/features/onboarding/domain/entities/intro_content.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the bundled introduction content against accidental edits.
void main() {
  late IntroContent content;
  late Map<String, dynamic> raw;

  setUpAll(() {
    raw = jsonDecode(File('assets/data/onboarding/al_alaq_intro.json').readAsStringSync())
        as Map<String, dynamic>;
    content = parseIntroContent(raw);
  });

  final arabicOnly = RegExp(r'^[؀-ۿݐ-ݿࢠ-ࣿﭐ-﷿ﹰ-﻿\s]+$');

  test('contains exactly Surah Al-Alaq 96:1–5 in order', () {
    expect(content.surahNumber, 96);
    expect(content.verses.map((v) => v.surah).toSet(), {96});
    expect(content.verses.map((v) => v.ayah).toList(), [1, 2, 3, 4, 5]);
  });

  test('Arabic is pure Arabic script and Bismillah is separate from verse 1', () {
    for (final v in [content.bismillah, ...content.verses, content.duaSourceVerse]) {
      expect(v.arabic, matches(arabicOnly), reason: '${v.reference} has non-Arabic characters');
    }
    expect(content.verses.first.arabic.startsWith(content.bismillah.arabic), isFalse);
    expect(content.verses.first.arabic, startsWith('ٱقْرَأْ'));
  });

  test('every verse has English and Tamil translations', () {
    for (final v in [...content.verses, content.duaSourceVerse]) {
      expect(v.translations['en'], isNotEmpty);
      expect(v.translations['ta'], isNotEmpty);
      expect(v.translations['en'], isNot(contains(RegExp(r'\[\d+\]'))));
    }
  });

  test('dua source verse is Ta-Ha 20:114 and contains the dua', () {
    final v = content.duaSourceVerse;
    expect(v.reference, '20:114');
    expect(v.arabic, contains('زِدْنِى عِلْمًا'));
    expect(v.translations['en'], contains('increase me in knowledge'));
  });

  test('attribution and Tanzil licence notice are preserved', () {
    final a = content.attribution;
    expect(a.arabicSource, 'Tanzil Project');
    expect(a.arabicNotice, contains('CHANGING IT IS NOT ALLOWED'));
    expect(a.translations.keys, containsAll(['en', 'ta']));
    expect(a.translations['en']!.title, isNotEmpty);
    expect(a.reciter, isNotEmpty);
  });

  test('recitation audio is bundled for Bismillah and every verse', () {
    expect(content.recitationTracks, hasLength(6));
    for (final path in content.recitationTracks) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: path);
      expect(file.lengthSync(), greaterThan(10 * 1024), reason: path);
    }
  });
}
