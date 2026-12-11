import 'package:hidayah/core/utilities/transliteration.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Tanglish: plain English letters', () {
    expect(Transliteration.tanglish('al-ḥamdu lillahi rabbi l-ʿālamīna'), "al-hamdu lillahi rabbi l-'aalameena");
    expect(Transliteration.tanglish('naʿbudu'), "na'budu");
    expect(Transliteration.tanglish('l-mus\'taqīma'), "l-mus'taqeema");
    expect(Transliteration.tanglish('yawmi l-dīni'), 'yawmi l-deeni');
  });

  test('Tamil script', () {
    final cases = {
      "bis'mi": 'பிஸ்மி',
      'al-ḥamdu': 'அல்ஹம்து',
      'rabbi': 'ரப்பி',
      'māliki': 'மாலிகி',
      'yawmi': 'யவ்மி',
      'iyyāka': 'இய்யாக',
      'naʿbudu': 'நஃபுது',
      'nastaʿīnu': 'நஸ்தஈனு',
      'ghayri': 'ஃகய்ரி',
      'ʿalayhim': 'அலய்ஹிம்',
      'ṣirāṭa': 'ஸிராத',
      'qul': 'குல்',
      'huwa': 'ஹுவ',
      'aḥadun': 'அஹதுன்',
      'l-falaqi': 'ல்ஃபலகி',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(Transliteration.tamilScript(key), value, reason: key);
    }
    expect(Transliteration.tamilScript('qul huwa'), 'குல் ஹுவ');
  });
}
