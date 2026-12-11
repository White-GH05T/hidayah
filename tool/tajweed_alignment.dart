// Maps cpfair/quran-tajweed character offsets (computed against a 2017 copy
// of the Tanzil Uthmani text) onto the current Tanzil Uthmani 1.1 text.
//
// The two texts differ only systematically. The current text adds:
//   * tatweel (U+0640),
//   * waqf/pause marks (U+06D6–U+06DC) with their spaces,
//   * rub el hizb (U+06DE) and sajdah (U+06E9) signs,
// and writes two characters differently:
//   * U+0621 (hamza)      -> U+0640 U+0654 (tatweel + hamza above)
//   * U+06E6 (small yeh)  -> U+0640 U+06E7 (tatweel + small high yeh)
// Anything else is treated as a mismatch and the verse is skipped, so a
// misaligned highlight can never be shown.

bool _insertable(int c) =>
    c == 0x0640 || (c >= 0x06D6 && c <= 0x06DC) || c == 0x06DE || c == 0x06E9;

const _equivalent = {0x0621: 0x0654, 0x06E6: 0x06E7};

/// For each code unit index in [old] (plus one past the end), the matching
/// index in [current]; null if the texts don't align under the known rules.
List<int>? alignOffsets(String old, String current) {
  final o = old.codeUnits;
  final n = current.codeUnits;
  final map = List<int>.filled(o.length + 1, -1);
  var i = 0, j = 0;
  while (i < o.length) {
    if (j >= n.length) return null;
    final a = o[i], b = n[j];
    if (a == b || _equivalent[a] == b) {
      map[i] = j;
      i++;
      j++;
    } else if (_insertable(b) || (b == 0x20 && a != 0x20)) {
      j++;
    } else {
      return null;
    }
  }
  while (j < n.length && (_insertable(n[j]) || n[j] == 0x20)) {
    j++;
  }
  if (j != n.length) return null;
  map[o.length] = n.length;
  return map;
}

/// The rules in the dataset, in legend order.
const tajweedRules = [
  'ghunnah',
  'idghaam_ghunnah',
  'idghaam_no_ghunnah',
  'idghaam_mutajaanisain',
  'idghaam_mutaqaaribain',
  'idghaam_shafawi',
  'ikhfa',
  'ikhfa_shafawi',
  'iqlab',
  'madd_2',
  'madd_246',
  'madd_muttasil',
  'madd_munfasil',
  'madd_6',
  'qalqalah',
  'hamzat_wasl',
  'lam_shamsiyyah',
  'silent',
];
