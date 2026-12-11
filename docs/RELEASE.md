# Releasing Hidayah

## 1. Before the first release (owner actions)

| Item | Why | Status |
|---|---|---|
| Confirm the licence for the **Saheeh International** English Quran translation (QuranEnc) | Translation copyright | open |
| Confirm **EveryAyah** recitation terms for in-app streaming and downloads | Audio copyright | open |
| Confirm the terms for **Quran.com word transliteration** (used for the Tamil/Tanglish pronunciation guide) | Text licence | open |
| Confirm the terms for **Quran.com word-by-word recitation** (audio.qurancdn.com), used for Arabic Coach pronunciation | Audio copyright | open |
| Confirm the rights to the Hadith translations: **Muhsin Khan** (Bukhari), **Abdul Hamid Siddiqui** (Muslim), and the **Tamil** translations (the source names no translator) | Translation copyright | open |
| Have a qualified teacher review the Tajweed, Arabic Coach and Bayan texts (`assets/data/learning/*.json`), then set `"reviewStatus": "reviewed"` | Religious accuracy; the app shows "pending review" until then | open |
| Create the Android upload key and `android/key.properties` (see `android/key.properties.example`) | Play Store signing | open |
| Apple Developer account, bundle ID `com.hidayah.quran`, signing team in Xcode | App Store | open |
| **Build on Xcode 26 or later.** This machine has Xcode 15.2 (macOS 13), which is too old for App Store uploads and can't deploy to iOS 26 devices | App Store upload | open |

## 2. Build

```bash
flutter test                       # unit, widget, golden, accessibility, performance
flutter test integration_test -d <simulator-or-device-id>
flutter build appbundle --release  # Play Store (.aab)
flutter build apk --release --split-per-abi   # direct installs, ~1/3 the size
flutter build ipa --release        # App Store (on Xcode 26+)
```

Bump `version:` in `pubspec.yaml` (`name+build`) for every store upload.

## 3. Store forms

**Permissions: what each one is for**

| Permission | Platform | Why |
|---|---|---|
| Location (when in use) | both | Prayer times and Qibla for where you are. Optional: a city can be chosen by hand. Never used in the background, never sent anywhere. |
| Notifications | both | Prayer alerts and reminders the user turns on. |
| Exact alarms (`SCHEDULE_EXACT_ALARM`) | Android | Prayer alerts at the exact minute. If not allowed, alerts still arrive, a few minutes late. |
| Receive boot completed | Android | Restore scheduled alerts after a restart. |
| Biometric / Face ID | both | Optional lock for the Dua Diary and Notes. |
| Internet | both | Streaming or downloading recitation and opening Bayan links. Everything else works offline. |

**Data safety / App Privacy:** no account, no analytics, no ads, no tracking, no data collected or shared. Location, bookmarks, history, diary, notes and learning progress stay on the device. iOS: `ios/Runner/PrivacyInfo.xcprivacy`. Export compliance: HTTPS only (`ITSAppUsesNonExemptEncryption = false`).

## 4. Offline behaviour

| Feature | Offline |
|---|---|
| Quran text, translations, Tajweed colours, search, bookmarks, history | yes (bundled) |
| Recitation | downloaded surahs only; streaming needs internet (the player says so) |
| Introduction (Al-ʿAlaq 1–5 audio) | yes (bundled) |
| Prayer times, Hijri date, monthly timetable, city search, GPS naming | yes |
| Qibla | yes (device compass) |
| Notifications and reminders | yes (scheduled on the device) |
| Dua Diary, Notes, privacy lock | yes |
| Hadith (Bukhari, Muslim) and search | yes (bundled, unpacked on first use) |
| Tajweed, Arabic Coach, Bayan topics and readings | yes |
| Bayan lectures (user links) | need internet |

## 5. Verified on the iOS simulator; still to check on real phones

- GPS fix and naming, compass accuracy and calibration on hardware.
- Notification delivery at the exact time (Android exact-alarm permission flow; iOS limit of 64 pending notifications), snooze from the lock screen, after reboot.
- Release-build notifications on Android (the notification icon is protected from resource shrinking by `android/app/src/main/res/raw/keep.xml`).
- Reading with TalkBack / VoiceOver.
- Scrolling smoothness on a low-end Android phone (profile build).
