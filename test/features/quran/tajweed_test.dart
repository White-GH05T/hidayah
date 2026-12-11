import 'package:hidayah/features/quran/data/sqlite_quran_repository.dart';
import 'package:hidayah/features/quran/domain/entities/quran_entities.dart';
import 'package:hidayah/features/quran/domain/entities/tajweed.dart';
import 'package:hidayah/features/quran/presentation/widgets/arabic_spans.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

void main() {
  late Database db;
  late SqliteQuranRepository repo;
  setUpAll(() {
    db = sqlite3.open('assets/db/quran.db', mode: OpenMode.readOnly);
    repo = SqliteQuranRepository(db);
  });
  tearDownAll(() => db.close());

  test('annotations exist for almost every verse and stay inside the text', () {
    int one(String sql) => db.select(sql).first.values.first as int;
    expect(one('SELECT count(DISTINCT verse_id) FROM tajweed'), greaterThan(6000));
    expect(
      one('SELECT count(*) FROM tajweed t JOIN verses v ON v.id = t.verse_id '
          'WHERE t.start < 0 OR t."end" > length(v.text_uthmani) OR t."end" <= t.start'),
      0,
    );
    final unknown = db.select('SELECT DISTINCT rule FROM tajweed').map((r) => r['rule'] as String)
        .where((k) => TajweedRule.fromKey(k) == null);
    expect(unknown, isEmpty);
  });

  test('annotations land on the expected letters', () {
    final fatiha = repo.tajweedForSurah(1);
    final text = repo.verse(const VerseRef(1, 2)).textUthmani;
    final wasl = fatiha[2]!.firstWhere((s) => s.rule == TajweedRule.hamzatWasl);
    expect(text.substring(wasl.start, wasl.end), 'ٱ');
    // Huroof muqatta'at at 2:1 carry madd lazim (6 counts).
    final alifLamMeem = repo.tajweedForSurah(2)[1]!;
    expect(alifLamMeem.where((s) => s.rule == TajweedRule.madd6), isNotEmpty);
  });

  test('colouring never changes the Arabic text', () {
    String flatten(InlineSpan span) {
      final b = StringBuffer();
      span.visitChildren((s) {
        if (s is TextSpan && s.text != null) b.write(s.text);
        return true;
      });
      return b.toString();
    }

    for (final surah in [1, 2, 36, 67, 112]) {
      final tajweed = repo.tajweedForSurah(surah);
      for (final v in repo.versesOfSurah(surah)) {
        final span = arabicSpan(v.textUthmani, tajweed: tajweed[v.ayah]);
        expect(flatten(span), v.textUthmani, reason: '${v.ref}');
      }
    }
  });

  test('arabic-indic digits', () {
    expect(arabicIndicDigits(255), '٢٥٥');
    expect(arabicIndicDigits(7), '٧');
  });
}
