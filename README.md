# Hidayah – Your Path to Guidance

Flutter app (Android, iOS and the web) for Quran reading, learning and daily Islamic practice.
Package ID: `com.hidayah.quran`. Web app: **https://quran.aruran.in** (installable PWA).

## Status
**Phase 6 – Finalisation: complete.** Release steps, store forms and the offline table are in [docs/RELEASE.md](docs/RELEASE.md). It includes:
- **Dashboard gaps from the brief, now filled:**
  - Daily Inspiration (verse, hadith, Quranic dua).
  - Today card: verses read, minutes reading, reading streak, learning progress.
  - Quran search by topic.
- **Reading statistics:** time counts only while the reader is open and in use. A verse counts as read only if it stays on screen across two 5-second checks.
- **Performance:**
  - Learning queries are cached.
  - Tajweed practice generation is 9× faster.
  - Query time budgets are tested on the real data (`test/performance`).
- **Battery:** the prayer countdown and Qibla compass pause when off screen or in the background (tested).
- **Tablets:** content is limited to a centred 900 px column on wide screens.
- **Accessibility:** 78 automated checks (tap targets, labels, WCAG contrast in light, dark and sepia) plus every main screen at 2× text in English and Tamil. The gold text and the muted sepia text were darkened to reach WCAG AA.
- **Release readiness:**
  - Android release signing via `key.properties`.
  - A resource keep rule. It fixes a real bug: release builds removed the notification icon.
  - iOS privacy manifest and export-compliance key.
  - On-device error logging and a startup-failure screen with retry.
- **End to end:** an integration test runs the real app on the iOS simulator (`integration_test/`).

**Phase 5 – Learning: complete.** It includes:
- **Hadith (Sahih al-Bukhari and Sahih Muslim):**
  - Arabic original, with English (Muhsin Khan / Abdul Hamid Siddiqui) and Tamil translations.
  - Browse by book, search in three languages or by reference ("Bukhari 1", "Muslim 8a"), bookmarks, private notes, share/copy with full reference and translators, a reference-information sheet, and a Daily Hadith on the dashboard.
  - Numbering is kept as in the source: Bukhari's standard numbers, Muslim by Fuad Abd al-Baqi (8.01 → 8a), plus book and in-book references.
- **Tajweed Rules:** 12 lessons (Noon Sakinah & Tanween, Izhar, Idgham, Iqlab, Ikhfa, Meem Sakinah, Ghunnah, Qalqalah, Madd, Lam Shamsiyyah/Qamariyyah, Makharij, Sifaat), each with the Arabic name and English and Tamil explanations.
  - Examples are real verses with the rule's letters coloured, playable with recitation.
  - Practice quizzes ask "which rule applies?" on real annotated verses.
- **Arabic Coach (beginner, intermediate, advanced):**
  - Alphabet with letter forms, articulation area and vowel drills. Where the Quran recites a letter's name (the letters that open some surahs), that verse can be played.
  - Harakat, letter joining using real Quran words, and reading exercises with recitation.
  - 68 high-frequency Quranic words; each one's count and example verse are computed from the Quran text.
  - Letter, harakat and vocabulary quizzes, with daily progress and streaks.
- **Bayan Topics:** the 10 categories from the brief, each with a description, Quran readings and related-hadith search.
  - A personal lecture library: audio played in-app, video and reading links opened externally; save for later, bookmarks and search.
  - No lectures are bundled or generated. A `BayanSource` interface leaves room for a verified provider later.
- **Content review:** Tajweed, Arabic Coach and Bayan texts are marked `reviewStatus: pending` and show a notice until a qualified teacher approves them. Set `"reviewStatus": "reviewed"` in `assets/data/learning/*.json` after review.

**Phase 4 – Daily Islamic Tools: complete.** It includes:
- **Prayer times:**
  - Calculated with the Adhan library: 12 calculation methods, standard or Hanafi Asr, high-latitude rules, per-prayer minute adjustments.
  - Times are shown in the location's own timezone.
  - Live countdown to the next prayer, today's schedule and a monthly timetable with Hijri dates.
  - No times are shown until both a location and a method are set. A method commonly used in the user's country is suggested, and the user can change it.
- **Location:** GPS, named offline after the nearest major city, or a manual search across 34,208 GeoNames cities.
- **Hijri date:** Umm al-Qura calendar with a ±2 day adjustment for local moon sighting.
- **Qibla Finder:**
  - Great-circle bearing to the Kaaba and a live compass corrected to true north (Android uses `GeomagneticField`).
  - Turn guidance, an alignment cue with haptics, and calibration help with a figure-of-eight animation.
  - Low-accuracy warnings, and an honest fallback on devices without a compass sensor. Works offline.
- **Notifications:**
  - Per-prayer alerts (at the time or 5–30 minutes before; with sound or silent), plus custom reminders (Quran, dua, memorisation, verse, custom) that repeat daily, on chosen weekdays or once.
  - "Snooze 10 min" action. Tapping a notification opens its screen.
  - The schedule is re-planned on every app open, stays under iOS's limit of 64 pending notifications, and uses exact alarms on Android when the user has allowed them.
- **Dua Diary:** categories, date, private notes, important / answered (with date), search and filters.
- **Questions & Notes:** questions and notes with categories, references, answers recorded from qualified sources, search and filters. The app states that it never generates religious answers.
- **Privacy lock:** optional Face ID, fingerprint or passcode lock for the Dua Diary and Notes; it re-locks when the app goes to the background.

**Phase 3 – Advanced Reading: complete.** It includes:
- **Finger Reading Mode** (touch icon in the reader):
  - One finger: the verse and the word under it are highlighted.
  - Two fingers: scroll.
  - Resting a finger near the top or bottom edge scrolls gently.
  - Large previous / next / exit buttons.
  - Four actions: highlight only, highlight and recite, highlight and show translation, or recite and continue automatically.
  - Five highlight colours, optional word highlight, optional haptic tick.
- **Recitation:**
  - Five EveryAyah reciters, streamed verse by verse.
  - Per-surah offline download, with storage management in Settings.
  - Repeat verse or surah, speed 0.75×–1.5×.
  - The recited verse is highlighted and followed on screen.
- **Tajweed colour-coding:** 18 rules, a legend in Arabic, English and Tamil, Uthmani styles only.
- **Layouts:** verse-by-verse, Mushaf-inspired (continuous Arabic per Madani page, ayah-end markers, framed pages), and Minimal.

**Phase 2 – Quran Core: complete.** It includes:
- **Data:** an offline Quran database (6,236 verses, Uthmani and Simple text, full English and Tamil translations with footnotes).
- **Index:** Surah, Juz (with Hizb quarters), Page (1–604) and Manzil, plus Ruku navigation inside each surah.
- **Reader:**
  - Juz, hizb, page, ruku and sajdah markers on the verses.
  - Previous and next surah.
  - Three Arabic styles: Uthmani · Amiri Quran, Uthmani · Scheherazade, and Naskh with the Simple text.
  - Four translation modes, and adjustable text size, line spacing and verse spacing.
  - Changing settings keeps your place.
- **Search:** surah names, verse references (2:255), juz and page numbers, and Arabic words with or without harakat, English (stemmed) or Tamil. Includes search history.
- **Bookmarks:** collections (create, rename, recolour, delete), single verses or ranges, colours and personal notes.
- **Reading history:** resume from the last position, which also appears on the dashboard.

**Phase 1 – Foundation: complete.** It includes the brand identity, theme (light, dark and sepia), routing, localization (English, Tamil and Arabic UI), and the first-launch introduction:
- Welcome screen.
- Surah Al-ʿAlaq 1–5 with Alafasy recitation and verse highlighting.
- The dua *Rabbi Zidni Ilma*, with its source verse Ta-Ha 20:114.
- "Begin Your Quran Journey".

The introduction can be reopened from Settings → *The first revelation*.

## Run
```bash
flutter pub get
flutter run
flutter test                     # unit, widget and golden tests
flutter analyze
```

## Web app (PWA)
The same Flutter code runs in the browser and installs as an app (Add to Home Screen / Install) at **https://quran.aruran.in**.

```bash
tool/web/build.sh      # flutter build web + service-worker precache list → build/web
tool/web/deploy.sh     # build and deploy to Vercel production (needs `vercel link` once)
```

- **Databases:** SQLite runs as WebAssembly (`web/sqlite3.wasm`, from the [sqlite3 package release](https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.5.2) that matches `pubspec.lock`; update it together with the package). Repositories use the platform-neutral API through `lib/core/services/sql.dart`; `database_files_io.dart` / `database_files_web.dart` open the files.
  - `quran.db` and `hadith.db` are loaded read-only into memory (the Hadith database is unpacked with the browser's `DecompressionStream`).
  - `user.db` (bookmarks, notes, duas, history, progress) is stored in IndexedDB and never leaves the device.
- **Offline:** `web/sw.js` precaches the app, fonts and the Quran database on install; the Hadith database is cached the first time it is opened. `tool/web/finalize_build.dart` writes the file list and a build hash into the worker, so each deploy replaces the old cache. Recitation streams from EveryAyah and needs a connection.
- **URLs:** clean paths (`/quran/2`, `/qibla`, `/prayer`); `web/vercel.json` rewrites every route to `index.html`.
- **Differences from the mobile app:**
  - Recitation streams only; per-surah downloads are hidden.
  - Prayer and reminder notifications are shown while the app or tab is open (browsers cannot schedule them for later).
  - Qibla uses the browser's orientation sensor; Safari asks for permission with an "Enable compass" button. Desktop browsers show the bearing only.
  - The Face ID / fingerprint privacy lock is not available in browsers and is hidden.

## Quran database
```bash
dart run tool/build_quran_db.dart            # uses cached sources in build/quran_sources
dart run tool/build_quran_db.dart --refresh  # re-download sources
```
- **Output:** `assets/db/quran.db` (about 11 MB, SQLite with FTS5) and `assets/db/quran_db.json`.
- **Sources:**
  - Tanzil: Uthmani 1.1, Simple and Simple-Clean texts, plus `quran-data.xml`, which supplies the juz, quarter, manzil, ruku, page and sajdah positions.
  - QuranEnc: `english_saheeh` and `tamil_omar`.
- **Self-checks:** the build aborts on any count or consistency mismatch.
- **Bismillah prefix:** Tanzil prefixes the Bismillah to verse 1 of each surah (except 1 and 9). The build removes it only after checking it letter by letter. At 95:1 and 97:1 Tanzil writes it with an extra shadda, and the build logs these variants.
- **English verse numbers:** a leading "(n)" is stripped from the English text only when n matches the verse number.
- **Copying to the device:** on first launch, or when a new content version ships, the app copies `quran.db` into Application Support and opens it read-only. Personal data lives in a separate `user.db` with append-only migrations, so content updates never touch it.
- **Why there is no drift:** drift's code generator can't resolve against Flutter 3.38's pinned packages, so the app uses `sqlite3` directly. Its build hooks bundle SQLite 3.53 with FTS5 on Android and iOS.

## Tajweed data
`tool/build_quran_db.dart` also downloads cpfair/quran-tajweed (CC BY 4.0, computed annotations for the Hafs recitation).
- **Why remapping is needed:** its character offsets refer to a 2017 copy of the Tanzil Uthmani text.
- **How offsets are mapped** ([tool/tajweed_alignment.dart](tool/tajweed_alignment.dart)): the current text differs only by added tatweel, pause marks, rub el hizb and sajdah signs, plus two known spelling substitutions. Any verse that doesn't align exactly is skipped, so no highlight is ever misplaced.
- **Result:** 6,234 of 6,236 verses are annotated, about 60,000 annotations in all.
- **Rendering:** colouring changes only the colour of text spans. A test checks that the coloured text is identical to the source text.

## Recitation
- **Source:** verse audio is streamed from `https://everyayah.com/data/<reciter>/SSSAAA.mp3`.
- **Downloads** are stored under Application Support at `recitations/<reciter>/`, and downloaded verses play from the device.
- **Audio session:** configured for speech, so recitation plays on iOS even when the silent switch is on.
- **Not yet included:** background / lock-screen playback, and word-by-word audio sync (this needs word timing data).

## Prayer-time verification
`dart run tool/checks/verify_prayer_times.dart` compares our times with the AlAdhan.com API for Chennai (including Hanafi Asr), Colombo, Makkah, London and New York.
- **Result:** within 1 minute, except London's Asr in November at 3 minutes. The two libraries use slightly different astronomical formulas, which shows most at high latitudes.
- **Regression tests:** the Makkah values are pinned as tests.

## Cities
`dart run tool/build_cities.dart` rebuilds `assets/data/cities.tsv` from GeoNames `cities15000` (CC BY 4.0).

## Hadith database
`dart run tool/build_hadith_db.dart` builds `build/hadith/hadith.db` and ships it gzip-compressed as `assets/db/hadith.db.gz` (62 MB → 16 MB). The app unpacks it once, in a background isolate, on first use.

- **Source:** [fawazahmed0/hadith-api](https://github.com/fawazahmed0/hadith-api) (The Unlicense), pinned to one commit. The SHA-256 of every edition file is recorded in the database's `meta` table.
- **Verified at build:** the Arabic, English and Tamil editions agree on every number and reference, and known references are spot-checked (Bukhari 1, Muslim 8a).
- **Only change made to the texts:** the trailing "அத்தியாயம் :" label of the Tamil web source is removed.
- **Gaps in the source are kept as gaps:**
  - The Tamil Sahih Muslim covers only about 35% of hadith.
  - The Tamil editions name no translator.
  - Some entries have no in-book reference. They are listed in the edition's order and labelled as unreferenced.
  - 159 Muslim entries have no Abd al-Baqi number, and Muslim's Introduction has only 3 entries.
  - 196 entries that are blank in every language (8 in Bukhari, 188 in Muslim) are left out; their numbers are recorded in `meta`.
  - Chapter (bab) titles are not in the source.
- **Licences:** the translations remain their translators' work. Confirm rights for Muhsin Khan, Siddiqui and the Tamil translation before release.

## Architecture
Each feature uses Clean Architecture (`data` / `domain` / `presentation`). Riverpod handles state and dependency injection, and go_router handles navigation.

```
lib/
  core/      constants, theme (colors, typography, ReadingPalette), routing, services, l10n
  features/  onboarding, home, settings  (quran, prayer_times, qibla, … arrive in later phases)
  shared/    widgets (BrandLogo, QuranText, TranslationText, LoadingView, pattern)
tool/        content fetch + brand generation scripts
```

## Content integrity
No Quranic text is typed by hand. `tool/fetch_onboarding_content.dart` downloads the content and writes `assets/data/onboarding/al_alaq_intro.json`:

| Content | Source | Licence / action |
|---|---|---|
| Arabic (Uthmani 1.1) | Tanzil Project | CC BY 3.0, verbatim only. Notice shown in About |
| English | QuranEnc `english_saheeh` (Saheeh International) | **Confirm redistribution permission before release** |
| Tamil | QuranEnc `tamil_omar` (Sheikh Omar Sharif) | Check QuranEnc terms |
| Recitation | EveryAyah.com, Mishary Alafasy | **Confirm permission before release** |

`test/features/onboarding/intro_content_integrity_test.dart` guards this data against accidental changes.

The standalone dua wording (Arabic, transliteration and both meanings) is the text supplied in the project brief. The full source verse comes from Tanzil.

## Brand assets
```bash
dart run tool/brand/generate_brand_svgs.dart              # SVG variants
flutter test tool/brand/render_brand_assets_test.dart     # PNGs via Flutter's renderer
dart run flutter_launcher_icons                           # Android + iOS icons
dart run flutter_native_splash:create                     # splash screens
```
- **Symbol:** a pointed arch framing an eight-point star with a single centre point (Tawheed), resting on an open book (the Quran).
- **Variants:** light, dark, mono, app icon, adaptive foreground and monochrome layers, splash, and primary lockups (`assets/brand/png/logo_primary_*.png`).

## Fonts (bundled, SIL OFL 1.1)
- **Quranic Arabic:** Amiri Quran.
- **Interface Arabic:** Noto Naskh Arabic.
- **English:** Noto Sans.
- **Tamil:** Noto Sans Tamil.
- **Second Uthmani font:** Scheherazade New (SIL OFL).
- **Not yet included:** KFGQPC Uthmani Hafs, the Indo-Pak script (it needs the Indo-Pak text edition, not only a font), and page-exact Madani mushaf fonts. Each needs a confirmed licence first.
