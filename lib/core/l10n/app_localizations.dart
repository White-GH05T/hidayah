import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ta'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Hidayah'**
  String get appName;

  /// No description provided for @welcomeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum'**
  String get welcomeGreeting;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Before you begin, let us start where the revelation began.'**
  String get welcomeBody;

  /// No description provided for @welcomeBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get welcomeBegin;

  /// No description provided for @alAlaqIntro.
  ///
  /// In en, this message translates to:
  /// **'The first verses revealed to the Prophet ﷺ'**
  String get alAlaqIntro;

  /// No description provided for @verseNumber.
  ///
  /// In en, this message translates to:
  /// **'Verse {number}'**
  String verseNumber(int number);

  /// No description provided for @playVerse.
  ///
  /// In en, this message translates to:
  /// **'Listen to verse {number}'**
  String playVerse(int number);

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen to the recitation'**
  String get listen;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @recitationBy.
  ///
  /// In en, this message translates to:
  /// **'Recited by {name}'**
  String recitationBy(String name);

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @duaHeading.
  ///
  /// In en, this message translates to:
  /// **'A dua for knowledge'**
  String get duaHeading;

  /// No description provided for @duaTransliterationLabel.
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get duaTransliterationLabel;

  /// No description provided for @duaFromVerse.
  ///
  /// In en, this message translates to:
  /// **'From Surah Ṭā-Hā · {reference}'**
  String duaFromVerse(String reference);

  /// No description provided for @showFullVerse.
  ///
  /// In en, this message translates to:
  /// **'Show the full verse'**
  String get showFullVerse;

  /// No description provided for @hideFullVerse.
  ///
  /// In en, this message translates to:
  /// **'Hide the full verse'**
  String get hideFullVerse;

  /// No description provided for @beginJourney.
  ///
  /// In en, this message translates to:
  /// **'Begin Your Quran Journey'**
  String get beginJourney;

  /// No description provided for @translationNotice.
  ///
  /// In en, this message translates to:
  /// **'Translations convey the meaning; they are not the Quran itself.'**
  String get translationNotice;

  /// No description provided for @audioError.
  ///
  /// In en, this message translates to:
  /// **'The recitation could not be played.'**
  String get audioError;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'The content could not be loaded.'**
  String get loadError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalamu Alaikum'**
  String get homeGreeting;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Hidayah'**
  String get homeSubtitle;

  /// No description provided for @quickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get quickAccess;

  /// No description provided for @moduleQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get moduleQuran;

  /// No description provided for @modulePrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get modulePrayerTimes;

  /// No description provided for @moduleQibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get moduleQibla;

  /// No description provided for @moduleDuaDiary.
  ///
  /// In en, this message translates to:
  /// **'Dua Diary'**
  String get moduleDuaDiary;

  /// No description provided for @moduleTajweed.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get moduleTajweed;

  /// No description provided for @moduleArabicCoach.
  ///
  /// In en, this message translates to:
  /// **'Arabic Coach'**
  String get moduleArabicCoach;

  /// No description provided for @moduleHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get moduleHadith;

  /// No description provided for @moduleBayan.
  ///
  /// In en, this message translates to:
  /// **'Bayan'**
  String get moduleBayan;

  /// No description provided for @moduleNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get moduleNotes;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @moduleComingSoon.
  ///
  /// In en, this message translates to:
  /// **'{module} is coming soon, in shā’ Allāh.'**
  String moduleComingSoon(String module);

  /// No description provided for @revisitIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'The first revelation'**
  String get revisitIntroTitle;

  /// No description provided for @revisitIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Revisit Surah Al-ʿAlaq 1–5 and the dua for knowledge.'**
  String get revisitIntroBody;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @appearanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themeSepia;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get languageTitle;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @introductionTitle.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get introductionTitle;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// No description provided for @aboutMission.
  ///
  /// In en, this message translates to:
  /// **'A peaceful companion for reading, learning and memorising the Quran.'**
  String get aboutMission;

  /// No description provided for @sourcesTitle.
  ///
  /// In en, this message translates to:
  /// **'Sources & attribution'**
  String get sourcesTitle;

  /// No description provided for @sourceQuranText.
  ///
  /// In en, this message translates to:
  /// **'Quran Arabic text'**
  String get sourceQuranText;

  /// No description provided for @sourceTranslations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get sourceTranslations;

  /// No description provided for @sourceRecitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get sourceRecitation;

  /// No description provided for @sourceFonts.
  ///
  /// In en, this message translates to:
  /// **'Fonts'**
  String get sourceFonts;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String version(String version);

  /// No description provided for @addBookmark.
  ///
  /// In en, this message translates to:
  /// **'Add bookmark'**
  String get addBookmark;

  /// No description provided for @editBookmark.
  ///
  /// In en, this message translates to:
  /// **'Edit bookmark'**
  String get editBookmark;

  /// No description provided for @addToAnotherCollection.
  ///
  /// In en, this message translates to:
  /// **'Add to another collection'**
  String get addToAnotherCollection;

  /// No description provided for @bookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get bookmarked;

  /// No description provided for @bookmarksTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarksTitle;

  /// No description provided for @bookmarksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No bookmarks} =1{1 bookmark} other{{count} bookmarks}}'**
  String bookmarksCount(int count);

  /// No description provided for @bookmarkRange.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get bookmarkRange;

  /// No description provided for @throughVerse.
  ///
  /// In en, this message translates to:
  /// **'Through verse'**
  String get throughVerse;

  /// No description provided for @fewerVerses.
  ///
  /// In en, this message translates to:
  /// **'Fewer verses'**
  String get fewerVerses;

  /// No description provided for @moreVerses.
  ///
  /// In en, this message translates to:
  /// **'More verses'**
  String get moreVerses;

  /// No description provided for @collectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get collectionLabel;

  /// No description provided for @collectionsTab.
  ///
  /// In en, this message translates to:
  /// **'Collections'**
  String get collectionsTab;

  /// No description provided for @historyTab.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTab;

  /// No description provided for @newCollection.
  ///
  /// In en, this message translates to:
  /// **'New collection'**
  String get newCollection;

  /// No description provided for @renameCollection.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameCollection;

  /// No description provided for @collectionName.
  ///
  /// In en, this message translates to:
  /// **'Collection name'**
  String get collectionName;

  /// No description provided for @collectionDailyReading.
  ///
  /// In en, this message translates to:
  /// **'Daily Reading'**
  String get collectionDailyReading;

  /// No description provided for @collectionMemorization.
  ///
  /// In en, this message translates to:
  /// **'Memorization'**
  String get collectionMemorization;

  /// No description provided for @collectionImportantVerses.
  ///
  /// In en, this message translates to:
  /// **'Important Verses'**
  String get collectionImportantVerses;

  /// No description provided for @collectionFamilyReading.
  ///
  /// In en, this message translates to:
  /// **'Family Reading'**
  String get collectionFamilyReading;

  /// No description provided for @collectionStudyNotes.
  ///
  /// In en, this message translates to:
  /// **'Study Notes'**
  String get collectionStudyNotes;

  /// No description provided for @collectionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No bookmarks here yet. Tap any verse in the reader to bookmark it.'**
  String get collectionEmpty;

  /// No description provided for @collectionMissing.
  ///
  /// In en, this message translates to:
  /// **'This collection no longer exists.'**
  String get collectionMissing;

  /// No description provided for @deleteCollectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String deleteCollectionTitle(String name);

  /// No description provided for @deleteCollectionBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{This collection is empty.} =1{Its 1 bookmark will also be deleted.} other{Its {count} bookmarks will also be deleted.}}'**
  String deleteCollectionBody(int count);

  /// No description provided for @colorLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get colorLabel;

  /// No description provided for @useCollectionColor.
  ///
  /// In en, this message translates to:
  /// **'Use collection colour'**
  String get useCollectionColor;

  /// No description provided for @personalNote.
  ///
  /// In en, this message translates to:
  /// **'Personal note'**
  String get personalNote;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @clearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear reading history'**
  String get clearHistoryTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your reading history will appear here.'**
  String get historyEmpty;

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @verseOf.
  ///
  /// In en, this message translates to:
  /// **'Verse {ayah} of {total}'**
  String verseOf(int ayah, int total);

  /// No description provided for @verseShort.
  ///
  /// In en, this message translates to:
  /// **'v. {ayah}'**
  String verseShort(int ayah);

  /// No description provided for @quranProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the Quran'**
  String quranProgress(String percent);

  /// No description provided for @startReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Begin reading the Quran'**
  String get startReadingTitle;

  /// No description provided for @startReadingBody.
  ///
  /// In en, this message translates to:
  /// **'Open the surah index to choose where to start.'**
  String get startReadingBody;

  /// No description provided for @copyVerse.
  ///
  /// In en, this message translates to:
  /// **'Copy verse'**
  String get copyVerse;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @arabicTextSource.
  ///
  /// In en, this message translates to:
  /// **'Arabic text: {source}'**
  String arabicTextSource(String source);

  /// No description provided for @footnotes.
  ///
  /// In en, this message translates to:
  /// **'Footnotes'**
  String get footnotes;

  /// No description provided for @goTo.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get goTo;

  /// No description provided for @goToVerse.
  ///
  /// In en, this message translates to:
  /// **'Go to verse'**
  String get goToVerse;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page (1–{total})'**
  String goToPage(int total);

  /// No description provided for @verseRange.
  ///
  /// In en, this message translates to:
  /// **'Verse number (1–{total})'**
  String verseRange(int total);

  /// No description provided for @juzNumber.
  ///
  /// In en, this message translates to:
  /// **'Juz {number}'**
  String juzNumber(int number);

  /// No description provided for @hizbQuarter.
  ///
  /// In en, this message translates to:
  /// **'Hizb {hizb} · {quarter}/4'**
  String hizbQuarter(int hizb, int quarter);

  /// No description provided for @pageNumber.
  ///
  /// In en, this message translates to:
  /// **'Page {number}'**
  String pageNumber(int number);

  /// No description provided for @rukuNumber.
  ///
  /// In en, this message translates to:
  /// **'Ruku {number}'**
  String rukuNumber(int number);

  /// No description provided for @rukusTitle.
  ///
  /// In en, this message translates to:
  /// **'Rukus'**
  String get rukusTitle;

  /// No description provided for @manzilNumber.
  ///
  /// In en, this message translates to:
  /// **'Manzil {number}'**
  String manzilNumber(int number);

  /// No description provided for @sajdah.
  ///
  /// In en, this message translates to:
  /// **'Sajdah'**
  String get sajdah;

  /// No description provided for @meccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get medinan;

  /// No description provided for @versesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 verse} other{{count} verses}}'**
  String versesCount(int count);

  /// No description provided for @rukusCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ruku} other{{count} rukus}}'**
  String rukusCount(int count);

  /// No description provided for @previousSurah.
  ///
  /// In en, this message translates to:
  /// **'Previous surah'**
  String get previousSurah;

  /// No description provided for @nextSurah.
  ///
  /// In en, this message translates to:
  /// **'Next surah'**
  String get nextSurah;

  /// No description provided for @surahIndex.
  ///
  /// In en, this message translates to:
  /// **'Surah index'**
  String get surahIndex;

  /// No description provided for @tabSurah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get tabSurah;

  /// No description provided for @tabJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get tabJuz;

  /// No description provided for @tabPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get tabPage;

  /// No description provided for @tabManzil.
  ///
  /// In en, this message translates to:
  /// **'Manzil'**
  String get tabManzil;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Surah, 2:255, Arabic, English or Tamil'**
  String get searchHint;

  /// No description provided for @searchTips.
  ///
  /// In en, this message translates to:
  /// **'Search surah names, references like 2:255, juz or page numbers, or words in Arabic (with or without harakat), English or Tamil.'**
  String get searchTips;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results for “{query}”.'**
  String noResults(String query);

  /// No description provided for @matchingVerses.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 matching verse} other{{count} matching verses}}'**
  String matchingVerses(int count);

  /// No description provided for @readingSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading settings'**
  String get readingSettingsTitle;

  /// No description provided for @readingSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Arabic style, translations, text size and spacing'**
  String get readingSettingsSubtitle;

  /// No description provided for @arabicStyleTitle.
  ///
  /// In en, this message translates to:
  /// **'Arabic script & font'**
  String get arabicStyleTitle;

  /// No description provided for @styleUthmaniAmiri.
  ///
  /// In en, this message translates to:
  /// **'Uthmani · Amiri Quran'**
  String get styleUthmaniAmiri;

  /// No description provided for @styleUthmaniScheherazade.
  ///
  /// In en, this message translates to:
  /// **'Uthmani · Scheherazade'**
  String get styleUthmaniScheherazade;

  /// No description provided for @styleNaskh.
  ///
  /// In en, this message translates to:
  /// **'Naskh · Simple script'**
  String get styleNaskh;

  /// No description provided for @styleUthmaniDescription.
  ///
  /// In en, this message translates to:
  /// **'Madani mushaf (Uthmani) orthography'**
  String get styleUthmaniDescription;

  /// No description provided for @styleNaskhDescription.
  ///
  /// In en, this message translates to:
  /// **'Simplified (imlāʾī) spelling in a Naskh font'**
  String get styleNaskhDescription;

  /// No description provided for @translationTitle.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translationTitle;

  /// No description provided for @modeArabicOnly.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get modeArabicOnly;

  /// No description provided for @modeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get modeAll;

  /// No description provided for @textSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Text & spacing'**
  String get textSizeTitle;

  /// No description provided for @arabicSize.
  ///
  /// In en, this message translates to:
  /// **'Arabic size'**
  String get arabicSize;

  /// No description provided for @translationSize.
  ///
  /// In en, this message translates to:
  /// **'Translation size'**
  String get translationSize;

  /// No description provided for @lineSpacing.
  ///
  /// In en, this message translates to:
  /// **'Line spacing'**
  String get lineSpacing;

  /// No description provided for @verseSpacing.
  ///
  /// In en, this message translates to:
  /// **'Verse spacing'**
  String get verseSpacing;

  /// No description provided for @resetReadingSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset to defaults'**
  String get resetReadingSettings;

  /// No description provided for @sourceMetadata.
  ///
  /// In en, this message translates to:
  /// **'Juz, hizb, manzil, ruku, page and sajdah positions: Tanzil quran-data (CC BY)'**
  String get sourceMetadata;

  /// No description provided for @contentVersion.
  ///
  /// In en, this message translates to:
  /// **'Quran data version {version}'**
  String contentVersion(String version);

  /// No description provided for @topMatchingVerses.
  ///
  /// In en, this message translates to:
  /// **'Top {count} matching verses'**
  String topMatchingVerses(int count);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @previousVerse.
  ///
  /// In en, this message translates to:
  /// **'Previous verse'**
  String get previousVerse;

  /// No description provided for @nextVerse.
  ///
  /// In en, this message translates to:
  /// **'Next verse'**
  String get nextVerse;

  /// No description provided for @recitationSettings.
  ///
  /// In en, this message translates to:
  /// **'Recitation settings'**
  String get recitationSettings;

  /// No description provided for @recitationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Recitation unavailable – check your connection'**
  String get recitationUnavailable;

  /// No description provided for @reciterTitle.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciterTitle;

  /// No description provided for @playbackSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get playbackSpeed;

  /// No description provided for @repeatOff.
  ///
  /// In en, this message translates to:
  /// **'Repeat off'**
  String get repeatOff;

  /// No description provided for @repeatVerse.
  ///
  /// In en, this message translates to:
  /// **'Repeat verse'**
  String get repeatVerse;

  /// No description provided for @repeatSurah.
  ///
  /// In en, this message translates to:
  /// **'Repeat surah'**
  String get repeatSurah;

  /// No description provided for @followRecitation.
  ///
  /// In en, this message translates to:
  /// **'Follow the recitation'**
  String get followRecitation;

  /// No description provided for @followRecitationBody.
  ///
  /// In en, this message translates to:
  /// **'Scroll to keep the recited verse on screen'**
  String get followRecitationBody;

  /// No description provided for @offlineAudio.
  ///
  /// In en, this message translates to:
  /// **'Offline audio'**
  String get offlineAudio;

  /// No description provided for @download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloadSurahAudio.
  ///
  /// In en, this message translates to:
  /// **'Download this surah'**
  String get downloadSurahAudio;

  /// No description provided for @surahAvailableOffline.
  ///
  /// In en, this message translates to:
  /// **'Available offline'**
  String get surahAvailableOffline;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download stopped – try again when online'**
  String get downloadFailed;

  /// No description provided for @downloadingVerses.
  ///
  /// In en, this message translates to:
  /// **'Downloading {done} of {total}'**
  String downloadingVerses(int done, int total);

  /// No description provided for @versesDownloaded.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} verses on this device'**
  String versesDownloaded(int done, int total);

  /// No description provided for @recitationSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Verse-by-verse recitations are streamed from EveryAyah.com. Downloaded surahs play without an internet connection.'**
  String get recitationSourceNote;

  /// No description provided for @fingerReadingMode.
  ///
  /// In en, this message translates to:
  /// **'Finger Reading Mode'**
  String get fingerReadingMode;

  /// No description provided for @fingerReadingIntro.
  ///
  /// In en, this message translates to:
  /// **'Slide one finger along the lines as you read. The verse and word under your finger are highlighted. Use two fingers to scroll, or rest your finger near the top or bottom edge to move gently.'**
  String get fingerReadingIntro;

  /// No description provided for @fingerHint.
  ///
  /// In en, this message translates to:
  /// **'One finger to read · two fingers to scroll'**
  String get fingerHint;

  /// No description provided for @fingerWhenTouching.
  ///
  /// In en, this message translates to:
  /// **'When my finger reaches a verse'**
  String get fingerWhenTouching;

  /// No description provided for @fingerHighlightOnly.
  ///
  /// In en, this message translates to:
  /// **'Highlight only'**
  String get fingerHighlightOnly;

  /// No description provided for @fingerHighlightRecite.
  ///
  /// In en, this message translates to:
  /// **'Highlight and recite'**
  String get fingerHighlightRecite;

  /// No description provided for @fingerHighlightTranslation.
  ///
  /// In en, this message translates to:
  /// **'Highlight and show translation'**
  String get fingerHighlightTranslation;

  /// No description provided for @fingerReciteAdvance.
  ///
  /// In en, this message translates to:
  /// **'Recite and continue automatically'**
  String get fingerReciteAdvance;

  /// No description provided for @exitFingerReading.
  ///
  /// In en, this message translates to:
  /// **'Exit Finger Reading'**
  String get exitFingerReading;

  /// No description provided for @highlightColor.
  ///
  /// In en, this message translates to:
  /// **'Highlight colour'**
  String get highlightColor;

  /// No description provided for @highlightWord.
  ///
  /// In en, this message translates to:
  /// **'Also highlight the word under my finger'**
  String get highlightWord;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic feedback'**
  String get hapticFeedback;

  /// No description provided for @hapticFeedbackBody.
  ///
  /// In en, this message translates to:
  /// **'A gentle tick when you reach a new verse'**
  String get hapticFeedbackBody;

  /// No description provided for @layoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Layout'**
  String get layoutTitle;

  /// No description provided for @layoutVerses.
  ///
  /// In en, this message translates to:
  /// **'Verses'**
  String get layoutVerses;

  /// No description provided for @layoutMushaf.
  ///
  /// In en, this message translates to:
  /// **'Mushaf'**
  String get layoutMushaf;

  /// No description provided for @layoutMinimal.
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get layoutMinimal;

  /// No description provided for @layoutMushafNote.
  ///
  /// In en, this message translates to:
  /// **'Continuous Arabic grouped by Madani mushaf page. Lines follow your screen, so it is not a page-exact copy of the printed mushaf.'**
  String get layoutMushafNote;

  /// No description provided for @tajweedLegend.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get tajweedLegend;

  /// No description provided for @tajweedColours.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colour-coding'**
  String get tajweedColours;

  /// No description provided for @tajweedColoursBody.
  ///
  /// In en, this message translates to:
  /// **'Colour letters by tajweed rule'**
  String get tajweedColoursBody;

  /// No description provided for @tajweedUthmaniOnly.
  ///
  /// In en, this message translates to:
  /// **'Available with the Uthmani styles'**
  String get tajweedUthmaniOnly;

  /// No description provided for @tajweedDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours come from computed annotations of the Hafs recitation. They are a reading aid and may contain mistakes; learn tajweed with a qualified teacher.'**
  String get tajweedDisclaimer;

  /// No description provided for @downloadedRecitations.
  ///
  /// In en, this message translates to:
  /// **'Downloaded recitations'**
  String get downloadedRecitations;

  /// No description provided for @storageUsed.
  ///
  /// In en, this message translates to:
  /// **'{size} MB on this device'**
  String storageUsed(String size);

  /// No description provided for @deleteDownloadsTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all downloaded recitations?'**
  String get deleteDownloadsTitle;

  /// No description provided for @prayerFajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get prayerFajr;

  /// No description provided for @prayerSunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get prayerSunrise;

  /// No description provided for @prayerDhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get prayerDhuhr;

  /// No description provided for @prayerAsr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get prayerAsr;

  /// No description provided for @prayerMaghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get prayerMaghrib;

  /// No description provided for @prayerIsha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get prayerIsha;

  /// No description provided for @methodMwl.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get methodMwl;

  /// No description provided for @methodKarachi.
  ///
  /// In en, this message translates to:
  /// **'University of Islamic Sciences, Karachi'**
  String get methodKarachi;

  /// No description provided for @methodUmmAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura University, Makkah'**
  String get methodUmmAlQura;

  /// No description provided for @methodEgyptian.
  ///
  /// In en, this message translates to:
  /// **'Egyptian General Authority of Survey'**
  String get methodEgyptian;

  /// No description provided for @methodIsna.
  ///
  /// In en, this message translates to:
  /// **'Islamic Society of North America (ISNA)'**
  String get methodIsna;

  /// No description provided for @methodDubai.
  ///
  /// In en, this message translates to:
  /// **'Dubai'**
  String get methodDubai;

  /// No description provided for @methodQatar.
  ///
  /// In en, this message translates to:
  /// **'Qatar'**
  String get methodQatar;

  /// No description provided for @methodKuwait.
  ///
  /// In en, this message translates to:
  /// **'Kuwait'**
  String get methodKuwait;

  /// No description provided for @methodMoonsighting.
  ///
  /// In en, this message translates to:
  /// **'Moonsighting Committee Worldwide'**
  String get methodMoonsighting;

  /// No description provided for @methodSingapore.
  ///
  /// In en, this message translates to:
  /// **'Singapore (MUIS)'**
  String get methodSingapore;

  /// No description provided for @methodTurkey.
  ///
  /// In en, this message translates to:
  /// **'Diyanet (Turkey)'**
  String get methodTurkey;

  /// No description provided for @methodTehran.
  ///
  /// In en, this message translates to:
  /// **'Institute of Geophysics, Tehran'**
  String get methodTehran;

  /// No description provided for @prayerSettings.
  ///
  /// In en, this message translates to:
  /// **'Prayer time settings'**
  String get prayerSettings;

  /// No description provided for @prayerLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get prayerLocation;

  /// No description provided for @prayerSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up prayer times'**
  String get prayerSetupTitle;

  /// No description provided for @prayerSetupBody.
  ///
  /// In en, this message translates to:
  /// **'Prayer times are calculated from your location and a calculation method you choose. Nothing is assumed – times appear once both are set.'**
  String get prayerSetupBody;

  /// No description provided for @prayerSetupShort.
  ///
  /// In en, this message translates to:
  /// **'Choose your location to see today\'s prayer times.'**
  String get prayerSetupShort;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @chooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get chooseCity;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchCity;

  /// No description provided for @citySourceNote.
  ///
  /// In en, this message translates to:
  /// **'City list: GeoNames (CC BY 4.0). Works offline.'**
  String get citySourceNote;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @chooseCalculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose a calculation method'**
  String get chooseCalculationMethod;

  /// No description provided for @chooseMethodHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the method used by your local mosque or authority.'**
  String get chooseMethodHint;

  /// No description provided for @noLocationYet.
  ///
  /// In en, this message translates to:
  /// **'No location set'**
  String get noLocationYet;

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calculationMethod;

  /// No description provided for @commonHere.
  ///
  /// In en, this message translates to:
  /// **'Common here'**
  String get commonHere;

  /// No description provided for @calculatedWith.
  ///
  /// In en, this message translates to:
  /// **'Calculated with {method}'**
  String calculatedWith(String method);

  /// No description provided for @timesInZone.
  ///
  /// In en, this message translates to:
  /// **'times in {zone}'**
  String timesInZone(String zone);

  /// No description provided for @asrTitle.
  ///
  /// In en, this message translates to:
  /// **'Asr calculation'**
  String get asrTitle;

  /// No description provided for @asrStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shāfiʿī, Mālikī, Ḥanbalī)'**
  String get asrStandard;

  /// No description provided for @asrHanafi.
  ///
  /// In en, this message translates to:
  /// **'Ḥanafī'**
  String get asrHanafi;

  /// No description provided for @highLatitudeTitle.
  ///
  /// In en, this message translates to:
  /// **'High-latitude rule'**
  String get highLatitudeTitle;

  /// No description provided for @highLatitudeBody.
  ///
  /// In en, this message translates to:
  /// **'Used where twilight lasts all night (far north or south) to keep Fajr and Isha reasonable.'**
  String get highLatitudeBody;

  /// No description provided for @highLatMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle of the night'**
  String get highLatMiddle;

  /// No description provided for @highLatSeventh.
  ///
  /// In en, this message translates to:
  /// **'One-seventh of the night'**
  String get highLatSeventh;

  /// No description provided for @highLatAngle.
  ///
  /// In en, this message translates to:
  /// **'Twilight angle'**
  String get highLatAngle;

  /// No description provided for @adjustmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Fine-tune times'**
  String get adjustmentsTitle;

  /// No description provided for @adjustmentsBody.
  ///
  /// In en, this message translates to:
  /// **'Add or subtract minutes to match your local mosque timetable.'**
  String get adjustmentsBody;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesShort;

  /// No description provided for @daysShort.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get daysShort;

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get decrease;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get increase;

  /// No description provided for @hijriDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Hijri date'**
  String get hijriDateTitle;

  /// No description provided for @hijriAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjust Hijri date'**
  String get hijriAdjustment;

  /// No description provided for @hijriNote.
  ///
  /// In en, this message translates to:
  /// **'Based on the Umm al-Qura calendar. Adjust by a day if your community follows local moon sighting.'**
  String get hijriNote;

  /// No description provided for @prayerNotifications.
  ///
  /// In en, this message translates to:
  /// **'Prayer notifications'**
  String get prayerNotifications;

  /// No description provided for @notificationSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get notificationSound;

  /// No description provided for @notificationSoundBody.
  ///
  /// In en, this message translates to:
  /// **'Play the notification sound (off = silent)'**
  String get notificationSoundBody;

  /// No description provided for @remindBefore.
  ///
  /// In en, this message translates to:
  /// **'Notify'**
  String get remindBefore;

  /// No description provided for @atPrayerTime.
  ///
  /// In en, this message translates to:
  /// **'At prayer time'**
  String get atPrayerTime;

  /// No description provided for @minutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String minutesBefore(int minutes);

  /// No description provided for @alertOnFor.
  ///
  /// In en, this message translates to:
  /// **'{prayer} notification on'**
  String alertOnFor(String prayer);

  /// No description provided for @alertOffFor.
  ///
  /// In en, this message translates to:
  /// **'{prayer} notification off'**
  String alertOffFor(String prayer);

  /// No description provided for @prayerAlertsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get prayerAlertsOff;

  /// No description provided for @notificationPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are turned off for Hidayah in system settings.'**
  String get notificationPermissionDenied;

  /// No description provided for @prayerAccuracyNote.
  ///
  /// In en, this message translates to:
  /// **'Calculated times can differ by a few minutes from local mosque timetables; use “Fine-tune times” to match yours.'**
  String get prayerAccuracyNote;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get nextPrayer;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @inDuration.
  ///
  /// In en, this message translates to:
  /// **'in {time}'**
  String inDuration(String time);

  /// No description provided for @monthlyTimetable.
  ///
  /// In en, this message translates to:
  /// **'Monthly timetable'**
  String get monthlyTimetable;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @dateColumn.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateColumn;

  /// No description provided for @locationServicesOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are off.'**
  String get locationServicesOff;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was not granted. You can choose a city instead.'**
  String get locationDenied;

  /// No description provided for @locationDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Location access is blocked for Hidayah. Allow it in Settings, or choose a city.'**
  String get locationDeniedForever;

  /// No description provided for @locationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Your location could not be determined. Try again outdoors, or choose a city.'**
  String get locationUnavailable;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get openSettings;

  /// No description provided for @qiblaFinder.
  ///
  /// In en, this message translates to:
  /// **'Qibla Finder'**
  String get qiblaFinder;

  /// No description provided for @qiblaNeedsLocation.
  ///
  /// In en, this message translates to:
  /// **'The Qibla direction is calculated from your location. Allow location or choose a city.'**
  String get qiblaNeedsLocation;

  /// No description provided for @qiblaBearing.
  ///
  /// In en, this message translates to:
  /// **'Qibla {degrees}° from true north'**
  String qiblaBearing(String degrees);

  /// No description provided for @distanceToMakkah.
  ///
  /// In en, this message translates to:
  /// **'{km} km to Makkah'**
  String distanceToMakkah(int km);

  /// No description provided for @facingQibla.
  ///
  /// In en, this message translates to:
  /// **'You are facing the Qibla'**
  String get facingQibla;

  /// No description provided for @turnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right {degrees}°'**
  String turnRight(int degrees);

  /// No description provided for @turnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left {degrees}°'**
  String turnLeft(int degrees);

  /// No description provided for @compassStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting the compass…'**
  String get compassStarting;

  /// No description provided for @compassNoTrueNorth.
  ///
  /// In en, this message translates to:
  /// **'The compass cannot find true north yet. Allow location access and calibrate.'**
  String get compassNoTrueNorth;

  /// No description provided for @noCompassSensor.
  ///
  /// In en, this message translates to:
  /// **'This device has no compass sensor. The Qibla is {degrees}° clockwise from true north – use a physical compass or a known landmark.'**
  String noCompassSensor(String degrees);

  /// No description provided for @compassLowAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Compass accuracy is low.'**
  String get compassLowAccuracy;

  /// No description provided for @calibrate.
  ///
  /// In en, this message translates to:
  /// **'Calibrate'**
  String get calibrate;

  /// No description provided for @calibrateCompass.
  ///
  /// In en, this message translates to:
  /// **'Calibrate the compass'**
  String get calibrateCompass;

  /// No description provided for @calibrationSteps.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone and move it in a figure-of-eight a few times, tilting it as you go. Stay away from metal, magnets, speakers and magnetic phone cases.'**
  String get calibrationSteps;

  /// No description provided for @qiblaTips.
  ///
  /// In en, this message translates to:
  /// **'Hold the phone flat. The direction is a great-circle calculation to the Kaaba (21.4225° N, 39.8262° E) and works offline.'**
  String get qiblaTips;

  /// No description provided for @north.
  ///
  /// In en, this message translates to:
  /// **'N'**
  String get north;

  /// No description provided for @east.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get east;

  /// No description provided for @south.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get south;

  /// No description provided for @west.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get west;

  /// No description provided for @remindersTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get remindersTitle;

  /// No description provided for @newReminder.
  ///
  /// In en, this message translates to:
  /// **'New reminder'**
  String get newReminder;

  /// No description provided for @editReminder.
  ///
  /// In en, this message translates to:
  /// **'Edit reminder'**
  String get editReminder;

  /// No description provided for @remindersEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add reminders for Quran reading, duas or memorisation.'**
  String get remindersEmpty;

  /// No description provided for @reminderQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran reading'**
  String get reminderQuran;

  /// No description provided for @reminderDua.
  ///
  /// In en, this message translates to:
  /// **'Daily dua'**
  String get reminderDua;

  /// No description provided for @reminderMemorization.
  ///
  /// In en, this message translates to:
  /// **'Memorisation'**
  String get reminderMemorization;

  /// No description provided for @reminderVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get reminderVerse;

  /// No description provided for @reminderCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get reminderCustom;

  /// No description provided for @reminderTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get reminderTitleLabel;

  /// No description provided for @reminderMessageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get reminderMessageLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @repeatLabel.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeatLabel;

  /// No description provided for @everyDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get everyDay;

  /// No description provided for @someDays.
  ///
  /// In en, this message translates to:
  /// **'Some days'**
  String get someDays;

  /// No description provided for @once.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get once;

  /// No description provided for @remindMeToRead.
  ///
  /// In en, this message translates to:
  /// **'Remind me to read this'**
  String get remindMeToRead;

  /// No description provided for @readVerseReminder.
  ///
  /// In en, this message translates to:
  /// **'Read {reference}'**
  String readVerseReminder(String reference);

  /// No description provided for @snoozeMinutes.
  ///
  /// In en, this message translates to:
  /// **'Snooze {minutes} min'**
  String snoozeMinutes(int minutes);

  /// No description provided for @notificationPrayerTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for {prayer}'**
  String notificationPrayerTitle(String prayer);

  /// No description provided for @notificationPrayerBody.
  ///
  /// In en, this message translates to:
  /// **'{prayer} has begun in {place}'**
  String notificationPrayerBody(String prayer, String place);

  /// No description provided for @notificationPrayerSoon.
  ///
  /// In en, this message translates to:
  /// **'{prayer} begins in {minutes} minutes'**
  String notificationPrayerSoon(String prayer, int minutes);

  /// No description provided for @newDua.
  ///
  /// In en, this message translates to:
  /// **'New dua'**
  String get newDua;

  /// No description provided for @editDua.
  ///
  /// In en, this message translates to:
  /// **'Edit dua'**
  String get editDua;

  /// No description provided for @duaDiaryIntro.
  ///
  /// In en, this message translates to:
  /// **'Your private space for personal duas. Everything stays on this device.'**
  String get duaDiaryIntro;

  /// No description provided for @duaCounts.
  ///
  /// In en, this message translates to:
  /// **'{total} duas · {answered} answered'**
  String duaCounts(int total, int answered);

  /// No description provided for @searchDuas.
  ///
  /// In en, this message translates to:
  /// **'Search your duas'**
  String get searchDuas;

  /// No description provided for @duaEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write your first dua.'**
  String get duaEmpty;

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches.'**
  String get noMatches;

  /// No description provided for @duaTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get duaTitleLabel;

  /// No description provided for @duaTextLabel.
  ///
  /// In en, this message translates to:
  /// **'Your dua'**
  String get duaTextLabel;

  /// No description provided for @duaTextHint.
  ///
  /// In en, this message translates to:
  /// **'Write it in any language'**
  String get duaTextHint;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @duaCatFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get duaCatFamily;

  /// No description provided for @duaCatHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get duaCatHealth;

  /// No description provided for @duaCatKnowledge.
  ///
  /// In en, this message translates to:
  /// **'Knowledge'**
  String get duaCatKnowledge;

  /// No description provided for @duaCatWork.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get duaCatWork;

  /// No description provided for @duaCatProtection.
  ///
  /// In en, this message translates to:
  /// **'Protection'**
  String get duaCatProtection;

  /// No description provided for @duaCatGratitude.
  ///
  /// In en, this message translates to:
  /// **'Gratitude'**
  String get duaCatGratitude;

  /// No description provided for @duaCatPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get duaCatPersonal;

  /// No description provided for @markImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get markImportant;

  /// No description provided for @markAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get markAnswered;

  /// No description provided for @answered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get answered;

  /// No description provided for @unanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get unanswered;

  /// No description provided for @privateNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Private notes'**
  String get privateNotesLabel;

  /// No description provided for @storedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Stored only on this device.'**
  String get storedOnDevice;

  /// No description provided for @deleteDuaTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this dua?'**
  String get deleteDuaTitle;

  /// No description provided for @deleteEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get deleteEntryTitle;

  /// No description provided for @cannotUndo.
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get cannotUndo;

  /// No description provided for @itemMissing.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get itemMissing;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get filterActive;

  /// No description provided for @filterAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get filterAnswered;

  /// No description provided for @filterImportant.
  ///
  /// In en, this message translates to:
  /// **'Important'**
  String get filterImportant;

  /// No description provided for @filterQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get filterQuestions;

  /// No description provided for @filterUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get filterUnanswered;

  /// No description provided for @filterNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get filterNotes;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions & Notes'**
  String get notesTitle;

  /// No description provided for @notesDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Record questions and what you learn. Hidayah never generates religious answers: write answers you received from qualified scholars and note the reference.'**
  String get notesDisclaimer;

  /// No description provided for @searchNotes.
  ///
  /// In en, this message translates to:
  /// **'Search questions and notes'**
  String get searchNotes;

  /// No description provided for @notesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add a question to ask a scholar, or a note from a lesson.'**
  String get notesEmpty;

  /// No description provided for @newEntry.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editEntry;

  /// No description provided for @kindQuestion.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get kindQuestion;

  /// No description provided for @kindNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get kindNote;

  /// No description provided for @questionLabel.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get questionLabel;

  /// No description provided for @questionDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get questionDetailsLabel;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @noteBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteBodyLabel;

  /// No description provided for @referencesLabel.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get referencesLabel;

  /// No description provided for @referencesHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Surah, verse, hadith number, book, scholar'**
  String get referencesHint;

  /// No description provided for @answerLabel.
  ///
  /// In en, this message translates to:
  /// **'Answer received'**
  String get answerLabel;

  /// No description provided for @answerHint.
  ///
  /// In en, this message translates to:
  /// **'Who answered, and their evidence'**
  String get answerHint;

  /// No description provided for @noteCatSalah.
  ///
  /// In en, this message translates to:
  /// **'Salah'**
  String get noteCatSalah;

  /// No description provided for @noteCatQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran understanding'**
  String get noteCatQuran;

  /// No description provided for @noteCatHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith clarification'**
  String get noteCatHadith;

  /// No description provided for @noteCatHistory.
  ///
  /// In en, this message translates to:
  /// **'Islamic history'**
  String get noteCatHistory;

  /// No description provided for @noteCatDaily.
  ///
  /// In en, this message translates to:
  /// **'Daily learning'**
  String get noteCatDaily;

  /// No description provided for @noteCatOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get noteCatOther;

  /// No description provided for @privacyLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Lock Dua Diary & Notes'**
  String get privacyLockTitle;

  /// No description provided for @privacyLockBody.
  ///
  /// In en, this message translates to:
  /// **'Require Face ID, fingerprint or device passcode'**
  String get privacyLockBody;

  /// No description provided for @privacyLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock on this device to use this.'**
  String get privacyLockUnavailable;

  /// No description provided for @privateSpaceLocked.
  ///
  /// In en, this message translates to:
  /// **'Your Dua Diary and Notes are locked.'**
  String get privateSpaceLocked;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @unlockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock your private Dua Diary and Notes'**
  String get unlockReason;

  /// No description provided for @sourcePrayerData.
  ///
  /// In en, this message translates to:
  /// **'Prayer times, calendar & places'**
  String get sourcePrayerData;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addNote;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNote;

  /// No description provided for @removeBookmark.
  ///
  /// In en, this message translates to:
  /// **'Remove bookmark'**
  String get removeBookmark;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get copyText;

  /// No description provided for @openInReader.
  ///
  /// In en, this message translates to:
  /// **'Open in the Quran reader'**
  String get openInReader;

  /// No description provided for @listenFromStart.
  ///
  /// In en, this message translates to:
  /// **'Listen from the start'**
  String get listenFromStart;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageTamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get languageTamil;

  /// No description provided for @arabicTextSize.
  ///
  /// In en, this message translates to:
  /// **'Arabic text size'**
  String get arabicTextSize;

  /// No description provided for @translatorNotNamed.
  ///
  /// In en, this message translates to:
  /// **'translator not named in the source'**
  String get translatorNotNamed;

  /// No description provided for @matchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String matchCount(int count);

  /// No description provided for @topMatches.
  ///
  /// In en, this message translates to:
  /// **'Top {count} matches'**
  String topMatches(int count);

  /// No description provided for @dailyHadith.
  ///
  /// In en, this message translates to:
  /// **'Daily Hadith'**
  String get dailyHadith;

  /// No description provided for @hadithPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the Hadith collections. This happens once.'**
  String get hadithPreparing;

  /// No description provided for @hadithSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search hadith or a number (e.g. Bukhari 1)'**
  String get hadithSearchHint;

  /// No description provided for @hadithSearchTips.
  ///
  /// In en, this message translates to:
  /// **'Search words in Arabic, English or Tamil, or a reference such as \"Bukhari 1\" or \"Muslim 8a\".'**
  String get hadithSearchTips;

  /// No description provided for @hadithCollectionStats.
  ///
  /// In en, this message translates to:
  /// **'{hadiths} hadith · {books} books'**
  String hadithCollectionStats(int hadiths, int books);

  /// No description provided for @hadithTranslatorLine.
  ///
  /// In en, this message translates to:
  /// **'English translation: {name}'**
  String hadithTranslatorLine(String name);

  /// No description provided for @hadithCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hadith} other{{count} hadith}}'**
  String hadithCount(int count);

  /// No description provided for @hadithSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved hadith'**
  String get hadithSaved;

  /// No description provided for @hadithSavedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Bookmarks and notes appear here} =1{1 saved} other{{count} saved}}'**
  String hadithSavedCount(int count);

  /// No description provided for @hadithSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Bookmark a hadith or add a note to it and it will appear here.'**
  String get hadithSavedEmpty;

  /// No description provided for @hadithSourceSummary.
  ///
  /// In en, this message translates to:
  /// **'Texts from {source}. Open the menu on any hadith for its full reference and translators.'**
  String hadithSourceSummary(String source);

  /// No description provided for @hadithIntroduction.
  ///
  /// In en, this message translates to:
  /// **'Introduction'**
  String get hadithIntroduction;

  /// No description provided for @hadithEditionNumber.
  ///
  /// In en, this message translates to:
  /// **'edition no. {number}'**
  String hadithEditionNumber(String number);

  /// No description provided for @hadithInBook.
  ///
  /// In en, this message translates to:
  /// **'Book {book}, Hadith {hadith}'**
  String hadithInBook(int book, int hadith);

  /// No description provided for @hadithNoBookReference.
  ///
  /// In en, this message translates to:
  /// **'The source gives no in-book reference'**
  String get hadithNoBookReference;

  /// No description provided for @hadithArabicMissing.
  ///
  /// In en, this message translates to:
  /// **'The source edition has no Arabic text for this entry.'**
  String get hadithArabicMissing;

  /// No description provided for @hadithTranslationMissing.
  ///
  /// In en, this message translates to:
  /// **'Not available for this hadith in the source edition.'**
  String get hadithTranslationMissing;

  /// No description provided for @hadithTranslationLabel.
  ///
  /// In en, this message translates to:
  /// **'{language} translation · {translator}'**
  String hadithTranslationLabel(String language, String translator);

  /// No description provided for @hadithDisplayOptions.
  ///
  /// In en, this message translates to:
  /// **'Display'**
  String get hadithDisplayOptions;

  /// No description provided for @hadithReferenceInfo.
  ///
  /// In en, this message translates to:
  /// **'Reference information'**
  String get hadithReferenceInfo;

  /// No description provided for @hadithNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get hadithNoteTitle;

  /// No description provided for @hadithNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Private to this device'**
  String get hadithNoteHint;

  /// No description provided for @hadithCollection.
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get hadithCollection;

  /// No description provided for @hadithReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get hadithReference;

  /// No description provided for @hadithNumbering.
  ///
  /// In en, this message translates to:
  /// **'Numbering'**
  String get hadithNumbering;

  /// No description provided for @hadithNumberingAbdulBaqi.
  ///
  /// In en, this message translates to:
  /// **'Muhammad Fuad Abd al-Baqi (narrations under one number are lettered a, b, c…)'**
  String get hadithNumberingAbdulBaqi;

  /// No description provided for @hadithBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get hadithBook;

  /// No description provided for @hadithInBookLabel.
  ///
  /// In en, this message translates to:
  /// **'In-book reference'**
  String get hadithInBookLabel;

  /// No description provided for @hadithEditionNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Edition number'**
  String get hadithEditionNumberLabel;

  /// No description provided for @hadithTranslators.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get hadithTranslators;

  /// No description provided for @hadithSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get hadithSource;

  /// No description provided for @hadithSourceCommit.
  ///
  /// In en, this message translates to:
  /// **'Version {commit}'**
  String hadithSourceCommit(String commit);

  /// No description provided for @hadithSourceNote.
  ///
  /// In en, this message translates to:
  /// **'Texts are shown exactly as in the source edition. Gaps in the source (missing Tamil, missing references) are shown as gaps, never filled in.'**
  String get hadithSourceNote;

  /// No description provided for @hadithShareTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation – {names}'**
  String hadithShareTranslation(String names);

  /// No description provided for @hadithShareSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source} · Shared from Hidayah'**
  String hadithShareSource(String source);

  /// No description provided for @contentPendingReview.
  ///
  /// In en, this message translates to:
  /// **'These lessons were prepared for Hidayah and are awaiting review by a qualified teacher. Quranic text and examples come from the app\'s verified Quran data.'**
  String get contentPendingReview;

  /// No description provided for @levelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get levelBeginner;

  /// No description provided for @levelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get levelIntermediate;

  /// No description provided for @levelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get levelAdvanced;

  /// No description provided for @learningProgressTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning progress'**
  String get learningProgressTitle;

  /// No description provided for @learnedToday.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing studied yet today} =1{1 item today} other{{count} items today}}'**
  String learnedToday(int count);

  /// No description provided for @learningStreak.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{No streak yet} =1{1-day streak} other{{days}-day streak}}'**
  String learningStreak(int days);

  /// No description provided for @learnedTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} learned'**
  String learnedTotal(int count);

  /// No description provided for @progressOf.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String progressOf(int done, int total);

  /// No description provided for @lessonsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons studied'**
  String lessonsProgress(int done, int total);

  /// No description provided for @markStudied.
  ///
  /// In en, this message translates to:
  /// **'Mark as studied'**
  String get markStudied;

  /// No description provided for @markedStudied.
  ///
  /// In en, this message translates to:
  /// **'Studied'**
  String get markedStudied;

  /// No description provided for @markLearned.
  ///
  /// In en, this message translates to:
  /// **'Mark as learned'**
  String get markLearned;

  /// No description provided for @markedLearned.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get markedLearned;

  /// No description provided for @markRead.
  ///
  /// In en, this message translates to:
  /// **'I have read this'**
  String get markRead;

  /// No description provided for @markedRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get markedRead;

  /// No description provided for @notTriedYet.
  ///
  /// In en, this message translates to:
  /// **'Not tried yet'**
  String get notTriedYet;

  /// No description provided for @bestScore.
  ///
  /// In en, this message translates to:
  /// **'Best {percent}%'**
  String bestScore(int percent);

  /// No description provided for @quizScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} / {total} correct'**
  String quizScore(int correct, int total);

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {total}'**
  String questionOf(int n, int total);

  /// No description provided for @answerCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct.'**
  String get answerCorrect;

  /// No description provided for @answerWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite – the answer is {answer}.'**
  String answerWrong(String answer);

  /// No description provided for @nextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextQuestion;

  /// No description provided for @seeScore.
  ///
  /// In en, this message translates to:
  /// **'See score'**
  String get seeScore;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @quizUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No questions are available for this practice.'**
  String get quizUnavailable;

  /// No description provided for @exampleVerse.
  ///
  /// In en, this message translates to:
  /// **'Example'**
  String get exampleVerse;

  /// No description provided for @quranExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples from the Quran'**
  String get quranExamples;

  /// No description provided for @quranExamplesNote.
  ///
  /// In en, this message translates to:
  /// **'Coloured letters show where the rule applies, from the cpfair/quran-tajweed annotations of the Tanzil text. Tap play to hear the verse recited.'**
  String get quranExamplesNote;

  /// No description provided for @practiceThisRule.
  ///
  /// In en, this message translates to:
  /// **'Practise this rule'**
  String get practiceThisRule;

  /// No description provided for @practiceAllRules.
  ///
  /// In en, this message translates to:
  /// **'Practise all rules'**
  String get practiceAllRules;

  /// No description provided for @tajweedPractice.
  ///
  /// In en, this message translates to:
  /// **'Tajweed practice'**
  String get tajweedPractice;

  /// No description provided for @whichRuleApplies.
  ///
  /// In en, this message translates to:
  /// **'Which rule applies to the highlighted letters?'**
  String get whichRuleApplies;

  /// No description provided for @coachAlphabet.
  ///
  /// In en, this message translates to:
  /// **'Arabic alphabet'**
  String get coachAlphabet;

  /// No description provided for @coachHarakat.
  ///
  /// In en, this message translates to:
  /// **'Harakat (vowel marks)'**
  String get coachHarakat;

  /// No description provided for @coachJoining.
  ///
  /// In en, this message translates to:
  /// **'Letter joining'**
  String get coachJoining;

  /// No description provided for @coachReading.
  ///
  /// In en, this message translates to:
  /// **'Reading practice'**
  String get coachReading;

  /// No description provided for @coachVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Quranic vocabulary'**
  String get coachVocabulary;

  /// No description provided for @quizLetters.
  ///
  /// In en, this message translates to:
  /// **'Letter quiz'**
  String get quizLetters;

  /// No description provided for @quizHarakat.
  ///
  /// In en, this message translates to:
  /// **'Harakat quiz'**
  String get quizHarakat;

  /// No description provided for @quizVocabulary.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary quiz'**
  String get quizVocabulary;

  /// No description provided for @quizWhichLetter.
  ///
  /// In en, this message translates to:
  /// **'Which letter is this?'**
  String get quizWhichLetter;

  /// No description provided for @quizHowRead.
  ///
  /// In en, this message translates to:
  /// **'How is this read?'**
  String get quizHowRead;

  /// No description provided for @quizWordMeaning.
  ///
  /// In en, this message translates to:
  /// **'What does this word mean?'**
  String get quizWordMeaning;

  /// No description provided for @coachAudioNote.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation is real recitation: Quran.com\'s word-by-word recordings for every word, letter example and vowel example, and the verse recitation for whole verses. A word downloads the first time you hear it and then plays offline. Letters are taught through Quran words rather than separate letter recordings.'**
  String get coachAudioNote;

  /// No description provided for @letterSound.
  ///
  /// In en, this message translates to:
  /// **'Sound: {sound}'**
  String letterSound(String sound);

  /// No description provided for @letterMakhraj.
  ///
  /// In en, this message translates to:
  /// **'Pronounced from: {place}'**
  String letterMakhraj(String place);

  /// No description provided for @makhrajJawf.
  ///
  /// In en, this message translates to:
  /// **'the open space of the mouth (al-jawf)'**
  String get makhrajJawf;

  /// No description provided for @makhrajThroat.
  ///
  /// In en, this message translates to:
  /// **'the throat (al-halq)'**
  String get makhrajThroat;

  /// No description provided for @makhrajTongue.
  ///
  /// In en, this message translates to:
  /// **'the tongue (al-lisan)'**
  String get makhrajTongue;

  /// No description provided for @makhrajLips.
  ///
  /// In en, this message translates to:
  /// **'the lips (ash-shafatan)'**
  String get makhrajLips;

  /// No description provided for @letterForms.
  ///
  /// In en, this message translates to:
  /// **'Forms'**
  String get letterForms;

  /// No description provided for @formIsolated.
  ///
  /// In en, this message translates to:
  /// **'Alone'**
  String get formIsolated;

  /// No description provided for @formInitial.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get formInitial;

  /// No description provided for @formMedial.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get formMedial;

  /// No description provided for @formFinal.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get formFinal;

  /// No description provided for @letterNonConnector.
  ///
  /// In en, this message translates to:
  /// **'This letter never joins to the letter after it, so the next letter takes its starting form.'**
  String get letterNonConnector;

  /// No description provided for @withHarakat.
  ///
  /// In en, this message translates to:
  /// **'With harakat'**
  String get withHarakat;

  /// No description provided for @hearLetterName.
  ///
  /// In en, this message translates to:
  /// **'Hear its name recited ({verse})'**
  String hearLetterName(String verse);

  /// No description provided for @joiningIntro.
  ///
  /// In en, this message translates to:
  /// **'Most letters join to the letters on both sides and change shape: a start, middle and end form, as well as the form written alone.'**
  String get joiningIntro;

  /// No description provided for @joiningNonConnectors.
  ///
  /// In en, this message translates to:
  /// **'Six letters join only to the letter before them:'**
  String get joiningNonConnectors;

  /// No description provided for @joiningExercise.
  ///
  /// In en, this message translates to:
  /// **'Join the letters – words from the Quran'**
  String get joiningExercise;

  /// No description provided for @showJoined.
  ///
  /// In en, this message translates to:
  /// **'Show the word'**
  String get showJoined;

  /// No description provided for @wordOccurrences.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Once in the Quran as a separate word} other{{count} times in the Quran as a separate word}}'**
  String wordOccurrences(int count);

  /// No description provided for @readingIntro.
  ///
  /// In en, this message translates to:
  /// **'Read each verse yourself first, then listen to the recitation to check your reading.'**
  String get readingIntro;

  /// No description provided for @readingSteps.
  ///
  /// In en, this message translates to:
  /// **'Read slowly, then tap play on each verse to compare with the reciter.'**
  String get readingSteps;

  /// No description provided for @showMeaning.
  ///
  /// In en, this message translates to:
  /// **'Show meaning'**
  String get showMeaning;

  /// No description provided for @vocabularyIntro.
  ///
  /// In en, this message translates to:
  /// **'Common words of the Quran. The count and the example verse are read from the Quran text; tap a word to see it in its verse.'**
  String get vocabularyIntro;

  /// No description provided for @bayanTopics.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get bayanTopics;

  /// No description provided for @bayanSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved for later & bookmarks'**
  String get bayanSaved;

  /// No description provided for @bayanLectures.
  ///
  /// In en, this message translates to:
  /// **'Lectures'**
  String get bayanLectures;

  /// No description provided for @bayanSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search topics and lectures'**
  String get bayanSearchHint;

  /// No description provided for @bayanAddLecture.
  ///
  /// In en, this message translates to:
  /// **'Add lecture'**
  String get bayanAddLecture;

  /// No description provided for @bayanProviderNote.
  ///
  /// In en, this message translates to:
  /// **'Hidayah does not bundle or generate lectures. Add talks from scholars you trust; lectures from verified educational providers can be connected in a later update.'**
  String get bayanProviderNote;

  /// No description provided for @bayanSaveTopic.
  ///
  /// In en, this message translates to:
  /// **'Save topic'**
  String get bayanSaveTopic;

  /// No description provided for @bayanUnsaveTopic.
  ///
  /// In en, this message translates to:
  /// **'Remove saved topic'**
  String get bayanUnsaveTopic;

  /// No description provided for @bayanNoLectures.
  ///
  /// In en, this message translates to:
  /// **'No lectures saved for this topic yet.'**
  String get bayanNoLectures;

  /// No description provided for @bayanReadingMaterials.
  ///
  /// In en, this message translates to:
  /// **'Reading from the Quran'**
  String get bayanReadingMaterials;

  /// No description provided for @bayanRelatedHadith.
  ///
  /// In en, this message translates to:
  /// **'Related hadith'**
  String get bayanRelatedHadith;

  /// No description provided for @bayanAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get bayanAudio;

  /// No description provided for @bayanVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get bayanVideo;

  /// No description provided for @bayanReading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get bayanReading;

  /// No description provided for @bayanOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get bayanOpen;

  /// No description provided for @bayanCannotOpen.
  ///
  /// In en, this message translates to:
  /// **'This link could not be opened.'**
  String get bayanCannotOpen;

  /// No description provided for @bayanPlaybackError.
  ///
  /// In en, this message translates to:
  /// **'Could not play'**
  String get bayanPlaybackError;

  /// No description provided for @bayanSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker (optional)'**
  String get bayanSpeaker;

  /// No description provided for @bayanLink.
  ///
  /// In en, this message translates to:
  /// **'Link (optional)'**
  String get bayanLink;

  /// No description provided for @bayanLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a web link starting with https://'**
  String get bayanLinkInvalid;

  /// No description provided for @bayanTopic.
  ///
  /// In en, this message translates to:
  /// **'Topic'**
  String get bayanTopic;

  /// No description provided for @bayanNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get bayanNotes;

  /// No description provided for @bayanSaveForLater.
  ///
  /// In en, this message translates to:
  /// **'Save for later'**
  String get bayanSaveForLater;

  /// No description provided for @bayanVerifyNote.
  ///
  /// In en, this message translates to:
  /// **'Add lectures from qualified, trusted scholars. Your library stays on this device.'**
  String get bayanVerifyNote;

  /// No description provided for @sourceHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get sourceHadith;

  /// No description provided for @sourceLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning content'**
  String get sourceLearning;

  /// No description provided for @bayanPlay.
  ///
  /// In en, this message translates to:
  /// **'Play lecture'**
  String get bayanPlay;

  /// No description provided for @dailyInspiration.
  ///
  /// In en, this message translates to:
  /// **'Daily inspiration'**
  String get dailyInspiration;

  /// No description provided for @dailyVerse.
  ///
  /// In en, this message translates to:
  /// **'Verse'**
  String get dailyVerse;

  /// No description provided for @dailyDua.
  ///
  /// In en, this message translates to:
  /// **'Dua'**
  String get dailyDua;

  /// No description provided for @todayProgress.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayProgress;

  /// No description provided for @statVersesToday.
  ///
  /// In en, this message translates to:
  /// **'verses read'**
  String get statVersesToday;

  /// No description provided for @statMinutesToday.
  ///
  /// In en, this message translates to:
  /// **'minutes reading'**
  String get statMinutesToday;

  /// No description provided for @statReadingStreak.
  ///
  /// In en, this message translates to:
  /// **'day streak'**
  String get statReadingStreak;

  /// No description provided for @pronounce.
  ///
  /// In en, this message translates to:
  /// **'Hear pronunciation'**
  String get pronounce;

  /// No description provided for @pronunciationOffline.
  ///
  /// In en, this message translates to:
  /// **'Connect to the internet the first time you hear a word; after that it plays offline.'**
  String get pronunciationOffline;

  /// No description provided for @wordFromVerse.
  ///
  /// In en, this message translates to:
  /// **'Recited word from {verse}'**
  String wordFromVerse(String verse);

  /// No description provided for @hearWord.
  ///
  /// In en, this message translates to:
  /// **'Hear {word}'**
  String hearWord(String word);

  /// No description provided for @hearInWord.
  ///
  /// In en, this message translates to:
  /// **'Hear it in a Quran word'**
  String get hearInWord;

  /// No description provided for @wordByWord.
  ///
  /// In en, this message translates to:
  /// **'Word by word'**
  String get wordByWord;

  /// No description provided for @wordByWordHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to hear it on its own'**
  String get wordByWordHint;

  /// No description provided for @sourceWordAudio.
  ///
  /// In en, this message translates to:
  /// **'Word-by-word recitation'**
  String get sourceWordAudio;

  /// No description provided for @guideOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get guideOff;

  /// No description provided for @guideTamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil script'**
  String get guideTamil;

  /// No description provided for @guideTanglish.
  ///
  /// In en, this message translates to:
  /// **'Tanglish (English letters)'**
  String get guideTanglish;

  /// No description provided for @guideBoth.
  ///
  /// In en, this message translates to:
  /// **'Tamil and Tanglish'**
  String get guideBoth;

  /// No description provided for @pronunciationGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation guide'**
  String get pronunciationGuideTitle;

  /// No description provided for @pronunciationGuideExample.
  ///
  /// In en, this message translates to:
  /// **'e.g. {example}'**
  String pronunciationGuideExample(String example);

  /// No description provided for @pronunciationGuideBody.
  ///
  /// In en, this message translates to:
  /// **'Shown under Arabic letters, words and verses to help you read them aloud. It follows Quran.com\'s word transliteration. Tamil and English letters cannot show every Arabic sound exactly, so always read from the Arabic and listen to the recitation.'**
  String get pronunciationGuideBody;

  /// No description provided for @sayLetterName.
  ///
  /// In en, this message translates to:
  /// **'Say \"{name}\"'**
  String sayLetterName(String name);

  /// No description provided for @noArabicVoice.
  ///
  /// In en, this message translates to:
  /// **'This device has no Arabic voice. Add one in your phone\'s text-to-speech settings.'**
  String get noArabicVoice;

  /// No description provided for @deviceVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'The letter name is spoken by your phone\'s voice. For exact pronunciation, listen to the recited word below and check with a teacher.'**
  String get deviceVoiceNote;

  /// Button on the Qibla screen in the browser: asks the user to allow motion sensors (needed by Safari).
  ///
  /// In en, this message translates to:
  /// **'Enable compass'**
  String get enableCompass;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
