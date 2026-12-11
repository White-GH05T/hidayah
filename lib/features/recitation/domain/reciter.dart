import 'package:flutter/foundation.dart';

/// A reciter whose verse-by-verse audio is published on EveryAyah.com
/// (one MP3 per verse, named SSSAAA.mp3).
@immutable
class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    required this.nameArabic,
    required this.style,
    required this.everyAyahFolder,
  });

  final String id;
  final String name;
  final String nameArabic;

  /// Murattal (measured), Mu'allim (teaching pace), …
  final String style;
  final String everyAyahFolder;
}

const reciters = <Reciter>[
  Reciter(
    id: 'alafasy',
    name: 'Mishary Rashid Alafasy',
    nameArabic: 'مشاري راشد العفاسي',
    style: 'Murattal',
    everyAyahFolder: 'Alafasy_128kbps',
  ),
  Reciter(
    id: 'husary',
    name: 'Mahmoud Khalil Al-Husary',
    nameArabic: 'محمود خليل الحصري',
    style: 'Murattal',
    everyAyahFolder: 'Husary_128kbps',
  ),
  Reciter(
    id: 'husary_muallim',
    name: 'Mahmoud Khalil Al-Husary',
    nameArabic: 'محمود خليل الحصري',
    style: 'Muʿallim (teaching)',
    everyAyahFolder: 'Husary_Muallim_128kbps',
  ),
  Reciter(
    id: 'abdul_basit',
    name: 'Abdul Basit Abdus-Samad',
    nameArabic: 'عبد الباسط عبد الصمد',
    style: 'Murattal',
    everyAyahFolder: 'Abdul_Basit_Murattal_192kbps',
  ),
  Reciter(
    id: 'minshawi',
    name: 'Mohamed Siddiq Al-Minshawi',
    nameArabic: 'محمد صديق المنشاوي',
    style: 'Murattal',
    everyAyahFolder: 'Minshawy_Murattal_128kbps',
  ),
];

Reciter reciterById(String? id) => reciters.firstWhere((r) => r.id == id, orElse: () => reciters.first);
