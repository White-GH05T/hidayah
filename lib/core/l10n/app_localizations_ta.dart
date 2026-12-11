// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'ஹிதாயா';

  @override
  String get welcomeGreeting => 'அஸ்ஸலாமு அலைக்கும்';

  @override
  String get welcomeBody =>
      'தொடங்குவதற்கு முன், வஹீ (இறைச்செய்தி) தொடங்கிய இடத்திலிருந்து நாமும் தொடங்குவோம்.';

  @override
  String get welcomeBegin => 'தொடங்குக';

  @override
  String get alAlaqIntro =>
      'நபி ﷺ அவர்களுக்கு முதன்முதலில் அருளப்பட்ட வசனங்கள்';

  @override
  String verseNumber(int number) {
    return 'வசனம் $number';
  }

  @override
  String playVerse(int number) {
    return 'வசனம் $number-ஐக் கேளுங்கள்';
  }

  @override
  String get listen => 'ஓதலைக் கேளுங்கள்';

  @override
  String get pause => 'இடைநிறுத்து';

  @override
  String recitationBy(String name) {
    return 'ஓதுபவர்: $name';
  }

  @override
  String get continueLabel => 'தொடர்க';

  @override
  String get back => 'பின்செல்';

  @override
  String get skip => 'தவிர்';

  @override
  String get duaHeading => 'அறிவுக்கான துஆ';

  @override
  String get duaTransliterationLabel => 'ஒலிபெயர்ப்பு';

  @override
  String duaFromVerse(String reference) {
    return 'சூரா தாஹா · $reference இலிருந்து';
  }

  @override
  String get showFullVerse => 'முழு வசனத்தைக் காண்க';

  @override
  String get hideFullVerse => 'முழு வசனத்தை மறை';

  @override
  String get beginJourney => 'உங்கள் குர்ஆன் பயணத்தைத் தொடங்குங்கள்';

  @override
  String get translationNotice =>
      'மொழிபெயர்ப்புகள் பொருளின் விளக்கமே; அவை குர்ஆன் அல்ல.';

  @override
  String get audioError => 'ஓதலை இயக்க முடியவில்லை.';

  @override
  String get loadError => 'உள்ளடக்கத்தை ஏற்ற முடியவில்லை.';

  @override
  String get retry => 'மீண்டும் முயல்க';

  @override
  String get homeGreeting => 'அஸ்ஸலாமு அலைக்கும்';

  @override
  String get homeSubtitle => 'ஹிதாயாவுக்கு வரவேற்கிறோம்';

  @override
  String get quickAccess => 'விரைவு அணுகல்';

  @override
  String get moduleQuran => 'குர்ஆன்';

  @override
  String get modulePrayerTimes => 'தொழுகை நேரங்கள்';

  @override
  String get moduleQibla => 'கிப்லா';

  @override
  String get moduleDuaDiary => 'துஆ நாட்குறிப்பு';

  @override
  String get moduleTajweed => 'தஜ்வீத்';

  @override
  String get moduleArabicCoach => 'அரபு பயிற்சி';

  @override
  String get moduleHadith => 'ஹதீஸ்';

  @override
  String get moduleBayan => 'பயான்';

  @override
  String get moduleNotes => 'குறிப்புகள்';

  @override
  String get comingSoon => 'விரைவில்';

  @override
  String moduleComingSoon(String module) {
    return '$module விரைவில் வரும், இன் ஷா அல்லாஹ்.';
  }

  @override
  String get revisitIntroTitle => 'முதல் வஹீ';

  @override
  String get revisitIntroBody =>
      'சூரா அல்-அலக் 1–5 மற்றும் அறிவுக்கான துஆவை மீண்டும் காண்க.';

  @override
  String get settingsTitle => 'அமைப்புகள்';

  @override
  String get appearanceTitle => 'தோற்றம்';

  @override
  String get themeSystem => 'சாதனம்';

  @override
  String get themeLight => 'வெளிர்';

  @override
  String get themeDark => 'இருள்';

  @override
  String get themeSepia => 'செபியா';

  @override
  String get languageTitle => 'செயலியின் மொழி';

  @override
  String get languageSystem => 'சாதன மொழி';

  @override
  String get introductionTitle => 'அறிமுகம்';

  @override
  String get aboutTitle => 'பற்றி';

  @override
  String get aboutMission =>
      'குர்ஆனை வாசிக்கவும், கற்கவும், மனனம் செய்யவும் ஒரு அமைதியான துணை.';

  @override
  String get sourcesTitle => 'மூலங்களும் நன்றியுரையும்';

  @override
  String get sourceQuranText => 'குர்ஆன் அரபு உரை';

  @override
  String get sourceTranslations => 'மொழிபெயர்ப்புகள்';

  @override
  String get sourceRecitation => 'ஓதல்';

  @override
  String get sourceFonts => 'எழுத்துருக்கள்';

  @override
  String version(String version) {
    return 'பதிப்பு $version';
  }

  @override
  String get addBookmark => 'புக்மார்க் சேர்';

  @override
  String get editBookmark => 'புக்மார்க்கைத் திருத்து';

  @override
  String get addToAnotherCollection => 'வேறு தொகுப்பில் சேர்';

  @override
  String get bookmarked => 'புக்மார்க் செய்யப்பட்டது';

  @override
  String get bookmarksTitle => 'புக்மார்க்குகள்';

  @override
  String bookmarksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count புக்மார்க்குகள்',
      one: '1 புக்மார்க்',
      zero: 'புக்மார்க் இல்லை',
    );
    return '$_temp0';
  }

  @override
  String get bookmarkRange => 'வசனங்கள்';

  @override
  String get throughVerse => 'வசனம் வரை';

  @override
  String get fewerVerses => 'குறைவான வசனங்கள்';

  @override
  String get moreVerses => 'அதிக வசனங்கள்';

  @override
  String get collectionLabel => 'தொகுப்பு';

  @override
  String get collectionsTab => 'தொகுப்புகள்';

  @override
  String get historyTab => 'வரலாறு';

  @override
  String get newCollection => 'புதிய தொகுப்பு';

  @override
  String get renameCollection => 'பெயர் மாற்று';

  @override
  String get collectionName => 'தொகுப்பின் பெயர்';

  @override
  String get collectionDailyReading => 'தினசரி வாசிப்பு';

  @override
  String get collectionMemorization => 'மனனம்';

  @override
  String get collectionImportantVerses => 'முக்கிய வசனங்கள்';

  @override
  String get collectionFamilyReading => 'குடும்ப வாசிப்பு';

  @override
  String get collectionStudyNotes => 'கல்விக் குறிப்புகள்';

  @override
  String get collectionEmpty =>
      'இங்கு இன்னும் புக்மார்க் இல்லை. வாசிப்பில் ஏதேனும் வசனத்தைத் தொட்டு புக்மார்க் செய்யுங்கள்.';

  @override
  String get collectionMissing => 'இந்தத் தொகுப்பு இப்போது இல்லை.';

  @override
  String deleteCollectionTitle(String name) {
    return '“$name” ஐ நீக்கவா?';
  }

  @override
  String deleteCollectionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இதிலுள்ள $count புக்மார்க்குகளும் நீக்கப்படும்.',
      one: 'இதிலுள்ள 1 புக்மார்க்கும் நீக்கப்படும்.',
      zero: 'இந்தத் தொகுப்பு காலியாக உள்ளது.',
    );
    return '$_temp0';
  }

  @override
  String get colorLabel => 'நிறம்';

  @override
  String get useCollectionColor => 'தொகுப்பின் நிறம்';

  @override
  String get personalNote => 'தனிப்பட்ட குறிப்பு';

  @override
  String get save => 'சேமி';

  @override
  String get cancel => 'ரத்து';

  @override
  String get delete => 'நீக்கு';

  @override
  String get remove => 'அகற்று';

  @override
  String get clear => 'அழி';

  @override
  String get clearAll => 'அனைத்தையும் அழி';

  @override
  String get more => 'மேலும்';

  @override
  String get clearHistoryTitle => 'வாசிப்பு வரலாற்றை அழி';

  @override
  String get historyEmpty => 'உங்கள் வாசிப்பு வரலாறு இங்கே தோன்றும்.';

  @override
  String get continueReading => 'தொடர்ந்து வாசிக்க';

  @override
  String get resume => 'தொடர்க';

  @override
  String verseOf(int ayah, int total) {
    return 'வசனம் $ayah / $total';
  }

  @override
  String verseShort(int ayah) {
    return 'வ. $ayah';
  }

  @override
  String quranProgress(String percent) {
    return 'குர்ஆனில் $percent%';
  }

  @override
  String get startReadingTitle => 'குர்ஆனை வாசிக்கத் தொடங்குங்கள்';

  @override
  String get startReadingBody =>
      'எங்கிருந்து தொடங்குவது என்பதைத் தேர்வு செய்ய சூரா பட்டியலைத் திறக்கவும்.';

  @override
  String get copyVerse => 'வசனத்தை நகலெடு';

  @override
  String get copied => 'நகலெடுக்கப்பட்டது';

  @override
  String arabicTextSource(String source) {
    return 'அரபு உரை: $source';
  }

  @override
  String get footnotes => 'அடிக்குறிப்புகள்';

  @override
  String get goTo => 'செல்';

  @override
  String get goToVerse => 'வசனத்திற்குச் செல்';

  @override
  String goToPage(int total) {
    return 'பக்கத்திற்குச் செல் (1–$total)';
  }

  @override
  String verseRange(int total) {
    return 'வசன எண் (1–$total)';
  }

  @override
  String juzNumber(int number) {
    return 'ஜுஸ்உ $number';
  }

  @override
  String hizbQuarter(int hizb, int quarter) {
    return 'ஹிஸ்பு $hizb · $quarter/4';
  }

  @override
  String pageNumber(int number) {
    return 'பக்கம் $number';
  }

  @override
  String rukuNumber(int number) {
    return 'ருகூஉ $number';
  }

  @override
  String get rukusTitle => 'ருகூஉகள்';

  @override
  String manzilNumber(int number) {
    return 'மன்ஸில் $number';
  }

  @override
  String get sajdah => 'ஸஜ்தா';

  @override
  String get meccan => 'மக்கீ';

  @override
  String get medinan => 'மதனீ';

  @override
  String versesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count வசனங்கள்',
      one: '1 வசனம்',
    );
    return '$_temp0';
  }

  @override
  String rukusCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ருகூஉகள்',
      one: '1 ருகூஉ',
    );
    return '$_temp0';
  }

  @override
  String get previousSurah => 'முந்தைய சூரா';

  @override
  String get nextSurah => 'அடுத்த சூரா';

  @override
  String get surahIndex => 'சூரா பட்டியல்';

  @override
  String get tabSurah => 'சூரா';

  @override
  String get tabJuz => 'ஜுஸ்உ';

  @override
  String get tabPage => 'பக்கம்';

  @override
  String get tabManzil => 'மன்ஸில்';

  @override
  String get search => 'தேடல்';

  @override
  String get searchHint => 'சூரா, 2:255, அரபு, ஆங்கிலம் அல்லது தமிழ்';

  @override
  String get searchTips =>
      'சூராவின் பெயர், 2:255 போன்ற குறிப்பு, ஜுஸ்உ அல்லது பக்க எண், அல்லது அரபு (ஹரகத்துடன் அல்லது இல்லாமல்), ஆங்கிலம், தமிழ் சொற்களைத் தேடுங்கள்.';

  @override
  String get recentSearches => 'சமீபத்திய தேடல்கள்';

  @override
  String noResults(String query) {
    return '“$query” க்கு முடிவுகள் இல்லை.';
  }

  @override
  String matchingVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'பொருந்தும் $count வசனங்கள்',
      one: 'பொருந்தும் 1 வசனம்',
    );
    return '$_temp0';
  }

  @override
  String get readingSettingsTitle => 'வாசிப்பு அமைப்புகள்';

  @override
  String get readingSettingsSubtitle =>
      'அரபு எழுத்துரு, மொழிபெயர்ப்பு, எழுத்து அளவு, இடைவெளி';

  @override
  String get arabicStyleTitle => 'அரபு எழுத்து வடிவம்';

  @override
  String get styleUthmaniAmiri => 'உஸ்மானி · அமீரி குர்ஆன்';

  @override
  String get styleUthmaniScheherazade => 'உஸ்மானி · ஷெஹரஸாத்';

  @override
  String get styleNaskh => 'நஸ்க் · எளிய எழுத்து';

  @override
  String get styleUthmaniDescription => 'மதீனா முஸ்ஹஃப் (உஸ்மானி) எழுத்துமுறை';

  @override
  String get styleNaskhDescription =>
      'நஸ்க் எழுத்துருவில் எளிய (இம்லாஈ) எழுத்துமுறை';

  @override
  String get translationTitle => 'மொழிபெயர்ப்பு';

  @override
  String get modeArabicOnly => 'அரபு';

  @override
  String get modeAll => 'அனைத்தும்';

  @override
  String get textSizeTitle => 'எழுத்து & இடைவெளி';

  @override
  String get arabicSize => 'அரபு அளவு';

  @override
  String get translationSize => 'மொழிபெயர்ப்பு அளவு';

  @override
  String get lineSpacing => 'வரி இடைவெளி';

  @override
  String get verseSpacing => 'வசன இடைவெளி';

  @override
  String get resetReadingSettings => 'இயல்புநிலைக்கு மீட்டமை';

  @override
  String get sourceMetadata =>
      'ஜுஸ்உ, ஹிஸ்பு, மன்ஸில், ருகூஉ, பக்கம், ஸஜ்தா இடங்கள்: Tanzil quran-data (CC BY)';

  @override
  String contentVersion(String version) {
    return 'குர்ஆன் தரவுப் பதிப்பு $version';
  }

  @override
  String topMatchingVerses(int count) {
    return 'பொருந்தும் முதல் $count வசனங்கள்';
  }

  @override
  String get close => 'மூடு';

  @override
  String get play => 'இயக்கு';

  @override
  String get previousVerse => 'முந்தைய வசனம்';

  @override
  String get nextVerse => 'அடுத்த வசனம்';

  @override
  String get recitationSettings => 'ஓதல் அமைப்புகள்';

  @override
  String get recitationUnavailable =>
      'ஓதல் கிடைக்கவில்லை – இணைய இணைப்பைச் சரிபார்க்கவும்';

  @override
  String get reciterTitle => 'ஓதுபவர்';

  @override
  String get playbackSpeed => 'இயக்க வேகம்';

  @override
  String get repeatOff => 'மீண்டும் இயக்கல் இல்லை';

  @override
  String get repeatVerse => 'வசனத்தை மீண்டும் இயக்கு';

  @override
  String get repeatSurah => 'சூராவை மீண்டும் இயக்கு';

  @override
  String get followRecitation => 'ஓதலைப் பின்தொடர்';

  @override
  String get followRecitationBody =>
      'ஓதப்படும் வசனம் திரையில் தெரியும்படி நகர்த்தும்';

  @override
  String get offlineAudio => 'இணையமின்றி ஒலி';

  @override
  String get download => 'பதிவிறக்கு';

  @override
  String get downloadSurahAudio => 'இந்த சூராவைப் பதிவிறக்கு';

  @override
  String get surahAvailableOffline => 'இணையமின்றி கிடைக்கும்';

  @override
  String get downloadFailed =>
      'பதிவிறக்கம் நின்றது – இணையம் இருக்கும்போது மீண்டும் முயலவும்';

  @override
  String downloadingVerses(int done, int total) {
    return '$total இல் $done பதிவிறக்கப்படுகிறது';
  }

  @override
  String versesDownloaded(int done, int total) {
    return 'இந்தச் சாதனத்தில் $total இல் $done வசனங்கள்';
  }

  @override
  String get recitationSourceNote =>
      'வசனம் வசனமாக ஓதல் EveryAyah.com இலிருந்து இயக்கப்படுகிறது. பதிவிறக்கிய சூராக்கள் இணையமின்றி இயங்கும்.';

  @override
  String get fingerReadingMode => 'விரல் வாசிப்பு முறை';

  @override
  String get fingerReadingIntro =>
      'வாசிக்கும்போது ஒரு விரலை வரிகளின் மீது நகர்த்துங்கள். விரலுக்குக் கீழுள்ள வசனமும் சொல்லும் ஒளிரும். நகர்த்த இரண்டு விரல்களைப் பயன்படுத்துங்கள், அல்லது விரலைத் திரையின் மேல் / கீழ் ஓரத்தில் வைத்தால் மெதுவாக நகரும்.';

  @override
  String get fingerHint => 'வாசிக்க ஒரு விரல் · நகர்த்த இரண்டு விரல்கள்';

  @override
  String get fingerWhenTouching => 'என் விரல் ஒரு வசனத்தை அடையும்போது';

  @override
  String get fingerHighlightOnly => 'ஒளிரச் செய் மட்டும்';

  @override
  String get fingerHighlightRecite => 'ஒளிரச் செய்து ஓது';

  @override
  String get fingerHighlightTranslation =>
      'ஒளிரச் செய்து மொழிபெயர்ப்பைக் காட்டு';

  @override
  String get fingerReciteAdvance => 'ஓதித் தானாகத் தொடர்';

  @override
  String get exitFingerReading => 'விரல் வாசிப்பிலிருந்து வெளியேறு';

  @override
  String get highlightColor => 'ஒளிர்வு நிறம்';

  @override
  String get highlightWord => 'விரலுக்குக் கீழுள்ள சொல்லையும் ஒளிரச் செய்';

  @override
  String get hapticFeedback => 'அதிர்வு உணர்த்தல்';

  @override
  String get hapticFeedbackBody => 'புதிய வசனத்தை அடையும்போது மெல்லிய அதிர்வு';

  @override
  String get layoutTitle => 'அமைப்பு';

  @override
  String get layoutVerses => 'வசனங்கள்';

  @override
  String get layoutMushaf => 'முஸ்ஹஃப்';

  @override
  String get layoutMinimal => 'எளிமை';

  @override
  String get layoutMushafNote =>
      'மதீனா முஸ்ஹஃப் பக்கவாரியாகத் தொடர்ச்சியான அரபு உரை. வரிகள் உங்கள் திரைக்கேற்ப அமையும்; அச்சிடப்பட்ட முஸ்ஹஃபின் சரியான நகல் அல்ல.';

  @override
  String get tajweedLegend => 'தஜ்வீத் நிறங்கள்';

  @override
  String get tajweedColours => 'தஜ்வீத் நிறக்குறியீடு';

  @override
  String get tajweedColoursBody => 'தஜ்வீத் விதிப்படி எழுத்துகளுக்கு நிறமிடு';

  @override
  String get tajweedUthmaniOnly =>
      'உஸ்மானி எழுத்து வடிவங்களில் மட்டும் கிடைக்கும்';

  @override
  String get tajweedDisclaimer =>
      'தஜ்வீத் நிறங்கள் ஹஃப்ஸ் ஓதலின் கணினி மூலம் உருவாக்கப்பட்ட குறிப்புகள். இவை வாசிப்பு உதவி மட்டுமே; பிழைகள் இருக்கலாம். தகுதியான ஆசிரியரிடம் தஜ்வீத் கற்றுக்கொள்ளுங்கள்.';

  @override
  String get downloadedRecitations => 'பதிவிறக்கிய ஓதல்கள்';

  @override
  String storageUsed(String size) {
    return 'இந்தச் சாதனத்தில் $size MB';
  }

  @override
  String get deleteDownloadsTitle => 'பதிவிறக்கிய அனைத்து ஓதல்களையும் நீக்கவா?';

  @override
  String get prayerFajr => 'ஃபஜ்ர்';

  @override
  String get prayerSunrise => 'சூரிய உதயம்';

  @override
  String get prayerDhuhr => 'லுஹர்';

  @override
  String get prayerAsr => 'அஸர்';

  @override
  String get prayerMaghrib => 'மஃரிப்';

  @override
  String get prayerIsha => 'இஷா';

  @override
  String get methodMwl => 'முஸ்லிம் உலக லீக்';

  @override
  String get methodKarachi => 'இஸ்லாமிய அறிவியல் பல்கலைக்கழகம், கராச்சி';

  @override
  String get methodUmmAlQura => 'உம்முல் குரா பல்கலைக்கழகம், மக்கா';

  @override
  String get methodEgyptian => 'எகிப்திய பொது அளவைத் துறை';

  @override
  String get methodIsna => 'வட அமெரிக்க இஸ்லாமிய சங்கம் (ISNA)';

  @override
  String get methodDubai => 'துபாய்';

  @override
  String get methodQatar => 'கத்தார்';

  @override
  String get methodKuwait => 'குவைத்';

  @override
  String get methodMoonsighting => 'உலகளாவிய பிறை பார்க்கும் குழு';

  @override
  String get methodSingapore => 'சிங்கப்பூர் (MUIS)';

  @override
  String get methodTurkey => 'தியானெத் (துருக்கி)';

  @override
  String get methodTehran => 'புவி இயற்பியல் நிறுவனம், தெஹ்ரான்';

  @override
  String get prayerSettings => 'தொழுகை நேர அமைப்புகள்';

  @override
  String get prayerLocation => 'இருப்பிடம்';

  @override
  String get prayerSetupTitle => 'தொழுகை நேரங்களை அமைக்கவும்';

  @override
  String get prayerSetupBody =>
      'தொழுகை நேரங்கள் உங்கள் இருப்பிடம் மற்றும் நீங்கள் தேர்வு செய்யும் கணக்கீட்டு முறையிலிருந்து கணக்கிடப்படுகின்றன. எதுவும் ஊகிக்கப்படுவதில்லை – இரண்டும் அமைந்ததும் நேரங்கள் தோன்றும்.';

  @override
  String get prayerSetupShort =>
      'இன்றைய தொழுகை நேரங்களைக் காண உங்கள் இருப்பிடத்தைத் தேர்வு செய்யுங்கள்.';

  @override
  String get useCurrentLocation => 'என் தற்போதைய இருப்பிடத்தைப் பயன்படுத்து';

  @override
  String get chooseCity => 'நகரத்தைத் தேர்வு செய்';

  @override
  String get searchCity => 'நகரத்தைத் தேடுங்கள்';

  @override
  String get citySourceNote =>
      'நகரப் பட்டியல்: GeoNames (CC BY 4.0). இணையமின்றி இயங்கும்.';

  @override
  String get change => 'மாற்று';

  @override
  String get chooseCalculationMethod => 'கணக்கீட்டு முறையைத் தேர்வு செய்';

  @override
  String get chooseMethodHint =>
      'உங்கள் உள்ளூர் பள்ளிவாசல் அல்லது அமைப்பு பயன்படுத்தும் முறையைத் தேர்வு செய்யுங்கள்.';

  @override
  String get noLocationYet => 'இருப்பிடம் அமைக்கப்படவில்லை';

  @override
  String get calculationMethod => 'கணக்கீட்டு முறை';

  @override
  String get commonHere => 'இங்கு பொதுவானது';

  @override
  String calculatedWith(String method) {
    return '$method முறையில் கணக்கிடப்பட்டது';
  }

  @override
  String timesInZone(String zone) {
    return '$zone நேரத்தில்';
  }

  @override
  String get asrTitle => 'அஸர் கணக்கீடு';

  @override
  String get asrStandard => 'பொது (ஷாஃபிஈ, மாலிகீ, ஹன்பலீ)';

  @override
  String get asrHanafi => 'ஹனஃபீ';

  @override
  String get highLatitudeTitle => 'உயர் அட்சரேகை விதி';

  @override
  String get highLatitudeBody =>
      'அந்தி முழு இரவும் நீடிக்கும் இடங்களில் (தொலைதூர வடக்கு / தெற்கு) ஃபஜ்ர், இஷா நேரங்களைச் சரிசெய்யப் பயன்படும்.';

  @override
  String get highLatMiddle => 'இரவின் நடுப்பகுதி';

  @override
  String get highLatSeventh => 'இரவின் ஏழில் ஒரு பங்கு';

  @override
  String get highLatAngle => 'அந்திக் கோணம்';

  @override
  String get adjustmentsTitle => 'நேரங்களை நுணுக்கமாகச் சரிசெய்';

  @override
  String get adjustmentsBody =>
      'உங்கள் உள்ளூர் பள்ளிவாசல் அட்டவணையுடன் பொருந்த நிமிடங்களைக் கூட்டவும் குறைக்கவும்.';

  @override
  String get minutesShort => 'நிமி';

  @override
  String get daysShort => 'நா';

  @override
  String get decrease => 'குறை';

  @override
  String get increase => 'அதிகரி';

  @override
  String get hijriDateTitle => 'ஹிஜ்ரி தேதி';

  @override
  String get hijriAdjustment => 'ஹிஜ்ரி தேதியைச் சரிசெய்';

  @override
  String get hijriNote =>
      'உம்முல் குரா நாட்காட்டியின் அடிப்படையில். உங்கள் சமூகம் உள்ளூர் பிறையைப் பின்பற்றினால் ஒரு நாள் சரிசெய்யுங்கள்.';

  @override
  String get prayerNotifications => 'தொழுகை அறிவிப்புகள்';

  @override
  String get notificationSound => 'ஒலி';

  @override
  String get notificationSoundBody =>
      'அறிவிப்பு ஒலியை இயக்கு (அணைத்தால் ஒலியின்றி)';

  @override
  String get remindBefore => 'அறிவி';

  @override
  String get atPrayerTime => 'தொழுகை நேரத்தில்';

  @override
  String minutesBefore(int minutes) {
    return '$minutes நிமிடங்களுக்கு முன்';
  }

  @override
  String alertOnFor(String prayer) {
    return '$prayer அறிவிப்பு இயக்கத்தில்';
  }

  @override
  String alertOffFor(String prayer) {
    return '$prayer அறிவிப்பு அணைக்கப்பட்டது';
  }

  @override
  String get prayerAlertsOff => 'அணைக்கப்பட்டுள்ளது';

  @override
  String get notificationPermissionDenied =>
      'கணினி அமைப்புகளில் ஹிதாயாவுக்கான அறிவிப்புகள் அணைக்கப்பட்டுள்ளன.';

  @override
  String get prayerAccuracyNote =>
      'கணக்கிடப்பட்ட நேரங்கள் உள்ளூர் பள்ளிவாசல் அட்டவணையிலிருந்து சில நிமிடங்கள் மாறலாம்; பொருந்த “நேரங்களை நுணுக்கமாகச் சரிசெய்” பயன்படுத்துங்கள்.';

  @override
  String get nextPrayer => 'அடுத்த தொழுகை';

  @override
  String get remaining => 'மீதம்';

  @override
  String inDuration(String time) {
    return '$time இல்';
  }

  @override
  String get monthlyTimetable => 'மாதாந்திர அட்டவணை';

  @override
  String get previousMonth => 'முந்தைய மாதம்';

  @override
  String get nextMonth => 'அடுத்த மாதம்';

  @override
  String get dateColumn => 'தேதி';

  @override
  String get locationServicesOff => 'இருப்பிடச் சேவைகள் அணைக்கப்பட்டுள்ளன.';

  @override
  String get locationDenied =>
      'இருப்பிட அனுமதி வழங்கப்படவில்லை. அதற்குப் பதிலாக நகரத்தைத் தேர்வு செய்யலாம்.';

  @override
  String get locationDeniedForever =>
      'ஹிதாயாவுக்கு இருப்பிட அணுகல் தடுக்கப்பட்டுள்ளது. அமைப்புகளில் அனுமதிக்கவும் அல்லது நகரத்தைத் தேர்வு செய்யவும்.';

  @override
  String get locationUnavailable =>
      'உங்கள் இருப்பிடத்தைக் கண்டறிய முடியவில்லை. வெளியில் மீண்டும் முயலவும் அல்லது நகரத்தைத் தேர்வு செய்யவும்.';

  @override
  String get openSettings => 'அமைப்புகள்';

  @override
  String get qiblaFinder => 'கிப்லா திசை';

  @override
  String get qiblaNeedsLocation =>
      'கிப்லா திசை உங்கள் இருப்பிடத்திலிருந்து கணக்கிடப்படுகிறது. இருப்பிடத்தை அனுமதிக்கவும் அல்லது நகரத்தைத் தேர்வு செய்யவும்.';

  @override
  String qiblaBearing(String degrees) {
    return 'உண்மை வடக்கிலிருந்து $degrees° இல் கிப்லா';
  }

  @override
  String distanceToMakkah(int km) {
    return 'மக்காவுக்கு $km கி.மீ';
  }

  @override
  String get facingQibla => 'நீங்கள் கிப்லாவை நோக்கியுள்ளீர்கள்';

  @override
  String turnRight(int degrees) {
    return 'வலப்புறம் $degrees° திரும்புங்கள்';
  }

  @override
  String turnLeft(int degrees) {
    return 'இடப்புறம் $degrees° திரும்புங்கள்';
  }

  @override
  String get compassStarting => 'திசைகாட்டி தொடங்குகிறது…';

  @override
  String get compassNoTrueNorth =>
      'திசைகாட்டியால் இன்னும் உண்மை வடக்கைக் கண்டறிய முடியவில்லை. இருப்பிட அணுகலை அனுமதித்து அளவுதிருத்துங்கள்.';

  @override
  String noCompassSensor(String degrees) {
    return 'இந்தச் சாதனத்தில் திசைகாட்டி உணரி இல்லை. கிப்லா உண்மை வடக்கிலிருந்து கடிகாரத் திசையில் $degrees° – கைத்திசைகாட்டி அல்லது அறிந்த அடையாளத்தைப் பயன்படுத்துங்கள்.';
  }

  @override
  String get compassLowAccuracy => 'திசைகாட்டி துல்லியம் குறைவு.';

  @override
  String get calibrate => 'அளவுதிருத்து';

  @override
  String get calibrateCompass => 'திசைகாட்டியை அளவுதிருத்துங்கள்';

  @override
  String get calibrationSteps =>
      'தொலைபேசியைப் பிடித்து எட்டு வடிவில் சில முறை சாய்த்தபடி நகர்த்துங்கள். உலோகம், காந்தம், ஒலிபெருக்கிகள், காந்த உறைகளிலிருந்து விலகி இருங்கள்.';

  @override
  String get qiblaTips =>
      'தொலைபேசியைச் சமமாகப் பிடியுங்கள். இந்தத் திசை கஅபாவுக்கான (21.4225° வ, 39.8262° கி) பெருவட்டக் கணக்கீடு; இணையமின்றி இயங்கும்.';

  @override
  String get north => 'வ';

  @override
  String get east => 'கி';

  @override
  String get south => 'தெ';

  @override
  String get west => 'மே';

  @override
  String get remindersTitle => 'நினைவூட்டல்கள்';

  @override
  String get newReminder => 'புதிய நினைவூட்டல்';

  @override
  String get editReminder => 'நினைவூட்டலைத் திருத்து';

  @override
  String get remindersEmpty =>
      'குர்ஆன் வாசிப்பு, துஆ அல்லது மனனத்திற்கு நினைவூட்டல்களைச் சேர்க்கவும்.';

  @override
  String get reminderQuran => 'குர்ஆன் வாசிப்பு';

  @override
  String get reminderDua => 'தினசரி துஆ';

  @override
  String get reminderMemorization => 'மனனம்';

  @override
  String get reminderVerse => 'வசனம்';

  @override
  String get reminderCustom => 'தனிப்பயன்';

  @override
  String get reminderTitleLabel => 'தலைப்பு';

  @override
  String get reminderMessageLabel => 'செய்தி (விருப்பம்)';

  @override
  String get timeLabel => 'நேரம்';

  @override
  String get dateLabel => 'தேதி';

  @override
  String get repeatLabel => 'மீண்டும்';

  @override
  String get everyDay => 'தினமும்';

  @override
  String get someDays => 'சில நாட்கள்';

  @override
  String get once => 'ஒரு முறை';

  @override
  String get remindMeToRead => 'இதை வாசிக்க நினைவூட்டு';

  @override
  String readVerseReminder(String reference) {
    return '$reference வாசிக்கவும்';
  }

  @override
  String snoozeMinutes(int minutes) {
    return '$minutes நிமி தள்ளிவை';
  }

  @override
  String notificationPrayerTitle(String prayer) {
    return '$prayer நேரம்';
  }

  @override
  String notificationPrayerBody(String prayer, String place) {
    return '$place இல் $prayer நேரம் தொடங்கிவிட்டது';
  }

  @override
  String notificationPrayerSoon(String prayer, int minutes) {
    return '$prayer இன்னும் $minutes நிமிடங்களில்';
  }

  @override
  String get newDua => 'புதிய துஆ';

  @override
  String get editDua => 'துஆவைத் திருத்து';

  @override
  String get duaDiaryIntro =>
      'தனிப்பட்ட துஆக்களுக்கான உங்கள் தனி இடம். அனைத்தும் இந்தச் சாதனத்திலேயே இருக்கும்.';

  @override
  String duaCounts(int total, int answered) {
    return '$total துஆக்கள் · $answered நிறைவேறியவை';
  }

  @override
  String get searchDuas => 'உங்கள் துஆக்களைத் தேடுங்கள்';

  @override
  String get duaEmpty => 'உங்கள் முதல் துஆவை எழுதுங்கள்.';

  @override
  String get noMatches => 'எதுவும் பொருந்தவில்லை.';

  @override
  String get duaTitleLabel => 'தலைப்பு';

  @override
  String get duaTextLabel => 'உங்கள் துஆ';

  @override
  String get duaTextHint => 'எந்த மொழியிலும் எழுதலாம்';

  @override
  String get categoryLabel => 'வகை';

  @override
  String get duaCatFamily => 'குடும்பம்';

  @override
  String get duaCatHealth => 'உடல்நலம்';

  @override
  String get duaCatKnowledge => 'அறிவு';

  @override
  String get duaCatWork => 'வேலை';

  @override
  String get duaCatProtection => 'பாதுகாப்பு';

  @override
  String get duaCatGratitude => 'நன்றி';

  @override
  String get duaCatPersonal => 'தனிப்பட்டது';

  @override
  String get markImportant => 'முக்கியமானது';

  @override
  String get markAnswered => 'நிறைவேறியது / பதில் கிடைத்தது';

  @override
  String get answered => 'நிறைவேறியது';

  @override
  String get unanswered => 'பதில் இல்லை';

  @override
  String get privateNotesLabel => 'தனிப்பட்ட குறிப்புகள்';

  @override
  String get storedOnDevice => 'இந்தச் சாதனத்தில் மட்டுமே சேமிக்கப்படுகிறது.';

  @override
  String get deleteDuaTitle => 'இந்த துஆவை நீக்கவா?';

  @override
  String get deleteEntryTitle => 'இந்தப் பதிவை நீக்கவா?';

  @override
  String get cannotUndo => 'இதைத் திரும்பப் பெற முடியாது.';

  @override
  String get itemMissing => 'இந்த உருப்படி இப்போது இல்லை.';

  @override
  String get filterAll => 'அனைத்தும்';

  @override
  String get filterActive => 'நடப்பில்';

  @override
  String get filterAnswered => 'நிறைவேறியவை';

  @override
  String get filterImportant => 'முக்கியமானவை';

  @override
  String get filterQuestions => 'கேள்விகள்';

  @override
  String get filterUnanswered => 'பதில் இல்லாதவை';

  @override
  String get filterNotes => 'குறிப்புகள்';

  @override
  String get notesTitle => 'கேள்விகள் & குறிப்புகள்';

  @override
  String get notesDisclaimer =>
      'கேள்விகளையும் கற்றவற்றையும் பதிவு செய்யுங்கள். ஹிதாயா மார்க்கப் பதில்களை உருவாக்குவதில்லை: தகுதியான அறிஞர்களிடமிருந்து பெற்ற பதில்களை ஆதாரத்துடன் எழுதுங்கள்.';

  @override
  String get searchNotes => 'கேள்விகள், குறிப்புகளைத் தேடுங்கள்';

  @override
  String get notesEmpty =>
      'அறிஞரிடம் கேட்க ஒரு கேள்வியையோ பாடத்திலிருந்து ஒரு குறிப்பையோ சேர்க்கவும்.';

  @override
  String get newEntry => 'புதியது';

  @override
  String get editEntry => 'திருத்து';

  @override
  String get kindQuestion => 'கேள்வி';

  @override
  String get kindNote => 'குறிப்பு';

  @override
  String get questionLabel => 'உங்கள் கேள்வி';

  @override
  String get questionDetailsLabel => 'விவரங்கள் (விருப்பம்)';

  @override
  String get titleLabel => 'தலைப்பு';

  @override
  String get noteBodyLabel => 'குறிப்பு';

  @override
  String get referencesLabel => 'ஆதாரங்கள்';

  @override
  String get referencesHint => 'எ.கா. சூரா, வசனம், ஹதீஸ் எண், நூல், அறிஞர்';

  @override
  String get answerLabel => 'பெற்ற பதில்';

  @override
  String get answerHint => 'யார் பதிலளித்தார், அவர்களின் ஆதாரம்';

  @override
  String get noteCatSalah => 'தொழுகை';

  @override
  String get noteCatQuran => 'குர்ஆன் புரிதல்';

  @override
  String get noteCatHadith => 'ஹதீஸ் விளக்கம்';

  @override
  String get noteCatHistory => 'இஸ்லாமிய வரலாறு';

  @override
  String get noteCatDaily => 'தினசரி கற்றல்';

  @override
  String get noteCatOther => 'மற்றவை';

  @override
  String get privacyLockTitle => 'துஆ நாட்குறிப்பு & குறிப்புகளைப் பூட்டு';

  @override
  String get privacyLockBody =>
      'Face ID, கைரேகை அல்லது சாதனக் கடவுக்குறியீடு தேவை';

  @override
  String get privacyLockUnavailable =>
      'இதைப் பயன்படுத்த இந்தச் சாதனத்தில் திரைப் பூட்டை அமைக்கவும்.';

  @override
  String get privateSpaceLocked =>
      'உங்கள் துஆ நாட்குறிப்பும் குறிப்புகளும் பூட்டப்பட்டுள்ளன.';

  @override
  String get unlock => 'திற';

  @override
  String get unlockReason =>
      'உங்கள் தனிப்பட்ட துஆ நாட்குறிப்பையும் குறிப்புகளையும் திறக்கவும்';

  @override
  String get sourcePrayerData => 'தொழுகை நேரம், நாட்காட்டி & இடங்கள்';

  @override
  String get addNote => 'குறிப்பு சேர்';

  @override
  String get editNote => 'குறிப்பைத் திருத்து';

  @override
  String get removeBookmark => 'புக்மார்க்கை நீக்கு';

  @override
  String get moreActions => 'மேலும்';

  @override
  String get share => 'பகிர்';

  @override
  String get copyText => 'உரையை நகலெடு';

  @override
  String get openInReader => 'குர்ஆன் வாசிப்பில் திற';

  @override
  String get listenFromStart => 'தொடக்கத்திலிருந்து கேள்';

  @override
  String get languageEnglish => 'ஆங்கிலம்';

  @override
  String get languageTamil => 'தமிழ்';

  @override
  String get arabicTextSize => 'அரபு எழுத்தின் அளவு';

  @override
  String get translatorNotNamed =>
      'மூலத்தில் மொழிபெயர்ப்பாளர் பெயர் குறிப்பிடப்படவில்லை';

  @override
  String matchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பொருத்தங்கள்',
      one: '1 பொருத்தம்',
    );
    return '$_temp0';
  }

  @override
  String topMatches(int count) {
    return 'முதல் $count பொருத்தங்கள்';
  }

  @override
  String get dailyHadith => 'இன்றைய ஹதீஸ்';

  @override
  String get hadithPreparing =>
      'ஹதீஸ் தொகுப்புகள் தயாராகின்றன. இது ஒருமுறை மட்டுமே.';

  @override
  String get hadithSearchHint => 'ஹதீஸ் அல்லது எண்ணைத் தேடுக (எ.கா. Bukhari 1)';

  @override
  String get hadithSearchTips =>
      'அரபு, ஆங்கிலம் அல்லது தமிழில் சொற்களை, அல்லது \"Bukhari 1\", \"Muslim 8a\" போன்ற குறிப்பைத் தேடுக.';

  @override
  String hadithCollectionStats(int hadiths, int books) {
    return '$hadiths ஹதீஸ்கள் · $books நூல்கள்';
  }

  @override
  String hadithTranslatorLine(String name) {
    return 'ஆங்கில மொழிபெயர்ப்பு: $name';
  }

  @override
  String hadithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ஹதீஸ்கள்',
      one: '1 ஹதீஸ்',
    );
    return '$_temp0';
  }

  @override
  String get hadithSaved => 'சேமித்த ஹதீஸ்கள்';

  @override
  String hadithSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count சேமிக்கப்பட்டன',
      one: '1 சேமிக்கப்பட்டது',
      zero: 'புக்மார்க்குகளும் குறிப்புகளும் இங்கே தோன்றும்',
    );
    return '$_temp0';
  }

  @override
  String get hadithSavedEmpty =>
      'ஒரு ஹதீஸை புக்மார்க் செய்தால் அல்லது குறிப்பு சேர்த்தால் அது இங்கே தோன்றும்.';

  @override
  String hadithSourceSummary(String source) {
    return 'உரைகள்: $source. முழுக் குறிப்புக்கும் மொழிபெயர்ப்பாளர்களுக்கும் எந்த ஹதீஸிலும் மெனுவைத் திறக்கவும்.';
  }

  @override
  String get hadithIntroduction => 'முன்னுரை';

  @override
  String hadithEditionNumber(String number) {
    return 'பதிப்பு எண் $number';
  }

  @override
  String hadithInBook(int book, int hadith) {
    return 'நூல் $book, ஹதீஸ் $hadith';
  }

  @override
  String get hadithNoBookReference => 'மூலத்தில் நூல்வாரிக் குறிப்பு இல்லை';

  @override
  String get hadithArabicMissing =>
      'இந்தப் பதிவுக்கு மூலப் பதிப்பில் அரபு உரை இல்லை.';

  @override
  String get hadithTranslationMissing =>
      'இந்த ஹதீஸுக்கு மூலப் பதிப்பில் கிடைக்கவில்லை.';

  @override
  String hadithTranslationLabel(String language, String translator) {
    return '$language மொழிபெயர்ப்பு · $translator';
  }

  @override
  String get hadithDisplayOptions => 'காட்சி';

  @override
  String get hadithReferenceInfo => 'குறிப்புத் தகவல்';

  @override
  String get hadithNoteTitle => 'உங்கள் குறிப்பு';

  @override
  String get hadithNoteHint => 'இந்தச் சாதனத்தில் மட்டும்';

  @override
  String get hadithCollection => 'தொகுப்பு';

  @override
  String get hadithReference => 'குறிப்பு';

  @override
  String get hadithNumbering => 'எண்ணிடல்';

  @override
  String get hadithNumberingAbdulBaqi =>
      'முஹம்மத் ஃபுஆத் அப்துல் பாகீ (ஒரே எண்ணின் கீழ் உள்ள அறிவிப்புகள் a, b, c… என எழுத்திடப்படும்)';

  @override
  String get hadithBook => 'நூல்';

  @override
  String get hadithInBookLabel => 'நூல்வாரிக் குறிப்பு';

  @override
  String get hadithEditionNumberLabel => 'பதிப்பு எண்';

  @override
  String get hadithTranslators => 'மொழிபெயர்ப்புகள்';

  @override
  String get hadithSource => 'மூலம்';

  @override
  String hadithSourceCommit(String commit) {
    return 'பதிப்பு $commit';
  }

  @override
  String get hadithSourceNote =>
      'உரைகள் மூலப் பதிப்பில் உள்ளவாறே காட்டப்படுகின்றன. மூலத்தில் உள்ள இடைவெளிகள் (தமிழ் இல்லாதவை, குறிப்பு இல்லாதவை) இடைவெளிகளாகவே காட்டப்படும்; ஒருபோதும் நிரப்பப்படாது.';

  @override
  String hadithShareTranslation(String names) {
    return 'மொழிபெயர்ப்பு – $names';
  }

  @override
  String hadithShareSource(String source) {
    return 'மூலம்: $source · ஹிதாயாவிலிருந்து பகிரப்பட்டது';
  }

  @override
  String get contentPendingReview =>
      'இந்தப் பாடங்கள் ஹிதாயாவுக்காகத் தயாரிக்கப்பட்டவை; தகுதியான ஆசிரியரின் சரிபார்ப்புக்காகக் காத்திருக்கின்றன. குர்ஆன் உரையும் எடுத்துக்காட்டுகளும் செயலியின் சரிபார்க்கப்பட்ட குர்ஆன் தரவிலிருந்து வருகின்றன.';

  @override
  String get levelBeginner => 'தொடக்க நிலை';

  @override
  String get levelIntermediate => 'இடை நிலை';

  @override
  String get levelAdvanced => 'மேம்பட்ட நிலை';

  @override
  String get learningProgressTitle => 'கற்றல் முன்னேற்றம்';

  @override
  String learnedToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'இன்று $count பாடங்கள்',
      one: 'இன்று 1 பாடம்',
      zero: 'இன்று இன்னும் படிக்கவில்லை',
    );
    return '$_temp0';
  }

  @override
  String learningStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days நாள் தொடர்ச்சி',
      one: '1 நாள் தொடர்ச்சி',
      zero: 'இன்னும் தொடர்ச்சி இல்லை',
    );
    return '$_temp0';
  }

  @override
  String learnedTotal(int count) {
    return '$count கற்றவை';
  }

  @override
  String progressOf(int done, int total) {
    return '$total இல் $done';
  }

  @override
  String lessonsProgress(int done, int total) {
    return '$total பாடங்களில் $done படிக்கப்பட்டன';
  }

  @override
  String get markStudied => 'படித்ததாகக் குறி';

  @override
  String get markedStudied => 'படிக்கப்பட்டது';

  @override
  String get markLearned => 'கற்றதாகக் குறி';

  @override
  String get markedLearned => 'கற்றது';

  @override
  String get markRead => 'இதை ஓதிவிட்டேன்';

  @override
  String get markedRead => 'ஓதப்பட்டது';

  @override
  String get notTriedYet => 'இன்னும் முயற்சிக்கவில்லை';

  @override
  String bestScore(int percent) {
    return 'சிறந்தது $percent%';
  }

  @override
  String quizScore(int correct, int total) {
    return '$total இல் $correct சரி';
  }

  @override
  String questionOf(int n, int total) {
    return 'கேள்வி $n / $total';
  }

  @override
  String get answerCorrect => 'சரி.';

  @override
  String answerWrong(String answer) {
    return 'சரியில்லை – விடை: $answer.';
  }

  @override
  String get nextQuestion => 'அடுத்து';

  @override
  String get seeScore => 'மதிப்பெண்ணைப் பார்';

  @override
  String get tryAgain => 'மீண்டும் முயற்சி';

  @override
  String get quizUnavailable => 'இந்தப் பயிற்சிக்குக் கேள்விகள் இல்லை.';

  @override
  String get exampleVerse => 'எடுத்துக்காட்டு';

  @override
  String get quranExamples => 'குர்ஆனிலிருந்து எடுத்துக்காட்டுகள்';

  @override
  String get quranExamplesNote =>
      'விதி பொருந்தும் இடத்தை வண்ண எழுத்துகள் காட்டுகின்றன (தன்ஸீல் உரையின் cpfair/quran-tajweed குறிப்புகளிலிருந்து). வசனத்தைக் கேட்க இயக்கு பொத்தானைத் தொடவும்.';

  @override
  String get practiceThisRule => 'இந்த விதியைப் பயிற்சி செய்';

  @override
  String get practiceAllRules => 'எல்லா விதிகளையும் பயிற்சி செய்';

  @override
  String get tajweedPractice => 'தஜ்வீத் பயிற்சி';

  @override
  String get whichRuleApplies =>
      'குறிக்கப்பட்ட எழுத்துகளுக்கு எந்த விதி பொருந்தும்?';

  @override
  String get coachAlphabet => 'அரபு எழுத்துகள்';

  @override
  String get coachHarakat => 'ஹரகாத் (உயிர்க்குறிகள்)';

  @override
  String get coachJoining => 'எழுத்துகளை இணைத்தல்';

  @override
  String get coachReading => 'ஓதுதல் பயிற்சி';

  @override
  String get coachVocabulary => 'குர்ஆன் சொற்கள்';

  @override
  String get quizLetters => 'எழுத்து வினாடி வினா';

  @override
  String get quizHarakat => 'ஹரகாத் வினாடி வினா';

  @override
  String get quizVocabulary => 'சொற்கள் வினாடி வினா';

  @override
  String get quizWhichLetter => 'இது எந்த எழுத்து?';

  @override
  String get quizHowRead => 'இது எவ்வாறு ஓதப்படும்?';

  @override
  String get quizWordMeaning => 'இந்தச் சொல்லின் பொருள் என்ன?';

  @override
  String get coachAudioNote =>
      'உச்சரிப்பு உண்மையான ஓதலாகும்: ஒவ்வொரு சொல், எழுத்து எடுத்துக்காட்டு, உயிர்க்குறி எடுத்துக்காட்டுக்கும் Quran.com இன் சொல்வாரி ஒலிப்பதிவுகள்; முழு வசனங்களுக்கு வசன ஓதல். ஒரு சொல் முதல்முறை கேட்கும்போது பதிவிறங்கும், பிறகு இணையமின்றி இயங்கும். எழுத்துகள் தனி எழுத்துப் பதிவுகளால் அல்ல, குர்ஆன் சொற்களின் மூலம் கற்பிக்கப்படுகின்றன.';

  @override
  String letterSound(String sound) {
    return 'ஒலி: $sound';
  }

  @override
  String letterMakhraj(String place) {
    return 'உச்சரிப்பிடம்: $place';
  }

  @override
  String get makhrajJawf => 'வாயின் வெற்றிடம் (அல்-ஜவ்ஃப்)';

  @override
  String get makhrajThroat => 'தொண்டை (அல்-ஹல்க்)';

  @override
  String get makhrajTongue => 'நாவு (அல்-லிஸான்)';

  @override
  String get makhrajLips => 'உதடுகள் (அஷ்-ஷஃபதான்)';

  @override
  String get letterForms => 'வடிவங்கள்';

  @override
  String get formIsolated => 'தனி';

  @override
  String get formInitial => 'தொடக்கம்';

  @override
  String get formMedial => 'நடு';

  @override
  String get formFinal => 'இறுதி';

  @override
  String get letterNonConnector =>
      'இந்த எழுத்து அடுத்த எழுத்துடன் ஒருபோதும் இணையாது; எனவே அடுத்த எழுத்து தொடக்க வடிவத்தைப் பெறும்.';

  @override
  String get withHarakat => 'ஹரகாத்துடன்';

  @override
  String hearLetterName(String verse) {
    return 'அதன் பெயர் ஓதப்படுவதைக் கேள் ($verse)';
  }

  @override
  String get joiningIntro =>
      'பெரும்பாலான எழுத்துகள் இருபுறமும் உள்ள எழுத்துகளுடன் இணைந்து வடிவம் மாறும்: தனி வடிவம் தவிர தொடக்க, நடு, இறுதி வடிவங்கள் உண்டு.';

  @override
  String get joiningNonConnectors =>
      'ஆறு எழுத்துகள் தமக்கு முன் உள்ள எழுத்துடன் மட்டுமே இணையும்:';

  @override
  String get joiningExercise =>
      'எழுத்துகளை இணைக்கவும் – குர்ஆனிலிருந்து சொற்கள்';

  @override
  String get showJoined => 'சொல்லைக் காட்டு';

  @override
  String wordOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'குர்ஆனில் தனிச் சொல்லாக $count முறை',
      one: 'குர்ஆனில் தனிச் சொல்லாக ஒருமுறை',
    );
    return '$_temp0';
  }

  @override
  String get readingIntro =>
      'முதலில் ஒவ்வொரு வசனத்தையும் நீங்களே ஓதுங்கள்; பிறகு ஓதலைக் கேட்டு உங்கள் ஓதலைச் சரிபாருங்கள்.';

  @override
  String get readingSteps =>
      'மெதுவாக ஓதுங்கள்; பிறகு ஓதுபவருடன் ஒப்பிட ஒவ்வொரு வசனத்திலும் இயக்கு பொத்தானைத் தொடுங்கள்.';

  @override
  String get showMeaning => 'பொருளைக் காட்டு';

  @override
  String get vocabularyIntro =>
      'குர்ஆனில் அடிக்கடி வரும் சொற்கள். எண்ணிக்கையும் எடுத்துக்காட்டு வசனமும் குர்ஆன் உரையிலிருந்து எடுக்கப்படுகின்றன; சொல்லை அதன் வசனத்தில் காண அதைத் தொடுங்கள்.';

  @override
  String get bayanTopics => 'தலைப்புகள்';

  @override
  String get bayanSaved => 'பின்னர் பார்க்க & புக்மார்க்குகள்';

  @override
  String get bayanLectures => 'சொற்பொழிவுகள்';

  @override
  String get bayanSearchHint => 'தலைப்புகளையும் சொற்பொழிவுகளையும் தேடுக';

  @override
  String get bayanAddLecture => 'சொற்பொழிவு சேர்';

  @override
  String get bayanProviderNote =>
      'ஹிதாயா சொற்பொழிவுகளை உள்ளடக்குவதோ உருவாக்குவதோ இல்லை. நீங்கள் நம்பும் அறிஞர்களின் உரைகளைச் சேர்க்கவும்; சரிபார்க்கப்பட்ட கல்வி வழங்குநர்களின் சொற்பொழிவுகளைப் பின்னர் இணைக்கலாம்.';

  @override
  String get bayanSaveTopic => 'தலைப்பைச் சேமி';

  @override
  String get bayanUnsaveTopic => 'சேமித்த தலைப்பை நீக்கு';

  @override
  String get bayanNoLectures =>
      'இந்தத் தலைப்புக்கு இன்னும் சொற்பொழிவுகள் சேமிக்கப்படவில்லை.';

  @override
  String get bayanReadingMaterials => 'குர்ஆனிலிருந்து வாசிப்பு';

  @override
  String get bayanRelatedHadith => 'தொடர்புடைய ஹதீஸ்கள்';

  @override
  String get bayanAudio => 'ஒலி';

  @override
  String get bayanVideo => 'காணொளி';

  @override
  String get bayanReading => 'வாசிப்பு';

  @override
  String get bayanOpen => 'திற';

  @override
  String get bayanCannotOpen => 'இந்த இணைப்பைத் திறக்க முடியவில்லை.';

  @override
  String get bayanPlaybackError => 'இயக்க முடியவில்லை';

  @override
  String get bayanSpeaker => 'பேச்சாளர் (விருப்பம்)';

  @override
  String get bayanLink => 'இணைப்பு (விருப்பம்)';

  @override
  String get bayanLinkInvalid =>
      'https:// எனத் தொடங்கும் இணைய இணைப்பை உள்ளிடவும்';

  @override
  String get bayanTopic => 'தலைப்பு';

  @override
  String get bayanNotes => 'குறிப்புகள் (விருப்பம்)';

  @override
  String get bayanSaveForLater => 'பின்னர் பார்க்கச் சேமி';

  @override
  String get bayanVerifyNote =>
      'தகுதியான, நம்பகமான அறிஞர்களின் சொற்பொழிவுகளைச் சேர்க்கவும். உங்கள் நூலகம் இந்தச் சாதனத்திலேயே இருக்கும்.';

  @override
  String get sourceHadith => 'ஹதீஸ்';

  @override
  String get sourceLearning => 'கற்றல் உள்ளடக்கம்';

  @override
  String get bayanPlay => 'சொற்பொழிவை இயக்கு';

  @override
  String get dailyInspiration => 'இன்றைய சிந்தனை';

  @override
  String get dailyVerse => 'வசனம்';

  @override
  String get dailyDua => 'துஆ';

  @override
  String get todayProgress => 'இன்று';

  @override
  String get statVersesToday => 'ஓதிய வசனங்கள்';

  @override
  String get statMinutesToday => 'வாசித்த நிமிடங்கள்';

  @override
  String get statReadingStreak => 'நாள் தொடர்ச்சி';

  @override
  String get pronounce => 'உச்சரிப்பைக் கேள்';

  @override
  String get pronunciationOffline =>
      'ஒரு சொல்லை முதல்முறை கேட்க இணைய இணைப்பு தேவை; அதன் பிறகு இணையமின்றி இயங்கும்.';

  @override
  String wordFromVerse(String verse) {
    return '$verse இலிருந்து ஓதப்பட்ட சொல்';
  }

  @override
  String hearWord(String word) {
    return '$word ஐக் கேள்';
  }

  @override
  String get hearInWord => 'குர்ஆன் சொல்லில் கேள்';

  @override
  String get wordByWord => 'சொல் சொல்லாக';

  @override
  String get wordByWordHint => 'ஒரு சொல்லைத் தனியாகக் கேட்க அதைத் தொடவும்';

  @override
  String get sourceWordAudio => 'சொல்வாரி ஓதல்';

  @override
  String get guideOff => 'இல்லை';

  @override
  String get guideTamil => 'தமிழ் எழுத்தில்';

  @override
  String get guideTanglish => 'Tanglish (ஆங்கில எழுத்தில்)';

  @override
  String get guideBoth => 'தமிழ் மற்றும் Tanglish';

  @override
  String get pronunciationGuideTitle => 'உச்சரிப்பு வழிகாட்டி';

  @override
  String pronunciationGuideExample(String example) {
    return 'எ.கா. $example';
  }

  @override
  String get pronunciationGuideBody =>
      'அரபு எழுத்துகள், சொற்கள், வசனங்களுக்குக் கீழே அவற்றை ஓத உதவக் காட்டப்படும். இது Quran.com சொல் ஒலிபெயர்ப்பைப் பின்பற்றுகிறது. தமிழ், ஆங்கில எழுத்துகளால் எல்லா அரபு ஒலிகளையும் சரியாகக் காட்ட முடியாது; எனவே எப்போதும் அரபியிலிருந்து ஓதி, ஓதலைக் கேளுங்கள்.';

  @override
  String sayLetterName(String name) {
    return '\"$name\" என்று சொல்';
  }

  @override
  String get noArabicVoice =>
      'இந்தச் சாதனத்தில் அரபு குரல் இல்லை. உங்கள் தொலைபேசியின் உரையிலிருந்து பேச்சு அமைப்புகளில் சேர்க்கவும்.';

  @override
  String get deviceVoiceNote =>
      'எழுத்தின் பெயர் உங்கள் தொலைபேசியின் குரலில் சொல்லப்படுகிறது. சரியான உச்சரிப்புக்குக் கீழே உள்ள ஓதப்பட்ட சொல்லைக் கேட்டு, ஆசிரியரிடம் சரிபாருங்கள்.';

  @override
  String get enableCompass => 'திசைகாட்டியை இயக்கு';
}
