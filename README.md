# Dinam — Tamil calendar, rebuilt from scratch

An offline Tamil calendar for Android: tithi, nakshatram, panchangam, vratham
wallpapers, shraddha dates and a small jyotish chart — no account, no ads, no
network permission.

This is a from-scratch rebuilt of **Dinam 1.1.1** (original package
`com.visakan.dinam.calendar`, designed, developed and built by Visakan). The
shipped APK was reverse-engineered with REA (JADX + apktool + smali) and every
screen and behaviour was rebuilt in Flutter 3.50.2 / Dart 3.14.2. It is not
affiliated with or endorsed by the original author. See
[`docs/RE-FINDINGS.md`](docs/RE-FINDINGS.md) for the artifact evidence.

| | |
| --- | --- |
| Android package | `app.dinam.calendar` (original: `com.visakan.dinam.calendar`) |
| Version | 1.1.1+3 |
| Stack | Flutter 3.50.2 / Dart 3.14.2; thin Kotlin layer for alarms, receivers, wallpaper and notifications |
| Android | minSdk 26, targetSdk 35, compileSdk 36 |
| Permissions | `SET_WALLPAPER`, `RECEIVE_BOOT_COMPLETED`, `POST_NOTIFICATIONS`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` (≤ API 32) — **no `INTERNET`** |
| Data | Shipped tables, 1950–2100 (tithi, nakshatra, yoga, Moon sign, grahas); all state stays on the device |
| Tests | 43 Dart tests (`flutter test test/`), 1 on-emulator integration flow (30 rendered checkpoint PNGs) |

[![android-e2e](https://github.com/vsriaravindan/dinam/actions/workflows/android-e2e.yml/badge.svg)](https://github.com/vsriaravindan/dinam/actions/workflows/android-e2e.yml)

## Verification

| Check | Result |
| --- | --- |
| `flutter analyze` | 0 issues |
| `flutter test test/` | **43/43 passed** — 26 core, 9 controller, 8 widget tests |
| `flutter build apk --release` | 50.8 MB; sha256 `b9487bf71acdd652b3d13b6ba8f78a49deeb6aef56000d02dad107aabfcd276d` |
| Release manifest | `app.dinam.calendar`, version 1.1.1 (3), minSdk 26, targetSdk 35, **no `INTERNET` permission** |
| CI `unit` job | green — [run 52072674402](https://github.com/vsriaravindan/dinam/actions/runs/52072674402) |
| CI `e2e` job (Android API 34 emulator) | green — [run 52072674402](https://github.com/vsriaravindan/dinam/actions/runs/52072674402); 30 checkpoint captures in [`shots/e2e/`](shots/e2e); real `WallpaperManager` apply + restore; `dinam_state.json` written by the normal app launch (`normal-launch-device-screencap.png`); both daily alarms (`DailyReceiver`, `ChandraAlertReceiver`) registered in `dumpsys alarm` |
| Local emulator smoke (Android 11, release APK) | installed and read: Today tab, panchangam sheet, dark theme and birth-details dialog |

Checkpoint captures from the API 34 emulator run (rendered by the app during
the integration flow, 1080×2400):

| Today | Calendar | Chart | Rasi phala |
| --- | --- | --- | --- |
| ![Today](shots/e2e/01_home_today.png) | ![Calendar](shots/e2e/14_calendar.png) | ![Chart](shots/e2e/25_chart_filled.png) | ![Rasi phala](shots/e2e/27_rasi_phala.png) |

## What is in it

Five bottom tabs, all live:

- **Today** — tonight's tithi at sunset (tap the pill to switch between sunset
  and sunrise), Tamil month and day, nakshatra, the next observance as a tag,
  theme cycle (Auto → Light → Dark), a swipeable lunar-fortnight strip with
  live moon-phase glyphs, the panchangam card (tithi, nakshatram, yoga,
  karana, sunrise, sunset, Rahu kalam, changeable location), and "For you
  today" (Moon sign, tara bala, janma star, weekday lord's direction, number
  and colour, Vimshottari dasha period, Sani/Guru/Rahu transits, printed rasi
  palan word for 2025–2027 with Dinam's own reading after that). The seal
  opens the full panchangam sheet: panchangam, Rahu/Yamagandam/Kuligai kalam,
  Abhijit and the 16-part Gowri panchangam.
- **Vratham** — wallpaper observances. Add one with a preset (Pradosham,
  Skanda Shasti, Ekadasi, Purnima, Amavasya, Sankranti, custom tithis), pick
  a wallpaper and an optional restore image, then enable it. **Apply now** and
  **Restore** call the real Android `WallpaperManager`; a daily 00:10 alarm
  applies the matching observance's wallpaper and puts the previous one back
  when the tithi is over.
- **Calendar** — a month grid with today outlined, past days dimmed,
  Pradosham days tinted, up to two festival glyphs per day, "This month"
  highlights, and a legend sorted by tone (festival, moon, fast, star). Tap
  any day for its full panchangam. Chevon arrows move month by month.
- **Shraddham** — add the date, time (IST) and place of passing; the app
  computes the shraddha date for the current year and any year you ask for
  using the sunrise / aparahna rules (including vriddhi and kshaya fallbacks),
  shows the next occurrence with a countdown ring, and supports edit/remove.
- **Chart** — birth details (date, time IST, place, optional Chandra rasi and
  nakshatra overrides), Chandra sign, next janma nakshatra day ring, Chandra
  Ashtamam windows (the 8th from your Chandra), the Peyarchi table (next sign
  change for eight grahas), the full twelve-rasi phala screen and an About
  screen with a "Clear all my data" action.

Also:

- **Chandra Ashtamam notifications** — a daily 08:00 alarm checks the Moon
  against your natal Moon and notifies the day before and on the day; asks for
  `POST_NOTIFICATIONS` when birth details are saved, like the original.
- **Boot receiver** re-arms both alarms, re-checks the wallpaper and the
  alert.
- **Two palettes** (paper/ink/gold/patina/vermilion/indigo) switched by
  system, light or dark mode, with Instrument Serif for display type.
- **Splash** — crescent mark, bindu, arc, wordmark and credit, animated in
  the app on top of the Android 12+ system splash.

## Exact commands

Prerequisites on this machine: Flutter 3.50.2 on `PATH`, JDK 17, Android SDK
at `$ANDROID_HOME` (platform 36, build-tools 36.1.1).

```bash
cd /home/ubuntu/projects/dinam

flutter pub get
flutter analyze                 # 0 issues
flutter test test/              # 43 unit / controller / widget tests

flutter build apk --debug       # build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release     # build/app/outputs/flutter-apk/app-release.apk

# On a device or emulator (replace the serial if needed):
flutter install --release
# or: adb install -r build/app/outputs/flutter-apk/app-release.apk

# Emulator end-to-end flow (real Android; takes ~5 min on a KVM emulator):
flutter test integration_test/app_flows_test.dart -d emulator-5554
```

The Google Play upload key is not included; the release build is signed with
the local debug keystore (as the Flutter template does), so it installs on a
phone but cannot be uploaded to Play as an update to the original app.

## How it is built

```
lib/
  main.dart                     app entry, system UI mode
  core/
    tithi.dart                  table lookups + sunrise/sunset (solar)
    panchangam.dart             kalam, Abhijit, Gowri
    festivals.dart              festival marks from tithi / nakshatra / Tamil month
    dasha.dart                  Vimshottari maha/antar dasha
    astro.dart                  guidance narrative, star birthdays, shraddha, next observance
    chandra_alerts.dart         Chandra Ashtamam message text
    rasi_palan.dart             2025–2027 printed words + fallback word pool
    formats.dart                dates, times, labels, month/weekday names, pali sets
    models.dart                 Observance, ShraddhaRecord, PrefsData
    prefs_store.dart            atomic JSON prefs in app files dir (memory fake in tests)
    dinam_controller.dart       single ChangeNotifier state + all actions
    dinam_platform.dart         MethodChannel bridge to Kotlin (fake in tests)
  ui/
    home_shell.dart             app, theme, scaffold, splash, bottom bar
    today_tab.dart              header, week strip, panchangam card, For you today
    vratham_tab.dart            observance list, add dialog, wallpaper actions
    calendar_tab.dart           month grid, this month, legend
    shraddham_tab.dart          records, year query, add/edit dialogs
    chart_tab.dart              my chart, ashtama, peyarchi
    rasi_phala_screen.dart      twelve-rasi phala
    about_screen.dart           about + clear data
    panchangam_sheet.dart       full panchangam sheet
    dialogs_extra.dart          birth details + location dialogs
    widgets.dart                sheets, form fields, place search, date/clock/tithi pickers
    glyphs.dart                 icon paths, festival glyphs, MoonGlyph, RingView, ChevronView, SealButton
    splash_overlay.dart         animated splash
    palette.dart                light + dark palettes, text style helpers
android/app/src/main/kotlin/app/dinam/calendar/
  MainActivity.kt               FlutterActivity + app.dinam/native MethodChannel + app.dinam/e2e test log bridge
  TithiNative.kt                minimal tithi/sunrise/sunset/moon-window lookup for receivers
  DinamNative.kt                state snapshot file, WallpaperEngineNative, SchedulerNative, ChandraAlertsNative
  Receivers.kt                  DailyReceiver, ChandraAlertReceiver, BootReceiver
```

The Flutter side owns all UI, preferences, computation and navigation. The
Kotlin side is the thin Android layer the app needs for work that must happen
when Flutter is not running: `AlarmManager` daily jobs, boot re-arming,
`WallpaperManager` apply/capture/restore, and the notification channel. The
Flutter controller mirrors a small JSON snapshot (`dinam_state.json`: location,
basis, natal Moon, observances) into the app files dir whenever preferences
change, so the receivers can act on their own.

Assets in `assets/data/` are the exact shipped tables from the original APK
(see the table in `docs/RE-FINDINGS.md`) and `assets/fonts/instrument_serif.otf`
is the Instrument Serif font under the SIL Open Font License 1.1.

## Tests and verification

```bash
flutter test test/ --reporter expanded
```

- `test/core_test.dart` (26 tests): tithi / nakshatra / yoga / karana for
  27 Dec 2026 at Dindigul, sunrise/sunset, Tamil month/day, week strip tithis,
  festival rules (Dec 2026 + Pongal), kalam octants, Abhijit, Gowri, dasha,
  Chandra alert text, rasi palan range, shraddha date/next occurrence/text,
  janma star day, guidance narrative, observance JSON, date/time parsing,
  next-observance search.
- `test/controller_test.dart` (9 tests): fresh load and background kick-off,
  pref persistence round trip, theme/basis/location persistence, birth save
  and notification permission, observance CRUD + wallpaper calls, record
  CRUD, wipe, navigation/month helpers, moon phase extremes.
- `test/app_test.dart` (8 widget tests on a 360×760 dp viewport): Today values,
  basis and theme toggles, panchangam sheet, Vratham add/tithi picker/apply/
  restore/rename/remove, Calendar month shifting and day sheet, Shraddham
  add/year/edit/remove, Chart birth flow + Rasi Phala + About + wipe,
  location search, date + clock pickers. Every step asserts no layout or
  rendering exception.
- `integration_test/app_flows_test.dart`: the same journey on a real Android
  API 34 emulator (GitHub Actions), including a real `WallpaperManager`
  apply/restore, producing 30 rendered checkpoint PNGs (also uploaded as
  `artifacts/screenshots/`).

See [`docs/TESTING.md`](docs/TESTING.md) for the CI workflow and checkpoints.

## Known limits (same as the original)

- On modern Android, reading the current wallpaper is blocked for third-party
  apps; automatic restore then relies on the restore image you pick (the app
  says so on each observance without one). "Apply now" and "Restore" work
  regardless.
- Wallpaper and notification jobs use inexact repeating alarms; some phones
  restrict background work, so opening the app re-evaluates if a day was
  missed.
- Ephemeris tables cover 1950–2100; printed rasi palan words cover 2025–2027.
- Android only. No iOS, web or desktop target is configured.
- The About screen shows the "UNOFFICIAL BUILD" note because this rebuild is
  not signed with the original author's key and after all, it is not the
  original app.

## Licence and credits

Original app design and content: designed, developed and built by Visakan.
The ephemeris tables and rasi palan words are the data files shipped in the
original APK; this rebuild's own source code is provided as-is for personal
use. Instrument Serif is Copyright 2022 The Instrument Serif Project Authors,
used under the SIL Open Font License 1.1.
