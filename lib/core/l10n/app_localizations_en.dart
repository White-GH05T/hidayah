// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Hidayah';

  @override
  String get welcomeGreeting => 'Assalamu Alaikum';

  @override
  String get welcomeBody =>
      'Before you begin, let us start where the revelation began.';

  @override
  String get welcomeBegin => 'Begin';

  @override
  String get alAlaqIntro => 'The first verses revealed to the Prophet ﷺ';

  @override
  String verseNumber(int number) {
    return 'Verse $number';
  }

  @override
  String playVerse(int number) {
    return 'Listen to verse $number';
  }

  @override
  String get listen => 'Listen to the recitation';

  @override
  String get pause => 'Pause';

  @override
  String recitationBy(String name) {
    return 'Recited by $name';
  }

  @override
  String get continueLabel => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get skip => 'Skip';

  @override
  String get duaHeading => 'A dua for knowledge';

  @override
  String get duaTransliterationLabel => 'Transliteration';

  @override
  String duaFromVerse(String reference) {
    return 'From Surah Ṭā-Hā · $reference';
  }

  @override
  String get showFullVerse => 'Show the full verse';

  @override
  String get hideFullVerse => 'Hide the full verse';

  @override
  String get beginJourney => 'Begin Your Quran Journey';

  @override
  String get translationNotice =>
      'Translations convey the meaning; they are not the Quran itself.';

  @override
  String get audioError => 'The recitation could not be played.';

  @override
  String get loadError => 'The content could not be loaded.';

  @override
  String get retry => 'Try again';

  @override
  String get homeGreeting => 'Assalamu Alaikum';

  @override
  String get homeSubtitle => 'Welcome to Hidayah';

  @override
  String get quickAccess => 'Quick access';

  @override
  String get moduleQuran => 'Quran';

  @override
  String get modulePrayerTimes => 'Prayer Times';

  @override
  String get moduleQibla => 'Qibla';

  @override
  String get moduleDuaDiary => 'Dua Diary';

  @override
  String get moduleTajweed => 'Tajweed';

  @override
  String get moduleArabicCoach => 'Arabic Coach';

  @override
  String get moduleHadith => 'Hadith';

  @override
  String get moduleBayan => 'Bayan';

  @override
  String get moduleNotes => 'Notes';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String moduleComingSoon(String module) {
    return '$module is coming soon, in shā’ Allāh.';
  }

  @override
  String get revisitIntroTitle => 'The first revelation';

  @override
  String get revisitIntroBody =>
      'Revisit Surah Al-ʿAlaq 1–5 and the dua for knowledge.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get appearanceTitle => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get languageTitle => 'App language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get introductionTitle => 'Introduction';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutMission =>
      'A peaceful companion for reading, learning and memorising the Quran.';

  @override
  String get sourcesTitle => 'Sources & attribution';

  @override
  String get sourceQuranText => 'Quran Arabic text';

  @override
  String get sourceTranslations => 'Translations';

  @override
  String get sourceRecitation => 'Recitation';

  @override
  String get sourceFonts => 'Fonts';

  @override
  String version(String version) {
    return 'Version $version';
  }

  @override
  String get addBookmark => 'Add bookmark';

  @override
  String get editBookmark => 'Edit bookmark';

  @override
  String get addToAnotherCollection => 'Add to another collection';

  @override
  String get bookmarked => 'Bookmarked';

  @override
  String get bookmarksTitle => 'Bookmarks';

  @override
  String bookmarksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bookmarks',
      one: '1 bookmark',
      zero: 'No bookmarks',
    );
    return '$_temp0';
  }

  @override
  String get bookmarkRange => 'Verses';

  @override
  String get throughVerse => 'Through verse';

  @override
  String get fewerVerses => 'Fewer verses';

  @override
  String get moreVerses => 'More verses';

  @override
  String get collectionLabel => 'Collection';

  @override
  String get collectionsTab => 'Collections';

  @override
  String get historyTab => 'History';

  @override
  String get newCollection => 'New collection';

  @override
  String get renameCollection => 'Rename';

  @override
  String get collectionName => 'Collection name';

  @override
  String get collectionDailyReading => 'Daily Reading';

  @override
  String get collectionMemorization => 'Memorization';

  @override
  String get collectionImportantVerses => 'Important Verses';

  @override
  String get collectionFamilyReading => 'Family Reading';

  @override
  String get collectionStudyNotes => 'Study Notes';

  @override
  String get collectionEmpty =>
      'No bookmarks here yet. Tap any verse in the reader to bookmark it.';

  @override
  String get collectionMissing => 'This collection no longer exists.';

  @override
  String deleteCollectionTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String deleteCollectionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Its $count bookmarks will also be deleted.',
      one: 'Its 1 bookmark will also be deleted.',
      zero: 'This collection is empty.',
    );
    return '$_temp0';
  }

  @override
  String get colorLabel => 'Colour';

  @override
  String get useCollectionColor => 'Use collection colour';

  @override
  String get personalNote => 'Personal note';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get remove => 'Remove';

  @override
  String get clear => 'Clear';

  @override
  String get clearAll => 'Clear all';

  @override
  String get more => 'More';

  @override
  String get clearHistoryTitle => 'Clear reading history';

  @override
  String get historyEmpty => 'Your reading history will appear here.';

  @override
  String get continueReading => 'Continue reading';

  @override
  String get resume => 'Resume';

  @override
  String verseOf(int ayah, int total) {
    return 'Verse $ayah of $total';
  }

  @override
  String verseShort(int ayah) {
    return 'v. $ayah';
  }

  @override
  String quranProgress(String percent) {
    return '$percent% of the Quran';
  }

  @override
  String get startReadingTitle => 'Begin reading the Quran';

  @override
  String get startReadingBody =>
      'Open the surah index to choose where to start.';

  @override
  String get copyVerse => 'Copy verse';

  @override
  String get copied => 'Copied';

  @override
  String arabicTextSource(String source) {
    return 'Arabic text: $source';
  }

  @override
  String get footnotes => 'Footnotes';

  @override
  String get goTo => 'Go to';

  @override
  String get goToVerse => 'Go to verse';

  @override
  String goToPage(int total) {
    return 'Go to page (1–$total)';
  }

  @override
  String verseRange(int total) {
    return 'Verse number (1–$total)';
  }

  @override
  String juzNumber(int number) {
    return 'Juz $number';
  }

  @override
  String hizbQuarter(int hizb, int quarter) {
    return 'Hizb $hizb · $quarter/4';
  }

  @override
  String pageNumber(int number) {
    return 'Page $number';
  }

  @override
  String rukuNumber(int number) {
    return 'Ruku $number';
  }

  @override
  String get rukusTitle => 'Rukus';

  @override
  String manzilNumber(int number) {
    return 'Manzil $number';
  }

  @override
  String get sajdah => 'Sajdah';

  @override
  String get meccan => 'Meccan';

  @override
  String get medinan => 'Medinan';

  @override
  String versesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String rukusCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rukus',
      one: '1 ruku',
    );
    return '$_temp0';
  }

  @override
  String get previousSurah => 'Previous surah';

  @override
  String get nextSurah => 'Next surah';

  @override
  String get surahIndex => 'Surah index';

  @override
  String get tabSurah => 'Surah';

  @override
  String get tabJuz => 'Juz';

  @override
  String get tabPage => 'Page';

  @override
  String get tabManzil => 'Manzil';

  @override
  String get search => 'Search';

  @override
  String get searchHint => 'Surah, 2:255, Arabic, English or Tamil';

  @override
  String get searchTips =>
      'Search surah names, references like 2:255, juz or page numbers, or words in Arabic (with or without harakat), English or Tamil.';

  @override
  String get recentSearches => 'Recent searches';

  @override
  String noResults(String query) {
    return 'No results for “$query”.';
  }

  @override
  String matchingVerses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matching verses',
      one: '1 matching verse',
    );
    return '$_temp0';
  }

  @override
  String get readingSettingsTitle => 'Reading settings';

  @override
  String get readingSettingsSubtitle =>
      'Arabic style, translations, text size and spacing';

  @override
  String get arabicStyleTitle => 'Arabic script & font';

  @override
  String get styleUthmaniAmiri => 'Uthmani · Amiri Quran';

  @override
  String get styleUthmaniScheherazade => 'Uthmani · Scheherazade';

  @override
  String get styleNaskh => 'Naskh · Simple script';

  @override
  String get styleUthmaniDescription => 'Madani mushaf (Uthmani) orthography';

  @override
  String get styleNaskhDescription =>
      'Simplified (imlāʾī) spelling in a Naskh font';

  @override
  String get translationTitle => 'Translation';

  @override
  String get modeArabicOnly => 'Arabic';

  @override
  String get modeAll => 'All';

  @override
  String get textSizeTitle => 'Text & spacing';

  @override
  String get arabicSize => 'Arabic size';

  @override
  String get translationSize => 'Translation size';

  @override
  String get lineSpacing => 'Line spacing';

  @override
  String get verseSpacing => 'Verse spacing';

  @override
  String get resetReadingSettings => 'Reset to defaults';

  @override
  String get sourceMetadata =>
      'Juz, hizb, manzil, ruku, page and sajdah positions: Tanzil quran-data (CC BY)';

  @override
  String contentVersion(String version) {
    return 'Quran data version $version';
  }

  @override
  String topMatchingVerses(int count) {
    return 'Top $count matching verses';
  }

  @override
  String get close => 'Close';

  @override
  String get play => 'Play';

  @override
  String get previousVerse => 'Previous verse';

  @override
  String get nextVerse => 'Next verse';

  @override
  String get recitationSettings => 'Recitation settings';

  @override
  String get recitationUnavailable =>
      'Recitation unavailable – check your connection';

  @override
  String get reciterTitle => 'Reciter';

  @override
  String get playbackSpeed => 'Playback speed';

  @override
  String get repeatOff => 'Repeat off';

  @override
  String get repeatVerse => 'Repeat verse';

  @override
  String get repeatSurah => 'Repeat surah';

  @override
  String get followRecitation => 'Follow the recitation';

  @override
  String get followRecitationBody =>
      'Scroll to keep the recited verse on screen';

  @override
  String get offlineAudio => 'Offline audio';

  @override
  String get download => 'Download';

  @override
  String get downloadSurahAudio => 'Download this surah';

  @override
  String get surahAvailableOffline => 'Available offline';

  @override
  String get downloadFailed => 'Download stopped – try again when online';

  @override
  String downloadingVerses(int done, int total) {
    return 'Downloading $done of $total';
  }

  @override
  String versesDownloaded(int done, int total) {
    return '$done of $total verses on this device';
  }

  @override
  String get recitationSourceNote =>
      'Verse-by-verse recitations are streamed from EveryAyah.com. Downloaded surahs play without an internet connection.';

  @override
  String get fingerReadingMode => 'Finger Reading Mode';

  @override
  String get fingerReadingIntro =>
      'Slide one finger along the lines as you read. The verse and word under your finger are highlighted. Use two fingers to scroll, or rest your finger near the top or bottom edge to move gently.';

  @override
  String get fingerHint => 'One finger to read · two fingers to scroll';

  @override
  String get fingerWhenTouching => 'When my finger reaches a verse';

  @override
  String get fingerHighlightOnly => 'Highlight only';

  @override
  String get fingerHighlightRecite => 'Highlight and recite';

  @override
  String get fingerHighlightTranslation => 'Highlight and show translation';

  @override
  String get fingerReciteAdvance => 'Recite and continue automatically';

  @override
  String get exitFingerReading => 'Exit Finger Reading';

  @override
  String get highlightColor => 'Highlight colour';

  @override
  String get highlightWord => 'Also highlight the word under my finger';

  @override
  String get hapticFeedback => 'Haptic feedback';

  @override
  String get hapticFeedbackBody => 'A gentle tick when you reach a new verse';

  @override
  String get layoutTitle => 'Layout';

  @override
  String get layoutVerses => 'Verses';

  @override
  String get layoutMushaf => 'Mushaf';

  @override
  String get layoutMinimal => 'Minimal';

  @override
  String get layoutMushafNote =>
      'Continuous Arabic grouped by Madani mushaf page. Lines follow your screen, so it is not a page-exact copy of the printed mushaf.';

  @override
  String get tajweedLegend => 'Tajweed colours';

  @override
  String get tajweedColours => 'Tajweed colour-coding';

  @override
  String get tajweedColoursBody => 'Colour letters by tajweed rule';

  @override
  String get tajweedUthmaniOnly => 'Available with the Uthmani styles';

  @override
  String get tajweedDisclaimer =>
      'Tajweed colours come from computed annotations of the Hafs recitation. They are a reading aid and may contain mistakes; learn tajweed with a qualified teacher.';

  @override
  String get downloadedRecitations => 'Downloaded recitations';

  @override
  String storageUsed(String size) {
    return '$size MB on this device';
  }

  @override
  String get deleteDownloadsTitle => 'Delete all downloaded recitations?';

  @override
  String get prayerFajr => 'Fajr';

  @override
  String get prayerSunrise => 'Sunrise';

  @override
  String get prayerDhuhr => 'Dhuhr';

  @override
  String get prayerAsr => 'Asr';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isha';

  @override
  String get methodMwl => 'Muslim World League';

  @override
  String get methodKarachi => 'University of Islamic Sciences, Karachi';

  @override
  String get methodUmmAlQura => 'Umm al-Qura University, Makkah';

  @override
  String get methodEgyptian => 'Egyptian General Authority of Survey';

  @override
  String get methodIsna => 'Islamic Society of North America (ISNA)';

  @override
  String get methodDubai => 'Dubai';

  @override
  String get methodQatar => 'Qatar';

  @override
  String get methodKuwait => 'Kuwait';

  @override
  String get methodMoonsighting => 'Moonsighting Committee Worldwide';

  @override
  String get methodSingapore => 'Singapore (MUIS)';

  @override
  String get methodTurkey => 'Diyanet (Turkey)';

  @override
  String get methodTehran => 'Institute of Geophysics, Tehran';

  @override
  String get prayerSettings => 'Prayer time settings';

  @override
  String get prayerLocation => 'Location';

  @override
  String get prayerSetupTitle => 'Set up prayer times';

  @override
  String get prayerSetupBody =>
      'Prayer times are calculated from your location and a calculation method you choose. Nothing is assumed – times appear once both are set.';

  @override
  String get prayerSetupShort =>
      'Choose your location to see today\'s prayer times.';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get chooseCity => 'Choose a city';

  @override
  String get searchCity => 'Search for a city';

  @override
  String get citySourceNote =>
      'City list: GeoNames (CC BY 4.0). Works offline.';

  @override
  String get change => 'Change';

  @override
  String get chooseCalculationMethod => 'Choose a calculation method';

  @override
  String get chooseMethodHint =>
      'Choose the method used by your local mosque or authority.';

  @override
  String get noLocationYet => 'No location set';

  @override
  String get calculationMethod => 'Calculation method';

  @override
  String get commonHere => 'Common here';

  @override
  String calculatedWith(String method) {
    return 'Calculated with $method';
  }

  @override
  String timesInZone(String zone) {
    return 'times in $zone';
  }

  @override
  String get asrTitle => 'Asr calculation';

  @override
  String get asrStandard => 'Standard (Shāfiʿī, Mālikī, Ḥanbalī)';

  @override
  String get asrHanafi => 'Ḥanafī';

  @override
  String get highLatitudeTitle => 'High-latitude rule';

  @override
  String get highLatitudeBody =>
      'Used where twilight lasts all night (far north or south) to keep Fajr and Isha reasonable.';

  @override
  String get highLatMiddle => 'Middle of the night';

  @override
  String get highLatSeventh => 'One-seventh of the night';

  @override
  String get highLatAngle => 'Twilight angle';

  @override
  String get adjustmentsTitle => 'Fine-tune times';

  @override
  String get adjustmentsBody =>
      'Add or subtract minutes to match your local mosque timetable.';

  @override
  String get minutesShort => 'min';

  @override
  String get daysShort => 'd';

  @override
  String get decrease => 'Decrease';

  @override
  String get increase => 'Increase';

  @override
  String get hijriDateTitle => 'Hijri date';

  @override
  String get hijriAdjustment => 'Adjust Hijri date';

  @override
  String get hijriNote =>
      'Based on the Umm al-Qura calendar. Adjust by a day if your community follows local moon sighting.';

  @override
  String get prayerNotifications => 'Prayer notifications';

  @override
  String get notificationSound => 'Sound';

  @override
  String get notificationSoundBody =>
      'Play the notification sound (off = silent)';

  @override
  String get remindBefore => 'Notify';

  @override
  String get atPrayerTime => 'At prayer time';

  @override
  String minutesBefore(int minutes) {
    return '$minutes min before';
  }

  @override
  String alertOnFor(String prayer) {
    return '$prayer notification on';
  }

  @override
  String alertOffFor(String prayer) {
    return '$prayer notification off';
  }

  @override
  String get prayerAlertsOff => 'Off';

  @override
  String get notificationPermissionDenied =>
      'Notifications are turned off for Hidayah in system settings.';

  @override
  String get prayerAccuracyNote =>
      'Calculated times can differ by a few minutes from local mosque timetables; use “Fine-tune times” to match yours.';

  @override
  String get nextPrayer => 'Next prayer';

  @override
  String get remaining => 'Remaining';

  @override
  String inDuration(String time) {
    return 'in $time';
  }

  @override
  String get monthlyTimetable => 'Monthly timetable';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get dateColumn => 'Date';

  @override
  String get locationServicesOff => 'Location services are off.';

  @override
  String get locationDenied =>
      'Location permission was not granted. You can choose a city instead.';

  @override
  String get locationDeniedForever =>
      'Location access is blocked for Hidayah. Allow it in Settings, or choose a city.';

  @override
  String get locationUnavailable =>
      'Your location could not be determined. Try again outdoors, or choose a city.';

  @override
  String get openSettings => 'Settings';

  @override
  String get qiblaFinder => 'Qibla Finder';

  @override
  String get qiblaNeedsLocation =>
      'The Qibla direction is calculated from your location. Allow location or choose a city.';

  @override
  String qiblaBearing(String degrees) {
    return 'Qibla $degrees° from true north';
  }

  @override
  String distanceToMakkah(int km) {
    return '$km km to Makkah';
  }

  @override
  String get facingQibla => 'You are facing the Qibla';

  @override
  String turnRight(int degrees) {
    return 'Turn right $degrees°';
  }

  @override
  String turnLeft(int degrees) {
    return 'Turn left $degrees°';
  }

  @override
  String get compassStarting => 'Starting the compass…';

  @override
  String get compassNoTrueNorth =>
      'The compass cannot find true north yet. Allow location access and calibrate.';

  @override
  String noCompassSensor(String degrees) {
    return 'This device has no compass sensor. The Qibla is $degrees° clockwise from true north – use a physical compass or a known landmark.';
  }

  @override
  String get compassLowAccuracy => 'Compass accuracy is low.';

  @override
  String get calibrate => 'Calibrate';

  @override
  String get calibrateCompass => 'Calibrate the compass';

  @override
  String get calibrationSteps =>
      'Hold the phone and move it in a figure-of-eight a few times, tilting it as you go. Stay away from metal, magnets, speakers and magnetic phone cases.';

  @override
  String get qiblaTips =>
      'Hold the phone flat. The direction is a great-circle calculation to the Kaaba (21.4225° N, 39.8262° E) and works offline.';

  @override
  String get north => 'N';

  @override
  String get east => 'E';

  @override
  String get south => 'S';

  @override
  String get west => 'W';

  @override
  String get remindersTitle => 'Reminders';

  @override
  String get newReminder => 'New reminder';

  @override
  String get editReminder => 'Edit reminder';

  @override
  String get remindersEmpty =>
      'Add reminders for Quran reading, duas or memorisation.';

  @override
  String get reminderQuran => 'Quran reading';

  @override
  String get reminderDua => 'Daily dua';

  @override
  String get reminderMemorization => 'Memorisation';

  @override
  String get reminderVerse => 'Verse';

  @override
  String get reminderCustom => 'Custom';

  @override
  String get reminderTitleLabel => 'Title';

  @override
  String get reminderMessageLabel => 'Message (optional)';

  @override
  String get timeLabel => 'Time';

  @override
  String get dateLabel => 'Date';

  @override
  String get repeatLabel => 'Repeat';

  @override
  String get everyDay => 'Every day';

  @override
  String get someDays => 'Some days';

  @override
  String get once => 'Once';

  @override
  String get remindMeToRead => 'Remind me to read this';

  @override
  String readVerseReminder(String reference) {
    return 'Read $reference';
  }

  @override
  String snoozeMinutes(int minutes) {
    return 'Snooze $minutes min';
  }

  @override
  String notificationPrayerTitle(String prayer) {
    return 'Time for $prayer';
  }

  @override
  String notificationPrayerBody(String prayer, String place) {
    return '$prayer has begun in $place';
  }

  @override
  String notificationPrayerSoon(String prayer, int minutes) {
    return '$prayer begins in $minutes minutes';
  }

  @override
  String get newDua => 'New dua';

  @override
  String get editDua => 'Edit dua';

  @override
  String get duaDiaryIntro =>
      'Your private space for personal duas. Everything stays on this device.';

  @override
  String duaCounts(int total, int answered) {
    return '$total duas · $answered answered';
  }

  @override
  String get searchDuas => 'Search your duas';

  @override
  String get duaEmpty => 'Write your first dua.';

  @override
  String get noMatches => 'Nothing matches.';

  @override
  String get duaTitleLabel => 'Title';

  @override
  String get duaTextLabel => 'Your dua';

  @override
  String get duaTextHint => 'Write it in any language';

  @override
  String get categoryLabel => 'Category';

  @override
  String get duaCatFamily => 'Family';

  @override
  String get duaCatHealth => 'Health';

  @override
  String get duaCatKnowledge => 'Knowledge';

  @override
  String get duaCatWork => 'Work';

  @override
  String get duaCatProtection => 'Protection';

  @override
  String get duaCatGratitude => 'Gratitude';

  @override
  String get duaCatPersonal => 'Personal';

  @override
  String get markImportant => 'Important';

  @override
  String get markAnswered => 'Answered';

  @override
  String get answered => 'Answered';

  @override
  String get unanswered => 'Unanswered';

  @override
  String get privateNotesLabel => 'Private notes';

  @override
  String get storedOnDevice => 'Stored only on this device.';

  @override
  String get deleteDuaTitle => 'Delete this dua?';

  @override
  String get deleteEntryTitle => 'Delete this entry?';

  @override
  String get cannotUndo => 'This cannot be undone.';

  @override
  String get itemMissing => 'This item no longer exists.';

  @override
  String get filterAll => 'All';

  @override
  String get filterActive => 'Active';

  @override
  String get filterAnswered => 'Answered';

  @override
  String get filterImportant => 'Important';

  @override
  String get filterQuestions => 'Questions';

  @override
  String get filterUnanswered => 'Unanswered';

  @override
  String get filterNotes => 'Notes';

  @override
  String get notesTitle => 'Questions & Notes';

  @override
  String get notesDisclaimer =>
      'Record questions and what you learn. Hidayah never generates religious answers: write answers you received from qualified scholars and note the reference.';

  @override
  String get searchNotes => 'Search questions and notes';

  @override
  String get notesEmpty =>
      'Add a question to ask a scholar, or a note from a lesson.';

  @override
  String get newEntry => 'New';

  @override
  String get editEntry => 'Edit';

  @override
  String get kindQuestion => 'Question';

  @override
  String get kindNote => 'Note';

  @override
  String get questionLabel => 'Your question';

  @override
  String get questionDetailsLabel => 'Details (optional)';

  @override
  String get titleLabel => 'Title';

  @override
  String get noteBodyLabel => 'Note';

  @override
  String get referencesLabel => 'References';

  @override
  String get referencesHint =>
      'e.g. Surah, verse, hadith number, book, scholar';

  @override
  String get answerLabel => 'Answer received';

  @override
  String get answerHint => 'Who answered, and their evidence';

  @override
  String get noteCatSalah => 'Salah';

  @override
  String get noteCatQuran => 'Quran understanding';

  @override
  String get noteCatHadith => 'Hadith clarification';

  @override
  String get noteCatHistory => 'Islamic history';

  @override
  String get noteCatDaily => 'Daily learning';

  @override
  String get noteCatOther => 'Other';

  @override
  String get privacyLockTitle => 'Lock Dua Diary & Notes';

  @override
  String get privacyLockBody =>
      'Require Face ID, fingerprint or device passcode';

  @override
  String get privacyLockUnavailable =>
      'Set up a screen lock on this device to use this.';

  @override
  String get privateSpaceLocked => 'Your Dua Diary and Notes are locked.';

  @override
  String get unlock => 'Unlock';

  @override
  String get unlockReason => 'Unlock your private Dua Diary and Notes';

  @override
  String get sourcePrayerData => 'Prayer times, calendar & places';

  @override
  String get addNote => 'Add note';

  @override
  String get editNote => 'Edit note';

  @override
  String get removeBookmark => 'Remove bookmark';

  @override
  String get moreActions => 'More';

  @override
  String get share => 'Share';

  @override
  String get copyText => 'Copy text';

  @override
  String get openInReader => 'Open in the Quran reader';

  @override
  String get listenFromStart => 'Listen from the start';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageTamil => 'Tamil';

  @override
  String get arabicTextSize => 'Arabic text size';

  @override
  String get translatorNotNamed => 'translator not named in the source';

  @override
  String matchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String topMatches(int count) {
    return 'Top $count matches';
  }

  @override
  String get dailyHadith => 'Daily Hadith';

  @override
  String get hadithPreparing =>
      'Preparing the Hadith collections. This happens once.';

  @override
  String get hadithSearchHint => 'Search hadith or a number (e.g. Bukhari 1)';

  @override
  String get hadithSearchTips =>
      'Search words in Arabic, English or Tamil, or a reference such as \"Bukhari 1\" or \"Muslim 8a\".';

  @override
  String hadithCollectionStats(int hadiths, int books) {
    return '$hadiths hadith · $books books';
  }

  @override
  String hadithTranslatorLine(String name) {
    return 'English translation: $name';
  }

  @override
  String hadithCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hadith',
      one: '1 hadith',
    );
    return '$_temp0';
  }

  @override
  String get hadithSaved => 'Saved hadith';

  @override
  String hadithSavedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved',
      one: '1 saved',
      zero: 'Bookmarks and notes appear here',
    );
    return '$_temp0';
  }

  @override
  String get hadithSavedEmpty =>
      'Bookmark a hadith or add a note to it and it will appear here.';

  @override
  String hadithSourceSummary(String source) {
    return 'Texts from $source. Open the menu on any hadith for its full reference and translators.';
  }

  @override
  String get hadithIntroduction => 'Introduction';

  @override
  String hadithEditionNumber(String number) {
    return 'edition no. $number';
  }

  @override
  String hadithInBook(int book, int hadith) {
    return 'Book $book, Hadith $hadith';
  }

  @override
  String get hadithNoBookReference => 'The source gives no in-book reference';

  @override
  String get hadithArabicMissing =>
      'The source edition has no Arabic text for this entry.';

  @override
  String get hadithTranslationMissing =>
      'Not available for this hadith in the source edition.';

  @override
  String hadithTranslationLabel(String language, String translator) {
    return '$language translation · $translator';
  }

  @override
  String get hadithDisplayOptions => 'Display';

  @override
  String get hadithReferenceInfo => 'Reference information';

  @override
  String get hadithNoteTitle => 'Your note';

  @override
  String get hadithNoteHint => 'Private to this device';

  @override
  String get hadithCollection => 'Collection';

  @override
  String get hadithReference => 'Reference';

  @override
  String get hadithNumbering => 'Numbering';

  @override
  String get hadithNumberingAbdulBaqi =>
      'Muhammad Fuad Abd al-Baqi (narrations under one number are lettered a, b, c…)';

  @override
  String get hadithBook => 'Book';

  @override
  String get hadithInBookLabel => 'In-book reference';

  @override
  String get hadithEditionNumberLabel => 'Edition number';

  @override
  String get hadithTranslators => 'Translations';

  @override
  String get hadithSource => 'Source';

  @override
  String hadithSourceCommit(String commit) {
    return 'Version $commit';
  }

  @override
  String get hadithSourceNote =>
      'Texts are shown exactly as in the source edition. Gaps in the source (missing Tamil, missing references) are shown as gaps, never filled in.';

  @override
  String hadithShareTranslation(String names) {
    return 'Translation – $names';
  }

  @override
  String hadithShareSource(String source) {
    return 'Source: $source · Shared from Hidayah';
  }

  @override
  String get contentPendingReview =>
      'These lessons were prepared for Hidayah and are awaiting review by a qualified teacher. Quranic text and examples come from the app\'s verified Quran data.';

  @override
  String get levelBeginner => 'Beginner';

  @override
  String get levelIntermediate => 'Intermediate';

  @override
  String get levelAdvanced => 'Advanced';

  @override
  String get learningProgressTitle => 'Learning progress';

  @override
  String learnedToday(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items today',
      one: '1 item today',
      zero: 'Nothing studied yet today',
    );
    return '$_temp0';
  }

  @override
  String learningStreak(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days-day streak',
      one: '1-day streak',
      zero: 'No streak yet',
    );
    return '$_temp0';
  }

  @override
  String learnedTotal(int count) {
    return '$count learned';
  }

  @override
  String progressOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String lessonsProgress(int done, int total) {
    return '$done of $total lessons studied';
  }

  @override
  String get markStudied => 'Mark as studied';

  @override
  String get markedStudied => 'Studied';

  @override
  String get markLearned => 'Mark as learned';

  @override
  String get markedLearned => 'Learned';

  @override
  String get markRead => 'I have read this';

  @override
  String get markedRead => 'Read';

  @override
  String get notTriedYet => 'Not tried yet';

  @override
  String bestScore(int percent) {
    return 'Best $percent%';
  }

  @override
  String quizScore(int correct, int total) {
    return '$correct / $total correct';
  }

  @override
  String questionOf(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String get answerCorrect => 'Correct.';

  @override
  String answerWrong(String answer) {
    return 'Not quite – the answer is $answer.';
  }

  @override
  String get nextQuestion => 'Next';

  @override
  String get seeScore => 'See score';

  @override
  String get tryAgain => 'Try again';

  @override
  String get quizUnavailable => 'No questions are available for this practice.';

  @override
  String get exampleVerse => 'Example';

  @override
  String get quranExamples => 'Examples from the Quran';

  @override
  String get quranExamplesNote =>
      'Coloured letters show where the rule applies, from the cpfair/quran-tajweed annotations of the Tanzil text. Tap play to hear the verse recited.';

  @override
  String get practiceThisRule => 'Practise this rule';

  @override
  String get practiceAllRules => 'Practise all rules';

  @override
  String get tajweedPractice => 'Tajweed practice';

  @override
  String get whichRuleApplies =>
      'Which rule applies to the highlighted letters?';

  @override
  String get coachAlphabet => 'Arabic alphabet';

  @override
  String get coachHarakat => 'Harakat (vowel marks)';

  @override
  String get coachJoining => 'Letter joining';

  @override
  String get coachReading => 'Reading practice';

  @override
  String get coachVocabulary => 'Quranic vocabulary';

  @override
  String get quizLetters => 'Letter quiz';

  @override
  String get quizHarakat => 'Harakat quiz';

  @override
  String get quizVocabulary => 'Vocabulary quiz';

  @override
  String get quizWhichLetter => 'Which letter is this?';

  @override
  String get quizHowRead => 'How is this read?';

  @override
  String get quizWordMeaning => 'What does this word mean?';

  @override
  String get coachAudioNote =>
      'Pronunciation is real recitation: Quran.com\'s word-by-word recordings for every word, letter example and vowel example, and the verse recitation for whole verses. A word downloads the first time you hear it and then plays offline. Letters are taught through Quran words rather than separate letter recordings.';

  @override
  String letterSound(String sound) {
    return 'Sound: $sound';
  }

  @override
  String letterMakhraj(String place) {
    return 'Pronounced from: $place';
  }

  @override
  String get makhrajJawf => 'the open space of the mouth (al-jawf)';

  @override
  String get makhrajThroat => 'the throat (al-halq)';

  @override
  String get makhrajTongue => 'the tongue (al-lisan)';

  @override
  String get makhrajLips => 'the lips (ash-shafatan)';

  @override
  String get letterForms => 'Forms';

  @override
  String get formIsolated => 'Alone';

  @override
  String get formInitial => 'Start';

  @override
  String get formMedial => 'Middle';

  @override
  String get formFinal => 'End';

  @override
  String get letterNonConnector =>
      'This letter never joins to the letter after it, so the next letter takes its starting form.';

  @override
  String get withHarakat => 'With harakat';

  @override
  String hearLetterName(String verse) {
    return 'Hear its name recited ($verse)';
  }

  @override
  String get joiningIntro =>
      'Most letters join to the letters on both sides and change shape: a start, middle and end form, as well as the form written alone.';

  @override
  String get joiningNonConnectors =>
      'Six letters join only to the letter before them:';

  @override
  String get joiningExercise => 'Join the letters – words from the Quran';

  @override
  String get showJoined => 'Show the word';

  @override
  String wordOccurrences(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times in the Quran as a separate word',
      one: 'Once in the Quran as a separate word',
    );
    return '$_temp0';
  }

  @override
  String get readingIntro =>
      'Read each verse yourself first, then listen to the recitation to check your reading.';

  @override
  String get readingSteps =>
      'Read slowly, then tap play on each verse to compare with the reciter.';

  @override
  String get showMeaning => 'Show meaning';

  @override
  String get vocabularyIntro =>
      'Common words of the Quran. The count and the example verse are read from the Quran text; tap a word to see it in its verse.';

  @override
  String get bayanTopics => 'Topics';

  @override
  String get bayanSaved => 'Saved for later & bookmarks';

  @override
  String get bayanLectures => 'Lectures';

  @override
  String get bayanSearchHint => 'Search topics and lectures';

  @override
  String get bayanAddLecture => 'Add lecture';

  @override
  String get bayanProviderNote =>
      'Hidayah does not bundle or generate lectures. Add talks from scholars you trust; lectures from verified educational providers can be connected in a later update.';

  @override
  String get bayanSaveTopic => 'Save topic';

  @override
  String get bayanUnsaveTopic => 'Remove saved topic';

  @override
  String get bayanNoLectures => 'No lectures saved for this topic yet.';

  @override
  String get bayanReadingMaterials => 'Reading from the Quran';

  @override
  String get bayanRelatedHadith => 'Related hadith';

  @override
  String get bayanAudio => 'Audio';

  @override
  String get bayanVideo => 'Video';

  @override
  String get bayanReading => 'Reading';

  @override
  String get bayanOpen => 'Open';

  @override
  String get bayanCannotOpen => 'This link could not be opened.';

  @override
  String get bayanPlaybackError => 'Could not play';

  @override
  String get bayanSpeaker => 'Speaker (optional)';

  @override
  String get bayanLink => 'Link (optional)';

  @override
  String get bayanLinkInvalid => 'Enter a web link starting with https://';

  @override
  String get bayanTopic => 'Topic';

  @override
  String get bayanNotes => 'Notes (optional)';

  @override
  String get bayanSaveForLater => 'Save for later';

  @override
  String get bayanVerifyNote =>
      'Add lectures from qualified, trusted scholars. Your library stays on this device.';

  @override
  String get sourceHadith => 'Hadith';

  @override
  String get sourceLearning => 'Learning content';

  @override
  String get bayanPlay => 'Play lecture';

  @override
  String get dailyInspiration => 'Daily inspiration';

  @override
  String get dailyVerse => 'Verse';

  @override
  String get dailyDua => 'Dua';

  @override
  String get todayProgress => 'Today';

  @override
  String get statVersesToday => 'verses read';

  @override
  String get statMinutesToday => 'minutes reading';

  @override
  String get statReadingStreak => 'day streak';

  @override
  String get pronounce => 'Hear pronunciation';

  @override
  String get pronunciationOffline =>
      'Connect to the internet the first time you hear a word; after that it plays offline.';

  @override
  String wordFromVerse(String verse) {
    return 'Recited word from $verse';
  }

  @override
  String hearWord(String word) {
    return 'Hear $word';
  }

  @override
  String get hearInWord => 'Hear it in a Quran word';

  @override
  String get wordByWord => 'Word by word';

  @override
  String get wordByWordHint => 'Tap a word to hear it on its own';

  @override
  String get sourceWordAudio => 'Word-by-word recitation';

  @override
  String get guideOff => 'Off';

  @override
  String get guideTamil => 'Tamil script';

  @override
  String get guideTanglish => 'Tanglish (English letters)';

  @override
  String get guideBoth => 'Tamil and Tanglish';

  @override
  String get pronunciationGuideTitle => 'Pronunciation guide';

  @override
  String pronunciationGuideExample(String example) {
    return 'e.g. $example';
  }

  @override
  String get pronunciationGuideBody =>
      'Shown under Arabic letters, words and verses to help you read them aloud. It follows Quran.com\'s word transliteration. Tamil and English letters cannot show every Arabic sound exactly, so always read from the Arabic and listen to the recitation.';

  @override
  String sayLetterName(String name) {
    return 'Say \"$name\"';
  }

  @override
  String get noArabicVoice =>
      'This device has no Arabic voice. Add one in your phone\'s text-to-speech settings.';

  @override
  String get deviceVoiceNote =>
      'The letter name is spoken by your phone\'s voice. For exact pronunciation, listen to the recited word below and check with a teacher.';

  @override
  String get enableCompass => 'Enable compass';
}
