import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the app's real fonts so golden images show true Arabic / Tamil
/// shaping instead of the test font.
Future<void> loadAppFonts() async {
  final fonts = <String, List<String>>{
    'AmiriQuran': ['assets/fonts/amiri_quran/AmiriQuran-Regular.ttf'],
    'ScheherazadeNew': ['assets/fonts/scheherazade_new/ScheherazadeNew-Regular.ttf'],
    'NotoNaskhArabic': [
      'assets/fonts/noto_naskh_arabic/NotoNaskhArabic-Regular.ttf',
      'assets/fonts/noto_naskh_arabic/NotoNaskhArabic-Bold.ttf',
    ],
    'NotoSans': [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold']) 'assets/fonts/noto_sans/NotoSans-$w.ttf',
    ],
    'NotoSansTamil': [
      for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
        'assets/fonts/noto_sans_tamil/NotoSansTamil-$w.ttf',
    ],
    'MaterialIcons': [
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ],
  };
  for (final MapEntry(key: family, value: files) in fonts.entries) {
    final loader = FontLoader(family);
    for (final f in files) {
      if (File(f).existsSync()) {
        loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
      }
    }
    await loader.load();
  }
}

