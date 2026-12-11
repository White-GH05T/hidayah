import 'package:flutter/material.dart';

/// Tajweed rules annotated in the cpfair/quran-tajweed dataset (riwayat Hafs).
/// Colours follow the widely used colour-coded mushaf convention
/// (madd in blues, ghunnah/ikhfa in warm tones, qalqalah red, silent grey).
enum TajweedRule {
  hamzatWasl('hamzat_wasl', Color(0xFF9A9A9A), Color(0xFF8E8E8E)),
  lamShamsiyyah('lam_shamsiyyah', Color(0xFF9A9A9A), Color(0xFF8E8E8E)),
  silent('silent', Color(0xFF9A9A9A), Color(0xFF8E8E8E)),
  madd2('madd_2', Color(0xFF3B6FE0), Color(0xFF7FA6FF)),
  madd246('madd_246', Color(0xFF2E4FD8), Color(0xFF7B8CFF)),
  maddMuttasil('madd_muttasil', Color(0xFF0B1FA8), Color(0xFF6A78FF)),
  maddMunfasil('madd_munfasil', Color(0xFF1F3FB0), Color(0xFF5E86F5)),
  madd6('madd_6', Color(0xFF14147A), Color(0xFF9B9BFF)),
  ghunnah('ghunnah', Color(0xFFE06A00), Color(0xFFFF9A40)),
  ikhfa('ikhfa', Color(0xFF8E1BA0), Color(0xFFD27BE0)),
  ikhfaShafawi('ikhfa_shafawi', Color(0xFFC0119E), Color(0xFFF07AD6)),
  idghaamGhunnah('idghaam_ghunnah', Color(0xFF15936E), Color(0xFF4FD6A8)),
  idghaamNoGhunnah('idghaam_no_ghunnah', Color(0xFF3E8F00), Color(0xFF8BD650)),
  idghaamShafawi('idghaam_shafawi', Color(0xFF58A800), Color(0xFF9BE04A)),
  idghaamMutajaanisain('idghaam_mutajaanisain', Color(0xFF7A7A7A), Color(0xFFA8A8A8)),
  idghaamMutaqaaribain('idghaam_mutaqaaribain', Color(0xFF7A7A7A), Color(0xFFA8A8A8)),
  iqlab('iqlab', Color(0xFF0E9BD6), Color(0xFF52C8FF)),
  qalqalah('qalqalah', Color(0xFFD0021B), Color(0xFFFF5C6E));

  const TajweedRule(this.key, this.lightColor, this.darkColor);

  /// Identifier used in the database.
  final String key;
  final Color lightColor;
  final Color darkColor;

  Color colorFor(Brightness b) => b == Brightness.dark ? darkColor : lightColor;

  static final _byKey = {for (final r in values) r.key: r};
  static TajweedRule? fromKey(String key) => _byKey[key];

  /// Rule name: Arabic term, English and Tamil explanations of the term.
  (String ar, String en, String ta) get names => switch (this) {
        hamzatWasl => ('همزة الوصل', 'Hamzat al-waṣl (not pronounced when joining)', 'ஹம்ஸதுல் வஸ்ல் (இணைத்து ஓதும்போது ஒலிக்காது)'),
        lamShamsiyyah => ('اللام الشمسية', 'Lām shamsiyyah (silent lām)', 'லாம் ஷம்ஸிய்யா (ஒலிக்காத லாம்)'),
        silent => ('حرف لا يُنطق', 'Silent letter', 'ஒலிக்காத எழுத்து'),
        madd2 => ('مد طبيعي', 'Madd – 2 counts', 'மத் – 2 அசைவுகள்'),
        madd246 => ('مد عارض / لين', 'Madd ʿāriḍ / līn – 2, 4 or 6', 'மத் ஆரிழ் / லீன் – 2, 4 அல்லது 6'),
        maddMuttasil => ('مد متصل', 'Madd muttaṣil – 4 or 5', 'மத் முத்தஸில் – 4 அல்லது 5'),
        maddMunfasil => ('مد منفصل', 'Madd munfaṣil – 4 or 5', 'மத் முன்ஃபஸில் – 4 அல்லது 5'),
        madd6 => ('مد لازم', 'Madd lāzim – 6 counts', 'மத் லாஸிம் – 6 அசைவுகள்'),
        ghunnah => ('غنة', 'Ghunnah (nasalisation, 2 counts)', 'குன்னா (மூக்கொலி, 2 அசைவுகள்)'),
        ikhfa => ('إخفاء', 'Ikhfāʾ', 'இக்ஃபா'),
        ikhfaShafawi => ('إخفاء شفوي', 'Ikhfāʾ shafawī', 'இக்ஃபா ஷஃபவீ'),
        idghaamGhunnah => ('إدغام بغنة', 'Idghām with ghunnah', 'குன்னாவுடன் இத்ஃகாம்'),
        idghaamNoGhunnah => ('إدغام بلا غنة', 'Idghām without ghunnah', 'குன்னா இல்லாத இத்ஃகாம்'),
        idghaamShafawi => ('إدغام شفوي', 'Idghām shafawī', 'இத்ஃகாம் ஷஃபவீ'),
        idghaamMutajaanisain => ('إدغام متجانسين', 'Idghām mutajānisayn', 'இத்ஃகாம் முதஜானிஸைன்'),
        idghaamMutaqaaribain => ('إدغام متقاربين', 'Idghām mutaqāribayn', 'இத்ஃகாம் முதகாரிபைன்'),
        iqlab => ('إقلاب', 'Iqlāb', 'இக்லாப்'),
        qalqalah => ('قلقلة', 'Qalqalah', 'கல்கலா'),
      };
}

@immutable
class TajweedSpan {
  const TajweedSpan(this.start, this.end, this.rule);

  /// UTF-16 offsets into the verse's Uthmani text.
  final int start;
  final int end;
  final TajweedRule rule;
}
