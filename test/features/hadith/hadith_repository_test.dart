import 'package:hidayah/core/utilities/arabic_normalizer.dart';
import 'package:hidayah/features/hadith/data/hadith_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  final repo = HadithRepository(testHadithDb);

  test('collections, books and counts', () {
    final cs = repo.collections();
    expect(cs.map((c) => c.id), ['bukhari', 'muslim']);
    expect(cs.first.hadithCount, greaterThan(7500));
    expect(cs.first.bookCount, 97);
    expect(cs.last.bookCount, 57);
    expect(cs.first.translatorEn, 'Muhammad Muhsin Khan');
    expect(cs.last.translatorEn, 'Abdul Hamid Siddiqui');
    expect(cs.every((c) => c.translatorTa == null), isTrue, reason: 'the source names no Tamil translator');
    expect(repo.books('muslim').first.number, 0);
    for (final c in cs) {
      final total = repo.books(c.id).fold<int>(0, (n, b) => n + b.hadithCount);
      expect(total, c.hadithCount);
    }
  });

  test('references are preserved as in the source', () {
    final b1 = repo.byNumber('bukhari', '1')!;
    expect((b1.book, b1.inBook), (1, 1));
    expect(b1.textEn, contains('intentions'));
    expect(ArabicNormalizer.normalize(b1.textAr), contains('انما الاعمال بالنيات'));
    expect(b1.textTa, contains('எண்ணத்'));
    expect(b1.textTa, isNot(endsWith('அத்தியாயம் :')));

    final m = repo.byNumber('muslim', '8a')!;
    expect((m.book, m.inBook, m.editionNumber), (1, 1, '93'));
    expect(repo.byNumber('muslim', '8B')!.inBook, 2, reason: 'letters are case-insensitive');
    expect(repo.byNumber('muslim', '2564a')!.textEn, contains('grudge'));

    // Keys survive content rebuilds.
    expect(repo.byKey(m.key)!.id, m.id);
  });

  test('entries the source gives no reference keep their place but no invented number', () {
    final r = testHadithDb.select("SELECT count(*) AS n FROM hadiths WHERE collection = 'muslim' AND number IS NULL").first['n'];
    expect(r, greaterThan(0));
    final unref = testHadithDb.select("SELECT edition_number FROM hadiths WHERE collection = 'muslim' AND number IS NULL LIMIT 1").first;
    final h = repo.byKey('muslim:${unref['edition_number']}')!;
    expect(h.number, isNull);
    expect(h.inBook, isNull);
  });

  test('search: words in three languages and references', () {
    expect(repo.search('intentions').hits.map((h) => h.hadith.number), contains('1'));
    expect(repo.search('intentions').hits.first.snippet, contains('\u0002'));
    expect(repo.search('بالنيات').hits.map((h) => '${h.hadith.collection}${h.hadith.number}'), contains('bukhari1'));
    expect(repo.search('தொழுகை').hits, isNotEmpty);
    expect(repo.search('Bukhari 7563').numberMatches.single.number, '7563');
    expect(repo.search('muslim 8a').numberMatches.single.collection, 'muslim');
    expect(repo.search('prayer', collection: 'muslim').hits.every((h) => h.hadith.collection == 'muslim'), isTrue);
    expect(repo.search('"(*').isEmpty, isTrue);
  });

  test('daily hadith is the same all day and changes the next day', () {
    final a = repo.daily(DateTime(2026, 11, 10, 6));
    expect(repo.daily(DateTime(2026, 11, 10, 23)).id, a.id);
    expect(repo.daily(DateTime(2026, 11, 11)).id, isNot(a.id));
    expect(a.number, isNotNull);
    expect(a.textAr, isNotEmpty);
  });

  test('bookmarks and notes', () {
    final marks = HadithMarksRepository(newTestUserDb());
    marks.setBookmarked('bukhari:1', true);
    marks.setNote('bukhari:1', '  Intentions  ');
    expect(marks.get('bukhari:1')!.note, 'Intentions');
    expect(marks.get('bukhari:1')!.bookmarked, isTrue);
    marks.setBookmarked('bukhari:1', false);
    expect(marks.all().single.hasNote, isTrue);
    marks.setNote('bukhari:1', '');
    expect(marks.get('bukhari:1'), isNull, reason: 'empty marks are removed');
  });
}
