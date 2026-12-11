// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'هداية';

  @override
  String get welcomeGreeting => 'السلام عليكم';

  @override
  String get welcomeBody => 'قبل أن تبدأ، لنبدأ من حيث بدأ الوحي.';

  @override
  String get welcomeBegin => 'ابدأ';

  @override
  String get alAlaqIntro => 'أول ما نزل من القرآن على النبي ﷺ';

  @override
  String verseNumber(int number) {
    return 'الآية $number';
  }

  @override
  String playVerse(int number) {
    return 'استمع إلى الآية $number';
  }

  @override
  String get listen => 'استمع إلى التلاوة';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String recitationBy(String name) {
    return 'القارئ: $name';
  }

  @override
  String get continueLabel => 'متابعة';

  @override
  String get back => 'رجوع';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get duaHeading => 'دعاء طلب العلم';

  @override
  String get duaTransliterationLabel => 'النطق';

  @override
  String duaFromVerse(String reference) {
    return 'من سورة طه · $reference';
  }

  @override
  String get showFullVerse => 'عرض الآية كاملة';

  @override
  String get hideFullVerse => 'إخفاء الآية';

  @override
  String get beginJourney => 'ابدأ رحلتك مع القرآن';

  @override
  String get translationNotice => 'الترجمة بيان لمعاني القرآن وليست هي القرآن.';

  @override
  String get audioError => 'تعذر تشغيل التلاوة.';

  @override
  String get loadError => 'تعذر تحميل المحتوى.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get homeGreeting => 'السلام عليكم';

  @override
  String get homeSubtitle => 'مرحبًا بك في هداية';

  @override
  String get quickAccess => 'وصول سريع';

  @override
  String get moduleQuran => 'القرآن';

  @override
  String get modulePrayerTimes => 'مواقيت الصلاة';

  @override
  String get moduleQibla => 'القبلة';

  @override
  String get moduleDuaDiary => 'دفتر الدعاء';

  @override
  String get moduleTajweed => 'التجويد';

  @override
  String get moduleArabicCoach => 'معلم العربية';

  @override
  String get moduleHadith => 'الحديث';

  @override
  String get moduleBayan => 'البيان';

  @override
  String get moduleNotes => 'الملاحظات';

  @override
  String get comingSoon => 'قريبًا';

  @override
  String moduleComingSoon(String module) {
    return '$module قريبًا إن شاء الله.';
  }

  @override
  String get revisitIntroTitle => 'أول الوحي';

  @override
  String get revisitIntroBody => 'أعد قراءة سورة العلق ١–٥ ودعاء طلب العلم.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get appearanceTitle => 'المظهر';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeSepia => 'بني';

  @override
  String get languageTitle => 'لغة التطبيق';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get introductionTitle => 'المقدمة';

  @override
  String get aboutTitle => 'حول التطبيق';

  @override
  String get aboutMission => 'رفيق هادئ لقراءة القرآن وتعلّمه وحفظه.';

  @override
  String get sourcesTitle => 'المصادر والإسناد';

  @override
  String get sourceQuranText => 'النص القرآني';

  @override
  String get sourceTranslations => 'الترجمات';

  @override
  String get sourceRecitation => 'التلاوة';

  @override
  String get sourceFonts => 'الخطوط';

  @override
  String version(String version) {
    return 'الإصدار $version';
  }

  @override
  String get addBookmark => 'إضافة علامة';

  @override
  String get editBookmark => 'تعديل العلامة';

  @override
  String get addToAnotherCollection => 'إضافة إلى مجموعة أخرى';

  @override
  String get bookmarked => 'محفوظة';

  @override
  String get bookmarksTitle => 'العلامات';

  @override
  String bookmarksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count علامة',
      many: '$count علامة',
      few: '$count علامات',
      two: 'علامتان',
      one: 'علامة واحدة',
      zero: 'لا توجد علامات',
    );
    return '$_temp0';
  }

  @override
  String get bookmarkRange => 'الآيات';

  @override
  String get throughVerse => 'حتى الآية';

  @override
  String get fewerVerses => 'آيات أقل';

  @override
  String get moreVerses => 'آيات أكثر';

  @override
  String get collectionLabel => 'المجموعة';

  @override
  String get collectionsTab => 'المجموعات';

  @override
  String get historyTab => 'السجل';

  @override
  String get newCollection => 'مجموعة جديدة';

  @override
  String get renameCollection => 'إعادة التسمية';

  @override
  String get collectionName => 'اسم المجموعة';

  @override
  String get collectionDailyReading => 'القراءة اليومية';

  @override
  String get collectionMemorization => 'الحفظ';

  @override
  String get collectionImportantVerses => 'آيات مهمة';

  @override
  String get collectionFamilyReading => 'القراءة العائلية';

  @override
  String get collectionStudyNotes => 'ملاحظات الدراسة';

  @override
  String get collectionEmpty =>
      'لا توجد علامات بعد. اضغط على أي آية في القارئ لحفظها.';

  @override
  String get collectionMissing => 'هذه المجموعة لم تعد موجودة.';

  @override
  String deleteCollectionTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String deleteCollectionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ستُحذف علاماتها ($count) أيضًا.',
      one: 'ستُحذف العلامة الموجودة فيها أيضًا.',
      zero: 'هذه المجموعة فارغة.',
    );
    return '$_temp0';
  }

  @override
  String get colorLabel => 'اللون';

  @override
  String get useCollectionColor => 'لون المجموعة';

  @override
  String get personalNote => 'ملاحظة شخصية';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get remove => 'إزالة';

  @override
  String get clear => 'مسح';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get more => 'المزيد';

  @override
  String get clearHistoryTitle => 'مسح سجل القراءة';

  @override
  String get historyEmpty => 'سيظهر سجل قراءتك هنا.';

  @override
  String get continueReading => 'متابعة القراءة';

  @override
  String get resume => 'استئناف';

  @override
  String verseOf(int ayah, int total) {
    return 'الآية $ayah من $total';
  }

  @override
  String verseShort(int ayah) {
    return 'آية $ayah';
  }

  @override
  String quranProgress(String percent) {
    return '$percent٪ من القرآن';
  }

  @override
  String get startReadingTitle => 'ابدأ قراءة القرآن';

  @override
  String get startReadingBody => 'افتح فهرس السور لتختار من أين تبدأ.';

  @override
  String get copyVerse => 'نسخ الآية';

  @override
  String get copied => 'تم النسخ';

  @override
  String arabicTextSource(String source) {
    return 'النص العربي: $source';
  }

  @override
  String get footnotes => 'الحواشي';

  @override
  String get goTo => 'انتقال إلى';

  @override
  String get goToVerse => 'الانتقال إلى آية';

  @override
  String goToPage(int total) {
    return 'الانتقال إلى صفحة (١–$total)';
  }

  @override
  String verseRange(int total) {
    return 'رقم الآية (١–$total)';
  }

  @override
  String juzNumber(int number) {
    return 'الجزء $number';
  }

  @override
  String hizbQuarter(int hizb, int quarter) {
    return 'الحزب $hizb · $quarter/٤';
  }

  @override
  String pageNumber(int number) {
    return 'الصفحة $number';
  }

  @override
  String rukuNumber(int number) {
    return 'الركوع $number';
  }

  @override
  String get rukusTitle => 'الركوعات';

  @override
  String manzilNumber(int number) {
    return 'المنزل $number';
  }

  @override
  String get sajdah => 'سجدة';

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String versesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آية',
      many: '$count آية',
      few: '$count آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String rukusCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ركوع',
      many: '$count ركوعًا',
      few: '$count ركوعات',
      two: 'ركوعان',
      one: 'ركوع واحد',
    );
    return '$_temp0';
  }

  @override
  String get previousSurah => 'السورة السابقة';

  @override
  String get nextSurah => 'السورة التالية';

  @override
  String get surahIndex => 'فهرس السور';

  @override
  String get tabSurah => 'السور';

  @override
  String get tabJuz => 'الأجزاء';

  @override
  String get tabPage => 'الصفحات';

  @override
  String get tabManzil => 'المنازل';

  @override
  String get search => 'بحث';

  @override
  String get searchHint => 'سورة، ٢:٢٥٥، عربي، إنجليزي أو تاميلي';

  @override
  String get searchTips =>
      'ابحث بأسماء السور، أو بمرجع مثل ٢:٢٥٥، أو برقم الجزء أو الصفحة، أو بكلمات عربية (بالتشكيل أو بدونه) أو إنجليزية أو تاميلية.';

  @override
  String get recentSearches => 'عمليات البحث الأخيرة';

  @override
  String noResults(String query) {
    return 'لا توجد نتائج لـ «$query».';
  }

  @override
  String matchingVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آيات مطابقة',
      one: 'آية مطابقة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get readingSettingsTitle => 'إعدادات القراءة';

  @override
  String get readingSettingsSubtitle =>
      'نمط الخط، الترجمات، حجم النص والمسافات';

  @override
  String get arabicStyleTitle => 'الرسم والخط العربي';

  @override
  String get styleUthmaniAmiri => 'الرسم العثماني · أميري قرآن';

  @override
  String get styleUthmaniScheherazade => 'الرسم العثماني · شهرزاد';

  @override
  String get styleNaskh => 'النسخ · الرسم الإملائي';

  @override
  String get styleUthmaniDescription => 'رسم مصحف المدينة (العثماني)';

  @override
  String get styleNaskhDescription => 'الرسم الإملائي بخط النسخ';

  @override
  String get translationTitle => 'الترجمة';

  @override
  String get modeArabicOnly => 'العربية';

  @override
  String get modeAll => 'الكل';

  @override
  String get textSizeTitle => 'النص والمسافات';

  @override
  String get arabicSize => 'حجم العربية';

  @override
  String get translationSize => 'حجم الترجمة';

  @override
  String get lineSpacing => 'تباعد الأسطر';

  @override
  String get verseSpacing => 'تباعد الآيات';

  @override
  String get resetReadingSettings => 'استعادة الإعدادات الافتراضية';

  @override
  String get sourceMetadata =>
      'مواضع الأجزاء والأحزاب والمنازل والركوعات والصفحات والسجدات: Tanzil quran-data (CC BY)';

  @override
  String contentVersion(String version) {
    return 'إصدار بيانات القرآن $version';
  }

  @override
  String topMatchingVerses(int count) {
    return 'أفضل $count آية مطابقة';
  }

  @override
  String get close => 'إغلاق';

  @override
  String get play => 'تشغيل';

  @override
  String get previousVerse => 'الآية السابقة';

  @override
  String get nextVerse => 'الآية التالية';

  @override
  String get recitationSettings => 'إعدادات التلاوة';

  @override
  String get recitationUnavailable => 'التلاوة غير متاحة – تحقق من الاتصال';

  @override
  String get reciterTitle => 'القارئ';

  @override
  String get playbackSpeed => 'سرعة التشغيل';

  @override
  String get repeatOff => 'بدون تكرار';

  @override
  String get repeatVerse => 'تكرار الآية';

  @override
  String get repeatSurah => 'تكرار السورة';

  @override
  String get followRecitation => 'متابعة التلاوة';

  @override
  String get followRecitationBody => 'التمرير لإبقاء الآية المتلوة ظاهرة';

  @override
  String get offlineAudio => 'الصوت دون اتصال';

  @override
  String get download => 'تنزيل';

  @override
  String get downloadSurahAudio => 'تنزيل هذه السورة';

  @override
  String get surahAvailableOffline => 'متاحة دون اتصال';

  @override
  String get downloadFailed => 'توقف التنزيل – أعد المحاولة عند الاتصال';

  @override
  String downloadingVerses(int done, int total) {
    return 'جارٍ تنزيل $done من $total';
  }

  @override
  String versesDownloaded(int done, int total) {
    return '$done من $total آية على هذا الجهاز';
  }

  @override
  String get recitationSourceNote =>
      'تُبث التلاوات آيةً آيةً من EveryAyah.com، وتعمل السور المنزّلة دون اتصال بالإنترنت.';

  @override
  String get fingerReadingMode => 'وضع القراءة بالإصبع';

  @override
  String get fingerReadingIntro =>
      'مرّر إصبعًا واحدًا على السطور أثناء القراءة، فتُظلَّل الآية والكلمة تحت إصبعك. استخدم إصبعين للتمرير، أو أبقِ إصبعك قرب الحافة العليا أو السفلى للتحرك بهدوء.';

  @override
  String get fingerHint => 'إصبع للقراءة · إصبعان للتمرير';

  @override
  String get fingerWhenTouching => 'عندما يصل إصبعي إلى آية';

  @override
  String get fingerHighlightOnly => 'التظليل فقط';

  @override
  String get fingerHighlightRecite => 'التظليل والتلاوة';

  @override
  String get fingerHighlightTranslation => 'التظليل وعرض الترجمة';

  @override
  String get fingerReciteAdvance => 'التلاوة والمتابعة تلقائيًا';

  @override
  String get exitFingerReading => 'الخروج من القراءة بالإصبع';

  @override
  String get highlightColor => 'لون التظليل';

  @override
  String get highlightWord => 'تظليل الكلمة تحت إصبعي أيضًا';

  @override
  String get hapticFeedback => 'الاهتزاز اللمسي';

  @override
  String get hapticFeedbackBody => 'نقرة خفيفة عند الوصول إلى آية جديدة';

  @override
  String get layoutTitle => 'طريقة العرض';

  @override
  String get layoutVerses => 'الآيات';

  @override
  String get layoutMushaf => 'المصحف';

  @override
  String get layoutMinimal => 'مبسّط';

  @override
  String get layoutMushafNote =>
      'نص عربي متصل مقسّم حسب صفحات مصحف المدينة. تتبع الأسطر عرض شاشتك، فليس نسخة مطابقة للمصحف المطبوع.';

  @override
  String get tajweedLegend => 'ألوان التجويد';

  @override
  String get tajweedColours => 'تلوين أحكام التجويد';

  @override
  String get tajweedColoursBody => 'تلوين الحروف حسب حكم التجويد';

  @override
  String get tajweedUthmaniOnly => 'متاح مع الرسم العثماني فقط';

  @override
  String get tajweedDisclaimer =>
      'ألوان التجويد مأخوذة من تعليقات محسوبة آليًا لرواية حفص، وهي وسيلة مساعدة قد تحتوي على أخطاء؛ تعلّم التجويد على يد معلّم مؤهل.';

  @override
  String get downloadedRecitations => 'التلاوات المنزّلة';

  @override
  String storageUsed(String size) {
    return '$size م.ب على هذا الجهاز';
  }

  @override
  String get deleteDownloadsTitle => 'حذف جميع التلاوات المنزّلة؟';

  @override
  String get prayerFajr => 'الفجر';

  @override
  String get prayerSunrise => 'الشروق';

  @override
  String get prayerDhuhr => 'الظهر';

  @override
  String get prayerAsr => 'العصر';

  @override
  String get prayerMaghrib => 'المغرب';

  @override
  String get prayerIsha => 'العشاء';

  @override
  String get methodMwl => 'رابطة العالم الإسلامي';

  @override
  String get methodKarachi => 'جامعة العلوم الإسلامية، كراتشي';

  @override
  String get methodUmmAlQura => 'جامعة أم القرى، مكة المكرمة';

  @override
  String get methodEgyptian => 'الهيئة المصرية العامة للمساحة';

  @override
  String get methodIsna => 'الجمعية الإسلامية لأمريكا الشمالية';

  @override
  String get methodDubai => 'دبي';

  @override
  String get methodQatar => 'قطر';

  @override
  String get methodKuwait => 'الكويت';

  @override
  String get methodMoonsighting => 'لجنة رؤية الهلال العالمية';

  @override
  String get methodSingapore => 'سنغافورة';

  @override
  String get methodTurkey => 'رئاسة الشؤون الدينية (تركيا)';

  @override
  String get methodTehran => 'معهد الجيوفيزياء، طهران';

  @override
  String get prayerSettings => 'إعدادات مواقيت الصلاة';

  @override
  String get prayerLocation => 'الموقع';

  @override
  String get prayerSetupTitle => 'إعداد مواقيت الصلاة';

  @override
  String get prayerSetupBody =>
      'تُحسب مواقيت الصلاة من موقعك وطريقة الحساب التي تختارها، ولا يُفترض شيء؛ تظهر المواقيت بعد تحديدهما.';

  @override
  String get prayerSetupShort => 'اختر موقعك لعرض مواقيت اليوم.';

  @override
  String get useCurrentLocation => 'استخدام موقعي الحالي';

  @override
  String get chooseCity => 'اختيار مدينة';

  @override
  String get searchCity => 'ابحث عن مدينة';

  @override
  String get citySourceNote =>
      'قائمة المدن: GeoNames (CC BY 4.0). تعمل دون اتصال.';

  @override
  String get change => 'تغيير';

  @override
  String get chooseCalculationMethod => 'اختر طريقة الحساب';

  @override
  String get chooseMethodHint =>
      'اختر الطريقة المعتمدة لدى مسجدك أو الجهة المحلية.';

  @override
  String get noLocationYet => 'لم يُحدَّد موقع';

  @override
  String get calculationMethod => 'طريقة الحساب';

  @override
  String get commonHere => 'شائعة هنا';

  @override
  String calculatedWith(String method) {
    return 'محسوبة بطريقة $method';
  }

  @override
  String timesInZone(String zone) {
    return 'بتوقيت $zone';
  }

  @override
  String get asrTitle => 'حساب العصر';

  @override
  String get asrStandard => 'الجمهور (الشافعي، المالكي، الحنبلي)';

  @override
  String get asrHanafi => 'الحنفي';

  @override
  String get highLatitudeTitle => 'قاعدة خطوط العرض العليا';

  @override
  String get highLatitudeBody =>
      'تُستخدم حيث يستمر الشفق طوال الليل (أقصى الشمال أو الجنوب) لضبط الفجر والعشاء.';

  @override
  String get highLatMiddle => 'منتصف الليل';

  @override
  String get highLatSeventh => 'سُبع الليل';

  @override
  String get highLatAngle => 'زاوية الشفق';

  @override
  String get adjustmentsTitle => 'تعديل المواقيت';

  @override
  String get adjustmentsBody => 'أضف دقائق أو أنقصها لتطابق جدول مسجدك.';

  @override
  String get minutesShort => 'د';

  @override
  String get daysShort => 'ي';

  @override
  String get decrease => 'إنقاص';

  @override
  String get increase => 'زيادة';

  @override
  String get hijriDateTitle => 'التاريخ الهجري';

  @override
  String get hijriAdjustment => 'تعديل التاريخ الهجري';

  @override
  String get hijriNote =>
      'مبني على تقويم أم القرى. عدّل يومًا إن كان مجتمعك يتبع الرؤية المحلية.';

  @override
  String get prayerNotifications => 'تنبيهات الصلاة';

  @override
  String get notificationSound => 'الصوت';

  @override
  String get notificationSoundBody => 'تشغيل صوت التنبيه (الإيقاف = صامت)';

  @override
  String get remindBefore => 'التنبيه';

  @override
  String get atPrayerTime => 'عند وقت الصلاة';

  @override
  String minutesBefore(int minutes) {
    return 'قبل $minutes دقيقة';
  }

  @override
  String alertOnFor(String prayer) {
    return 'تنبيه $prayer مفعّل';
  }

  @override
  String alertOffFor(String prayer) {
    return 'تنبيه $prayer متوقف';
  }

  @override
  String get prayerAlertsOff => 'متوقفة';

  @override
  String get notificationPermissionDenied =>
      'التنبيهات معطّلة للتطبيق في إعدادات النظام.';

  @override
  String get prayerAccuracyNote =>
      'قد تختلف المواقيت المحسوبة بدقائق عن جداول المساجد؛ استخدم «تعديل المواقيت» للمطابقة.';

  @override
  String get nextPrayer => 'الصلاة القادمة';

  @override
  String get remaining => 'المتبقي';

  @override
  String inDuration(String time) {
    return 'بعد $time';
  }

  @override
  String get monthlyTimetable => 'الجدول الشهري';

  @override
  String get previousMonth => 'الشهر السابق';

  @override
  String get nextMonth => 'الشهر التالي';

  @override
  String get dateColumn => 'التاريخ';

  @override
  String get locationServicesOff => 'خدمات الموقع متوقفة.';

  @override
  String get locationDenied =>
      'لم يُمنح إذن الموقع. يمكنك اختيار مدينة بدلًا من ذلك.';

  @override
  String get locationDeniedForever =>
      'الوصول إلى الموقع محظور. اسمح به من الإعدادات أو اختر مدينة.';

  @override
  String get locationUnavailable =>
      'تعذر تحديد موقعك. حاول مجددًا في الخارج أو اختر مدينة.';

  @override
  String get openSettings => 'الإعدادات';

  @override
  String get qiblaFinder => 'محدد القبلة';

  @override
  String get qiblaNeedsLocation =>
      'يُحسب اتجاه القبلة من موقعك. اسمح بالموقع أو اختر مدينة.';

  @override
  String qiblaBearing(String degrees) {
    return 'القبلة $degrees° من الشمال الحقيقي';
  }

  @override
  String distanceToMakkah(int km) {
    return '$km كم إلى مكة';
  }

  @override
  String get facingQibla => 'أنت تتجه نحو القبلة';

  @override
  String turnRight(int degrees) {
    return 'استدر يمينًا $degrees°';
  }

  @override
  String turnLeft(int degrees) {
    return 'استدر يسارًا $degrees°';
  }

  @override
  String get compassStarting => 'جارٍ تشغيل البوصلة…';

  @override
  String get compassNoTrueNorth =>
      'لا تستطيع البوصلة تحديد الشمال الحقيقي بعد. اسمح بالموقع ثم عايرها.';

  @override
  String noCompassSensor(String degrees) {
    return 'لا يحتوي هذا الجهاز على مستشعر بوصلة. القبلة $degrees° باتجاه عقارب الساعة من الشمال الحقيقي؛ استخدم بوصلة أو معلمًا معروفًا.';
  }

  @override
  String get compassLowAccuracy => 'دقة البوصلة منخفضة.';

  @override
  String get calibrate => 'معايرة';

  @override
  String get calibrateCompass => 'معايرة البوصلة';

  @override
  String get calibrationSteps =>
      'أمسك الهاتف وحرّكه على شكل رقم ثمانية عدة مرات مع إمالته. ابتعد عن المعادن والمغناطيس ومكبرات الصوت والأغطية المغناطيسية.';

  @override
  String get qiblaTips =>
      'أمسك الهاتف أفقيًا. الاتجاه محسوب بالدائرة العظمى نحو الكعبة (21.4225° ش، 39.8262° ق) ويعمل دون اتصال.';

  @override
  String get north => 'ش';

  @override
  String get east => 'ق';

  @override
  String get south => 'ج';

  @override
  String get west => 'غ';

  @override
  String get remindersTitle => 'التذكيرات';

  @override
  String get newReminder => 'تذكير جديد';

  @override
  String get editReminder => 'تعديل التذكير';

  @override
  String get remindersEmpty => 'أضف تذكيرات لقراءة القرآن أو الدعاء أو الحفظ.';

  @override
  String get reminderQuran => 'قراءة القرآن';

  @override
  String get reminderDua => 'الدعاء اليومي';

  @override
  String get reminderMemorization => 'الحفظ';

  @override
  String get reminderVerse => 'آية';

  @override
  String get reminderCustom => 'مخصص';

  @override
  String get reminderTitleLabel => 'العنوان';

  @override
  String get reminderMessageLabel => 'الرسالة (اختياري)';

  @override
  String get timeLabel => 'الوقت';

  @override
  String get dateLabel => 'التاريخ';

  @override
  String get repeatLabel => 'التكرار';

  @override
  String get everyDay => 'كل يوم';

  @override
  String get someDays => 'أيام محددة';

  @override
  String get once => 'مرة واحدة';

  @override
  String get remindMeToRead => 'ذكّرني بقراءتها';

  @override
  String readVerseReminder(String reference) {
    return 'اقرأ $reference';
  }

  @override
  String snoozeMinutes(int minutes) {
    return 'غفوة $minutes دقائق';
  }

  @override
  String notificationPrayerTitle(String prayer) {
    return 'حان وقت $prayer';
  }

  @override
  String notificationPrayerBody(String prayer, String place) {
    return 'دخل وقت $prayer في $place';
  }

  @override
  String notificationPrayerSoon(String prayer, int minutes) {
    return 'يدخل وقت $prayer بعد $minutes دقيقة';
  }

  @override
  String get newDua => 'دعاء جديد';

  @override
  String get editDua => 'تعديل الدعاء';

  @override
  String get duaDiaryIntro =>
      'مساحتك الخاصة لأدعيتك الشخصية. يبقى كل شيء على هذا الجهاز.';

  @override
  String duaCounts(int total, int answered) {
    return '$total دعاء · $answered مستجاب';
  }

  @override
  String get searchDuas => 'ابحث في أدعيتك';

  @override
  String get duaEmpty => 'اكتب دعاءك الأول.';

  @override
  String get noMatches => 'لا توجد نتائج مطابقة.';

  @override
  String get duaTitleLabel => 'العنوان';

  @override
  String get duaTextLabel => 'دعاؤك';

  @override
  String get duaTextHint => 'اكتبه بأي لغة';

  @override
  String get categoryLabel => 'الفئة';

  @override
  String get duaCatFamily => 'العائلة';

  @override
  String get duaCatHealth => 'الصحة';

  @override
  String get duaCatKnowledge => 'العلم';

  @override
  String get duaCatWork => 'العمل';

  @override
  String get duaCatProtection => 'الحفظ';

  @override
  String get duaCatGratitude => 'الشكر';

  @override
  String get duaCatPersonal => 'شخصي';

  @override
  String get markImportant => 'مهم';

  @override
  String get markAnswered => 'مُجاب';

  @override
  String get answered => 'مُجاب';

  @override
  String get unanswered => 'بلا إجابة';

  @override
  String get privateNotesLabel => 'ملاحظات خاصة';

  @override
  String get storedOnDevice => 'محفوظ على هذا الجهاز فقط.';

  @override
  String get deleteDuaTitle => 'حذف هذا الدعاء؟';

  @override
  String get deleteEntryTitle => 'حذف هذا الإدخال؟';

  @override
  String get cannotUndo => 'لا يمكن التراجع عن ذلك.';

  @override
  String get itemMissing => 'هذا العنصر لم يعد موجودًا.';

  @override
  String get filterAll => 'الكل';

  @override
  String get filterActive => 'قيد الدعاء';

  @override
  String get filterAnswered => 'المستجابة';

  @override
  String get filterImportant => 'المهمة';

  @override
  String get filterQuestions => 'الأسئلة';

  @override
  String get filterUnanswered => 'بلا إجابة';

  @override
  String get filterNotes => 'الملاحظات';

  @override
  String get notesTitle => 'الأسئلة والملاحظات';

  @override
  String get notesDisclaimer =>
      'دوّن أسئلتك وما تتعلمه. لا يُنشئ التطبيق إجابات شرعية؛ اكتب الإجابات التي تلقيتها من أهل العلم مع ذكر المرجع.';

  @override
  String get searchNotes => 'ابحث في الأسئلة والملاحظات';

  @override
  String get notesEmpty => 'أضف سؤالًا تطرحه على عالم أو ملاحظة من درس.';

  @override
  String get newEntry => 'جديد';

  @override
  String get editEntry => 'تعديل';

  @override
  String get kindQuestion => 'سؤال';

  @override
  String get kindNote => 'ملاحظة';

  @override
  String get questionLabel => 'سؤالك';

  @override
  String get questionDetailsLabel => 'التفاصيل (اختياري)';

  @override
  String get titleLabel => 'العنوان';

  @override
  String get noteBodyLabel => 'الملاحظة';

  @override
  String get referencesLabel => 'المراجع';

  @override
  String get referencesHint => 'مثل: السورة، الآية، رقم الحديث، الكتاب، العالم';

  @override
  String get answerLabel => 'الإجابة التي تلقيتها';

  @override
  String get answerHint => 'من أجاب، ودليله';

  @override
  String get noteCatSalah => 'الصلاة';

  @override
  String get noteCatQuran => 'فهم القرآن';

  @override
  String get noteCatHadith => 'توضيح الحديث';

  @override
  String get noteCatHistory => 'التاريخ الإسلامي';

  @override
  String get noteCatDaily => 'تعلّم يومي';

  @override
  String get noteCatOther => 'أخرى';

  @override
  String get privacyLockTitle => 'قفل دفتر الدعاء والملاحظات';

  @override
  String get privacyLockBody => 'يتطلب Face ID أو البصمة أو رمز الجهاز';

  @override
  String get privacyLockUnavailable =>
      'فعّل قفل الشاشة على هذا الجهاز لاستخدام هذه الميزة.';

  @override
  String get privateSpaceLocked => 'دفتر الدعاء والملاحظات مقفلة.';

  @override
  String get unlock => 'فتح';

  @override
  String get unlockReason => 'افتح دفتر الدعاء والملاحظات الخاصة';

  @override
  String get sourcePrayerData => 'المواقيت والتقويم والأماكن';

  @override
  String get addNote => 'إضافة ملاحظة';

  @override
  String get editNote => 'تعديل الملاحظة';

  @override
  String get removeBookmark => 'إزالة العلامة';

  @override
  String get moreActions => 'المزيد';

  @override
  String get share => 'مشاركة';

  @override
  String get copyText => 'نسخ النص';

  @override
  String get openInReader => 'فتح في المصحف';

  @override
  String get listenFromStart => 'الاستماع من البداية';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageTamil => 'التاميلية';

  @override
  String get arabicTextSize => 'حجم النص العربي';

  @override
  String get translatorNotNamed => 'لم يُذكر اسم المترجم في المصدر';

  @override
  String matchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      one: 'نتيجة واحدة',
    );
    return '$_temp0';
  }

  @override
  String topMatches(int count) {
    return 'أفضل $count نتيجة';
  }

  @override
  String get dailyHadith => 'حديث اليوم';

  @override
  String get hadithPreparing =>
      'جارٍ تجهيز مجموعات الحديث. يحدث هذا مرة واحدة.';

  @override
  String get hadithSearchHint => 'ابحث في الحديث أو برقم (مثل البخاري 1)';

  @override
  String get hadithSearchTips =>
      'ابحث بكلمات عربية أو إنجليزية أو تاميلية، أو برقم مثل \"البخاري 1\" أو \"مسلم 8a\".';

  @override
  String hadithCollectionStats(int hadiths, int books) {
    return '$hadiths حديثًا · $books كتابًا';
  }

  @override
  String hadithTranslatorLine(String name) {
    return 'الترجمة الإنجليزية: $name';
  }

  @override
  String hadithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حديثًا',
      one: 'حديث واحد',
    );
    return '$_temp0';
  }

  @override
  String get hadithSaved => 'الأحاديث المحفوظة';

  @override
  String hadithSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count محفوظة',
      one: 'محفوظ واحد',
      zero: 'تظهر هنا العلامات والملاحظات',
    );
    return '$_temp0';
  }

  @override
  String get hadithSavedEmpty =>
      'ضع علامة على حديث أو أضف إليه ملاحظة ليظهر هنا.';

  @override
  String hadithSourceSummary(String source) {
    return 'النصوص من $source. افتح القائمة على أي حديث لعرض مرجعه الكامل ومترجميه.';
  }

  @override
  String get hadithIntroduction => 'المقدمة';

  @override
  String hadithEditionNumber(String number) {
    return 'رقم الطبعة $number';
  }

  @override
  String hadithInBook(int book, int hadith) {
    return 'الكتاب $book، الحديث $hadith';
  }

  @override
  String get hadithNoBookReference => 'لا يذكر المصدر موضعه في الكتاب';

  @override
  String get hadithArabicMissing =>
      'لا يوجد نص عربي لهذا المدخل في الطبعة المصدر.';

  @override
  String get hadithTranslationMissing =>
      'غير متوفرة لهذا الحديث في الطبعة المصدر.';

  @override
  String hadithTranslationLabel(String language, String translator) {
    return 'الترجمة $language · $translator';
  }

  @override
  String get hadithDisplayOptions => 'العرض';

  @override
  String get hadithReferenceInfo => 'معلومات المرجع';

  @override
  String get hadithNoteTitle => 'ملاحظتك';

  @override
  String get hadithNoteHint => 'خاصة بهذا الجهاز';

  @override
  String get hadithCollection => 'المجموعة';

  @override
  String get hadithReference => 'المرجع';

  @override
  String get hadithNumbering => 'الترقيم';

  @override
  String get hadithNumberingAbdulBaqi =>
      'محمد فؤاد عبد الباقي (الروايات تحت رقم واحد تُميَّز بالأحرف a، b، c…)';

  @override
  String get hadithBook => 'الكتاب';

  @override
  String get hadithInBookLabel => 'الموضع في الكتاب';

  @override
  String get hadithEditionNumberLabel => 'رقم الطبعة';

  @override
  String get hadithTranslators => 'الترجمات';

  @override
  String get hadithSource => 'المصدر';

  @override
  String hadithSourceCommit(String commit) {
    return 'الإصدار $commit';
  }

  @override
  String get hadithSourceNote =>
      'تُعرض النصوص كما هي في الطبعة المصدر. وما نقص في المصدر (ترجمة تاميلية أو مرجع) يُعرض ناقصًا ولا يُكمَّل أبدًا.';

  @override
  String hadithShareTranslation(String names) {
    return 'الترجمة – $names';
  }

  @override
  String hadithShareSource(String source) {
    return 'المصدر: $source · من تطبيق هداية';
  }

  @override
  String get contentPendingReview =>
      'أُعدّت هذه الدروس لتطبيق هداية وهي بانتظار مراجعة معلم مؤهل. نص القرآن والأمثلة مأخوذة من بيانات القرآن الموثقة في التطبيق.';

  @override
  String get levelBeginner => 'مبتدئ';

  @override
  String get levelIntermediate => 'متوسط';

  @override
  String get levelAdvanced => 'متقدم';

  @override
  String get learningProgressTitle => 'تقدم التعلم';

  @override
  String learnedToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عناصر اليوم',
      one: 'عنصر واحد اليوم',
      zero: 'لم تدرس شيئًا اليوم بعد',
    );
    return '$_temp0';
  }

  @override
  String learningStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'سلسلة $days أيام',
      one: 'سلسلة يوم واحد',
      zero: 'لا توجد سلسلة بعد',
    );
    return '$_temp0';
  }

  @override
  String learnedTotal(int count) {
    return '$count مُتقَن';
  }

  @override
  String progressOf(int done, int total) {
    return '$done من $total';
  }

  @override
  String lessonsProgress(int done, int total) {
    return 'دُرس $done من $total درسًا';
  }

  @override
  String get markStudied => 'تحديد كمدروس';

  @override
  String get markedStudied => 'مدروس';

  @override
  String get markLearned => 'تحديد كمُتقَن';

  @override
  String get markedLearned => 'مُتقَن';

  @override
  String get markRead => 'قرأت هذا';

  @override
  String get markedRead => 'مقروء';

  @override
  String get notTriedYet => 'لم تُجرَّب بعد';

  @override
  String bestScore(int percent) {
    return 'الأفضل $percent٪';
  }

  @override
  String quizScore(int correct, int total) {
    return '$correct / $total صحيحة';
  }

  @override
  String questionOf(int n, int total) {
    return 'السؤال $n من $total';
  }

  @override
  String get answerCorrect => 'صحيح.';

  @override
  String answerWrong(String answer) {
    return 'ليس تمامًا – الإجابة: $answer.';
  }

  @override
  String get nextQuestion => 'التالي';

  @override
  String get seeScore => 'عرض النتيجة';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get quizUnavailable => 'لا توجد أسئلة لهذا التمرين.';

  @override
  String get exampleVerse => 'مثال';

  @override
  String get quranExamples => 'أمثلة من القرآن';

  @override
  String get quranExamplesNote =>
      'تُظهر الحروف الملونة موضع الحكم، من تعليقات cpfair/quran-tajweed على نص تنزيل. اضغط تشغيل لسماع الآية.';

  @override
  String get practiceThisRule => 'تدرّب على هذا الحكم';

  @override
  String get practiceAllRules => 'تدرّب على جميع الأحكام';

  @override
  String get tajweedPractice => 'تدريب التجويد';

  @override
  String get whichRuleApplies => 'ما الحكم الذي ينطبق على الحروف المظللة؟';

  @override
  String get coachAlphabet => 'الحروف العربية';

  @override
  String get coachHarakat => 'الحركات';

  @override
  String get coachJoining => 'وصل الحروف';

  @override
  String get coachReading => 'تمارين القراءة';

  @override
  String get coachVocabulary => 'مفردات القرآن';

  @override
  String get quizLetters => 'اختبار الحروف';

  @override
  String get quizHarakat => 'اختبار الحركات';

  @override
  String get quizVocabulary => 'اختبار المفردات';

  @override
  String get quizWhichLetter => 'ما هذا الحرف؟';

  @override
  String get quizHowRead => 'كيف يُقرأ هذا؟';

  @override
  String get quizWordMeaning => 'ما معنى هذه الكلمة؟';

  @override
  String get coachAudioNote =>
      'النطق تلاوة حقيقية: تسجيلات Quran.com كلمةً كلمة لكل كلمة ومثال حرف ومثال حركة، وتلاوة الآيات كاملة. تُحمَّل الكلمة أول مرة تستمع إليها ثم تعمل دون اتصال. تُعلَّم الحروف من خلال كلمات قرآنية لا تسجيلات حروف منفصلة.';

  @override
  String letterSound(String sound) {
    return 'الصوت: $sound';
  }

  @override
  String letterMakhraj(String place) {
    return 'المخرج: $place';
  }

  @override
  String get makhrajJawf => 'الجوف';

  @override
  String get makhrajThroat => 'الحلق';

  @override
  String get makhrajTongue => 'اللسان';

  @override
  String get makhrajLips => 'الشفتان';

  @override
  String get letterForms => 'الأشكال';

  @override
  String get formIsolated => 'منفصل';

  @override
  String get formInitial => 'أول';

  @override
  String get formMedial => 'وسط';

  @override
  String get formFinal => 'آخر';

  @override
  String get letterNonConnector =>
      'هذا الحرف لا يتصل بما بعده، فيأتي الحرف التالي بشكله الأول.';

  @override
  String get withHarakat => 'مع الحركات';

  @override
  String hearLetterName(String verse) {
    return 'استمع إلى اسمه متلوًّا ($verse)';
  }

  @override
  String get joiningIntro =>
      'تتصل معظم الحروف بما قبلها وما بعدها ويتغير شكلها: شكل أول ووسط وآخر، إضافة إلى الشكل المنفصل.';

  @override
  String get joiningNonConnectors => 'ستة حروف تتصل بما قبلها فقط:';

  @override
  String get joiningExercise => 'صِل الحروف – كلمات من القرآن';

  @override
  String get showJoined => 'أظهر الكلمة';

  @override
  String wordOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مرة في القرآن كلمةً مستقلة',
      one: 'مرة واحدة في القرآن كلمةً مستقلة',
    );
    return '$_temp0';
  }

  @override
  String get readingIntro =>
      'اقرأ كل آية بنفسك أولًا، ثم استمع إلى التلاوة لتتحقق من قراءتك.';

  @override
  String get readingSteps =>
      'اقرأ ببطء، ثم اضغط تشغيل على كل آية لتقارن بقراءة القارئ.';

  @override
  String get showMeaning => 'إظهار المعنى';

  @override
  String get vocabularyIntro =>
      'كلمات شائعة في القرآن. العدد والآية المثال مأخوذان من نص القرآن؛ اضغط الكلمة لتراها في آيتها.';

  @override
  String get bayanTopics => 'الموضوعات';

  @override
  String get bayanSaved => 'المحفوظ لاحقًا والعلامات';

  @override
  String get bayanLectures => 'المحاضرات';

  @override
  String get bayanSearchHint => 'ابحث في الموضوعات والمحاضرات';

  @override
  String get bayanAddLecture => 'إضافة محاضرة';

  @override
  String get bayanProviderNote =>
      'لا يتضمن تطبيق هداية محاضرات ولا يولّدها. أضف دروس العلماء الذين تثق بهم، ويمكن ربط محاضرات من مزوّدين تعليميين موثوقين في تحديث لاحق.';

  @override
  String get bayanSaveTopic => 'حفظ الموضوع';

  @override
  String get bayanUnsaveTopic => 'إزالة الموضوع المحفوظ';

  @override
  String get bayanNoLectures => 'لا توجد محاضرات محفوظة لهذا الموضوع بعد.';

  @override
  String get bayanReadingMaterials => 'قراءة من القرآن';

  @override
  String get bayanRelatedHadith => 'أحاديث ذات صلة';

  @override
  String get bayanAudio => 'صوت';

  @override
  String get bayanVideo => 'فيديو';

  @override
  String get bayanReading => 'قراءة';

  @override
  String get bayanOpen => 'فتح';

  @override
  String get bayanCannotOpen => 'تعذّر فتح هذا الرابط.';

  @override
  String get bayanPlaybackError => 'تعذّر التشغيل';

  @override
  String get bayanSpeaker => 'المتحدث (اختياري)';

  @override
  String get bayanLink => 'الرابط (اختياري)';

  @override
  String get bayanLinkInvalid => 'أدخل رابطًا يبدأ بـ https://';

  @override
  String get bayanTopic => 'الموضوع';

  @override
  String get bayanNotes => 'ملاحظات (اختياري)';

  @override
  String get bayanSaveForLater => 'حفظ لوقت لاحق';

  @override
  String get bayanVerifyNote =>
      'أضف محاضرات من علماء مؤهلين موثوقين. تبقى مكتبتك على هذا الجهاز.';

  @override
  String get sourceHadith => 'الحديث';

  @override
  String get sourceLearning => 'محتوى التعلم';

  @override
  String get bayanPlay => 'تشغيل المحاضرة';

  @override
  String get dailyInspiration => 'إلهام اليوم';

  @override
  String get dailyVerse => 'آية';

  @override
  String get dailyDua => 'دعاء';

  @override
  String get todayProgress => 'اليوم';

  @override
  String get statVersesToday => 'آيات مقروءة';

  @override
  String get statMinutesToday => 'دقائق قراءة';

  @override
  String get statReadingStreak => 'أيام متتالية';

  @override
  String get pronounce => 'استمع إلى النطق';

  @override
  String get pronunciationOffline =>
      'اتصل بالإنترنت أول مرة تستمع فيها إلى كلمة؛ بعدها تعمل دون اتصال.';

  @override
  String wordFromVerse(String verse) {
    return 'كلمة متلوّة من $verse';
  }

  @override
  String hearWord(String word) {
    return 'استمع إلى $word';
  }

  @override
  String get hearInWord => 'استمع إليه في كلمة قرآنية';

  @override
  String get wordByWord => 'كلمة كلمة';

  @override
  String get wordByWordHint => 'اضغط على كلمة لتسمعها وحدها';

  @override
  String get sourceWordAudio => 'التلاوة كلمة كلمة';

  @override
  String get guideOff => 'إيقاف';

  @override
  String get guideTamil => 'بالحروف التاميلية';

  @override
  String get guideTanglish => 'بالحروف الإنجليزية';

  @override
  String get guideBoth => 'التاميلية والإنجليزية';

  @override
  String get pronunciationGuideTitle => 'دليل النطق';

  @override
  String pronunciationGuideExample(String example) {
    return 'مثال: $example';
  }

  @override
  String get pronunciationGuideBody =>
      'يظهر تحت الحروف والكلمات والآيات العربية ليساعدك على قراءتها. يتبع النقل الحرفي لكلمات Quran.com. لا تستطيع الحروف التاميلية والإنجليزية تمثيل كل الأصوات العربية بدقة، فاقرأ دائمًا من النص العربي واستمع إلى التلاوة.';

  @override
  String sayLetterName(String name) {
    return 'انطق \"$name\"';
  }

  @override
  String get noArabicVoice =>
      'لا يوجد صوت عربي على هذا الجهاز. أضِفه من إعدادات تحويل النص إلى كلام في هاتفك.';

  @override
  String get deviceVoiceNote =>
      'يُنطق اسم الحرف بصوت هاتفك. للنطق الدقيق استمع إلى الكلمة المتلوّة أدناه وراجع معلمًا.';

  @override
  String get enableCompass => 'تفعيل البوصلة';
}
