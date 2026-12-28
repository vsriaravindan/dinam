# Naal 2.3 — Tamil panchangam, jathagam, porutham and more

**Naal** (நாள், "day") is an offline Tamil calendar and jyotish companion for
Android: today's panchangam, festival calendar, full birth chart (Rasi and
Navamsa), Vimshottari dasha, Ashtakavarga, daily gochara for all twelve
rasis, muhurta windows, vratham wallpapers and shraddha dates. Everything is
computed on the phone from Swiss Ephemeris sidereal longitudes; the app has
**no `INTERNET` permission**. The whole interface is bilingual: switch
between **English** and **தமிழ்** in More → App language and every label,
panchangam term, reading, chart, dialog, date, notification and alert follows
(the choice is remembered).

Its mark is a cream crescent cradling a golden sun with a four-point kolam
star (source: [`design/logo.svg`](design/logo.svg)). Naal 2.1 is an
independent rebuild of the **Dinam 1.1.1** Android app, built by
**Sri Aravindan**. Version 1.1.1 was reverse-engineered with REA and rebuilt
in Flutter — see [`docs/RE-FINDINGS.md`](docs/RE-FINDINGS.md). Not affiliated
with or endorsed by the original app's publisher.

| | |
| --- | --- |
| Android package | `app.dinam.calendar` |
| Version | 2.3.0+8 |
| Stack | Flutter 3.50.2 / Dart 3.14.2; thin Kotlin layer for alarms, receivers, wallpaper and notifications |
| Android | minSdk 26, targetSdk 35, compileSdk 36 |
| Permissions | `SET_WALLPAPER`, `RECEIVE_BOOT_COMPLETED`, `POST_NOTIFICATIONS`, `READ_MEDIA_IMAGES`, `READ_EXTERNAL_STORAGE` (≤ API 32) — **no `INTERNET`** |
| Ephemeris | `assets/data/ephemeris.bin` (6.78 MB): true sidereal longitudes, Lahiri ayanamsa, every 6 hours, **1900 – 2150**, computed with Swiss Ephemeris |
| Tests | 89 Dart tests (`flutter test test/`) + Android API 34 emulator e2e flow |
| Licence | AGPL-3.0-or-later (see [`LICENSE`](LICENSE), [`NOTICE`](NOTICE)) |

[![android-e2e](https://github.com/vsriaravindan/dinam/actions/workflows/android-e2e.yml/badge.svg)](https://github.com/vsriaravindan/dinam/actions/workflows/android-e2e.yml)

## Verification

| Check | Result |
| --- | --- |
| `flutter analyze` | 0 issues |
| `flutter test test/` | **94/94 passed** — 21 engine (against PyJHora), 34 core, 9 controller, 9 app, 7 Tamil localization/UI, 14 new-feature tests |
| Accuracy audit (28 Dec 2026) | 1,460/1,460 days exact vs PyJHora (tithi, nakshatra, yoga, karana at noon; Tamil month · day); 192/192 Drik Panchang clock points match; Gowri 7/7 weekday tables and 224/224 period times within 2 min; 0 mismatches in a 1,460-day recomputation of Kalam/Gowri/Abhijit/Brahma/good windows; muhurta finder 7/7 purposes verified — see [`docs/ACCURACY.md`](docs/ACCURACY.md) |
| Engine vs PyJHora 5.0.8.5 | 7 panchanga cases: tithi, nakshatra, yoga, karana, all 9 graha signs exact; degrees ≤ 0.03°; lagna ≤ 0.05°. 3 birth charts: Rasi ≤ 0.05°, Navamsa signs exact, dasha lords exact, BAV & SAV exact (337) |
| Interpolation error | ≤ 0.0058° against direct Swiss Ephemeris calls over 250 random instants, 1900 – 2150 |
| `flutter build apk --release` | built, 57.9 MB (57,861,569 bytes); sha256 `869a2f3763a9e10b0b174f3ea7866b3025ab606c2edd720c5ec97993266530d8` |
| Release manifest (`aapt2 dump badging`) | `app.dinam.calendar` (package id kept so it updates the same app), label **Naal** (Tamil launcher label **நாள்**), versionName `2.3.0`, versionCode `8`, targetSdk 35, compileSdk 36; permissions SET_WALLPAPER, READ_EXTERNAL_STORAGE (≤32), RECEIVE_BOOT_COMPLETED, READ_MEDIA_IMAGES, POST_NOTIFICATIONS — **no `INTERNET`** |
| CI `unit` job + `e2e` job (Android API 34 emulator) | **green** — [run 52221895469](https://github.com/vsriaravindan/dinam/actions/runs/52221895469) on commit `3274cb3`; 64 in-app captures (including 14 Tamil screens) plus `65_widget_home.png`, the real Android 34 home screen after **More → Add widget to home screen** (live text verified via uiautomator and `dumpsys appwidget`), real WallpaperManager apply + restore, `DailyReceiver` + `ChandraAlertReceiver` registered, `dinam_state.json` written by a normal launch, no crash lines in logcat |

Screens from the emulator run are committed under [`shots/e2e/`](shots/e2e)
(64 in-app rendered captures: startup frame + 63 checkpoints, including 14
Tamil screens and the 2.3 features, plus `65_widget_home.png` — the actual
home screen with the pinned panchangam widget). Release notes: [`docs/RELEASE-2.3.0.md`](docs/RELEASE-2.3.0.md).

## What is in it

Five navigation tabs:

- **Today** — a live tithi hero (moon disc, paksha, Tamil script, tithi
  progress, sunrise/sunset reading toggle), a seven-day strip with moon
  phases, the full panchangam card (tithi, nakshatra, yoga, karana, sunrise,
  sunset, Rahu kalam / Yamagandam / Kuligai), the full panchangam bottom sheet
  (sunrise *and* sunset reading, Abhijit, Brahma muhurta, good windows, day and
  night Gowri panchangam), the personalised **For you today** card (gochara
  score, tara bala, Moon house, running dasha, Chandra Ashtamam), quick tiles
  for Muhurta / Rasi phala / Shraddham, and next observance.
- **Calendar** — month grid with tithi short names and festival/fast/moon/star
  dots, solar month range (e.g. Karthigai – Margazhi), selected day card with
  tithi, nakshatra, timings and marks, "This month" highlights list, day
  panchangam sheet; prev / next month and back-to-today.
- **Jathagam** — birth details dialog (date, time IST, place search; stored
  with the birth place's coordinates), Rasi D1 / Navamsa D9 South Indian
  charts, lagna and Chandra details, panchanga at birth, Kuja dosha, all nine
  grahas with degree, nakshatra script, pada, house, dignity and retrograde,
  janma nakshatra day, three-level **Vimshottari dasha** with running period,
  progress and expandable mahadashas, **transits** (Sade Sati, gochara card
  for your rasi, Moon now, Chandra Ashtamam windows, Peyarchi), and
  **Ashtakavarga** (Sarvashtakavarga bars and Bhinnashtakavarga per graha).
- **Vratham** — wallpaper observances with tithi presets or custom tithis,
  wallpaper and restore images, real Android `WallpaperManager` apply/restore,
  rename, enable/disable, remove; daily 00:10 background swap and restore.
- **More** — Shraddham dates (any year, vriddhi/kshaya rules), Muhurta (good
  windows, avoid list, Gowri day/night), Gochara for all 12 rasis (any day,
  explained scoring), Vratham shortcut, preferences (location, panchangam
  basis, appearance, **app language English / தமிழ்**, notification
  permission) and About & sources / clear data.

Also:

- **Porutham** — marriage matching: enter girl and boy birth details, get
  the traditional ten poruthams (Dina, Gana, Mahendra, Stree Deerga, Yoni,
  Rasi, Rasiyathipati, Vashya, Varna, Nadi), a score out of 10, item-by-item
  reasons and Kuja dosha from both charts.
- **Muhurta finder** — pick a purpose (wedding, housewarming, vehicle
  purchase, naming ceremony, upanayanam, business opening, travel) and scan
  30/60/90 days for matching days with good Gowri windows.
- **Home-screen widget** — today's tithi, nakshatra/festival, Tamil month
  day, sunrise/sunset, Rahu kalam and first good time, refreshed from the
  same precomputed plan as the app. Add it from **More → Add widget to home
  screen** (or from the launcher's widget list); the emulator CI flow pins
  it through that button and verifies its live text on the home screen.
- **Morning panchangam and personal transit alerts** — optional daily
  morning digest at your chosen time, and 08:05 alerts for dasha/antardasha
  changes, Sade Sati phase changes, Sani/Guru/Rahu-Ketu peyarchi and janma
  nakshatra days.
- **Share cards (image or PDF)** — share a Jathagam card (Rasi chart, grahas,
  name letters, running dasha) or a monthly panchangam card through Android's
  share sheet; the native layer converts the rendered card to a one-page PDF.
- **Backup and restore** — export every preference (birth details, match
  profiles, shraddha records, vratham observances, language, alerts) as one
  JSON file and restore it from the document picker.
- **Richer Tamil calendar** — Puthandu, Chitra Pournami, Vaikasi Visakam,
  Aadi Pooram, Aadi Velli, Thai Poosam, Thai Amavasai, Purattasi Saturdays,
  Karthigai Somavaram, Vaikunta Ekadasi, Hanuman Jayanthi and Thiruvathirai,
  with All / Festivals / Fasting / Moon & stars filters and a “+ Vratham”
  shortcut on day marks.
- **Elder-friendly mode** — larger text, a simpler Today screen and
  high-contrast palettes; plus a good-time-now banner, Today date picker for
  any day's panchangam, and Namakaranam name letters in the Jathagam.
- **Full Tamil interface** — switch English / தமிழ் in More; all tabs, sheets,
  dialogs, pickers, panchangam and jathagam terms, gochara and dasha sentences,
  shraddha explanations, festival marks, notifications and Android channel
  names are translated. Dates use Tamil month and weekday names and Tamil
  ordinals; the language is persisted in preferences. Place names, your own
  names and technical references (Swiss Ephemeris, PyJHora, URLs) stay as
  entered/named.
- **Gochara screen** — a score out of 5 for every rasi computed from today's
  nine graha positions using classical favourable-house rules, with weighted
  factors, positives and cautions, previous/next day arrows, and the rules
  shown under the list. Replaces the original printed 2025–2027 rasi words
  and works for any date.
- **Muhurta** — auspicious windows of the day built from the good Gowri
  periods, Abhijit and Brahma muhurta, with Rahu kalam, Yamagandam and
  Kuligai cut out; previous/next day.
- **Chandra Ashtamam alerts** — daily 08:00 check; notifies the day before and
  on the day (asks for `POST_NOTIFICATIONS` when birth details are saved).
- **Boot receiver** re-arms alarms, re-checks wallpaper and alerts.
- **Appearance** — warm palm-leaf light palette, midnight-indigo dark
  palette, Instrument Serif display type with Tamil script labels, moon-phase
  discs, floating bottom navigation. Auto / Light / Dark.
- **6,540 Indian places** from GeoNames (name, state) plus the original
  Tamil Nadu list; search ranks exact and shorter matches first.
- **Custom splash** (dark indigo, crescent mark, Instrument Serif wordmark).

## Exact commands

Prerequisites: Flutter 3.50.2 on `PATH`, JDK 17, Android SDK at
`/home/ubuntu/android-sdk` (platform 36, build-tools 36.1.1).

```bash
cd /home/ubuntu/projects/dinam

flutter pub get
flutter analyze                 # 0 issues
flutter test test/              # 89 tests

flutter build apk --debug       # build/app/outputs/flutter-apk/app-debug.apk
flutter build apk --release     # build/app/outputs/flutter-apk/app-release.apk

# On a device or emulator:
adb install -r build/app/outputs/flutter-apk/app-release.apk

# Emulator end-to-end flow (real Android; ~5–8 min on a KVM emulator):
flutter test integration_test/app_flows_test.dart -d emulator-5554
```

The release build is signed with the local debug keystore (as the Flutter
template does), so it installs on a phone but cannot be uploaded to Play as an
update to the original app. No keystore is committed.

### Rebuilding the astronomy data (only when changing the ephemeris)

```bash
# Python 3.12, pyswisseph, PyJHora (see docs/DATA.md)
/home/ubuntu/tools/dinam-venv/bin/python tools/gen_ephemeris.py
/home/ubuntu/tools/dinam-venv/bin/python tools/gen_reference.py
flutter test test/engine_test.dart
```

## How it is built

```
lib/
  main.dart                     app entry
  core/
    ephemeris.dart              ephemeris.bin loader, cubic interpolation, ayanamsa, ascendant
    tithi.dart                  panchanga lookups and boundary search from the live longitudes
    names.dart                  English + Tamil names, graha lists, rasi lords
    panchangam.dart             kalam, Abhijit, Brahma muhurta, Gowri, good windows
    jyotisha.dart               BirthChart, navamsa, Ashtakavarga, Vimshottari, Gochara, Sade Sati
    dasha.dart                  three-level Vimshottari tree
    ashtakavarga_tables.dart    generated Parashari benefic-place tables (PyJHora)
    astro.dart                  guidance narrative, star birthdays, shraddha rules, next observance
    festivals.dart              rule-based festival marks
    chandra_alerts.dart         Chandra Ashtamam message text
    formats.dart                dates, times, labels, helpers
    models.dart                 Observance, ShraddhaRecord, PrefsData (incl. birth lat/lon)
    prefs_store.dart            atomic JSON prefs (memory fake in tests)
    dinam_controller.dart       single ChangeNotifier state, navigation, actions
    dinam_platform.dart         MethodChannel bridge to Kotlin (fake in tests)
  ui/
    home_shell.dart             app, theme, overlay routing, bottom navigation, splash veil
    palette.dart                two palettes and type styles
    kit.dart                    design system: cards, panels, pills, MoonDisc, headers
    display.dart                date/time, tithi short names, festival icons, GrahaBadge
    today_tab.dart              hero, week strip, panchangam card, For you, quick tiles
    calendar_tab.dart           month grid, selected day, highlights
    jathagam_tab.dart           chart, dasha, transits, ashtakavarga sub-screens
    vratham_tab.dart            observance list and editor (1.1.1, restyled by palette)
    more_tab.dart               tools, preferences, about links
    panchangam_sheet.dart       full panchangam bottom sheet
    muhurta_screen.dart         auspicious windows and Gowri
    rasi_phala_screen.dart      computed gochara for all rasis
    shraddham_tab.dart          shraddha records (overlay)
    about_screen.dart           sources, licences, clear data
    dialogs_extra.dart          location + birth details dialogs
    widgets.dart / glyphs.dart  shared form, picker and sheet widgets, icons, splash
    splash_overlay.dart         animated splash
tools/
  gen_ephemeris.py              Swiss Ephemeris → ephemeris.bin + native event tables + places
  gen_reference.py              PyJHora reference vectors + Ashtakavarga tables
assets/data/
  ephemeris.bin                 sidereal longitudes 1900–2150 (see docs/DATA.md)
  tithi.json, moon.json         event tables for Kotlin receivers
  places.json                   6,540 Indian places
assets/fonts/instrument_serif.otf
android/app/src/main/kotlin/app/dinam/calendar/
  MainActivity.kt               FlutterActivity + app.dinam/native + app.dinam/e2e bridge
  TithiNative.kt                tithi/sunrise/sunset/moon-window lookups for receivers
  DinamNative.kt                state snapshot, WallpaperEngineNative, SchedulerNative, ChandraAlertsNative
  Receivers.kt                  DailyReceiver, ChandraAlertReceiver, BootReceiver
test/
  engine_test.dart              21 engine tests against test/fixtures/pyjhora_reference.json
  core_test.dart                29 core tests
  controller_test.dart          9 controller tests
  app_test.dart                 8 widget tests
integration_test/app_flows_test.dart   40-checkpoint emulator flow
```

The Flutter side owns UI, preferences, computation and navigation. The Kotlin
side is the thin Android layer for work that must happen when Flutter is not
running: `AlarmManager` daily jobs, boot re-arming, `WallpaperManager`
apply/capture/restore, and the notification channel. The controller mirrors a
small JSON snapshot (`dinam_state.json`: location, basis, natal Moon,
observances) into the app files dir so receivers can act alone; they read
`tithi.json` / `moon.json`, which are built from the same Swiss Ephemeris
longitudes as the Flutter engine.

## Data, calculations and sources

See [`docs/DATA.md`](docs/DATA.md) for the binary format, generator commands
and the full PyJHora comparison. In short:

- **Swiss Ephemeris** (Astrodienst, AGPL-3.0) via `pyswisseph` produces the
  true sidereal longitudes (Lahiri ayanamsa) in `ephemeris.bin`.
- The calculation rules — panchanga, lagna, Navamsa, Vimshottari dasha,
  Ashtakavarga, gochara — follow **P.V.R. Narasimha Rao's** *Vedic Astrology:
  An Integrated Approach* and Jagannatha Hora.
- **PyJHora** (open-source Python implementation of those rules, AGPL-3.0)
  generates the reference vectors the engine tests compare against and the
  Ashtakavarga benefic-place tables.
- **GeoNames** (CC BY 4.0) provides the Indian place list.
- **Instrument Serif** is under the SIL Open Font License 1.1.

Naal's own source is AGPL-3.0-or-later, matching the licences of the
ephemeris and rule-table sources it builds on.

## Tests and verification

- `test/engine_test.dart` — compares the Dart engine with PyJHora: 7
  panchanga cases across 1900–2149, 3 full birth charts (Rasi, Navamsa,
  Vimshottari maha/antar, BAV/SAV), plus span boundaries, transits,
  retrograde detection, gochara scoring, Sade Sati and the original app's
  27 Dec 2026 panchangam.
- `test/core_test.dart` — panchanga, festivals (December 2026 marks, Pongal,
  Pradosham), kalam / Abhijit / Brahma muhurta / Gowri / good windows,
  dasha, Chandra alerts, shraddha, star birthdays, guidance, Kuja dosha.
- `test/controller_test.dart` — fresh load, preferences round trip, theme /
  basis / location, birth details, observances and wallpaper calls, shraddha
  records, wipe, navigation, moon phase.
- `test/app_test.dart` — 8 widget tests on a 360×760 dp viewport: Today with
  sheet and location search; Today after birth details; Calendar month shift
  and day sheet; Jathagam birth flow + all four sub-screens; Gochara screen;
  More (Muhurta, Shraddham add/year/edit/remove, About and wipe); Vratham
  add/apply/restore/toggle/rename/remove; dark mode across all tabs. Every
  step asserts no layout or rendering exception.
- `integration_test/app_flows_test.dart` — the same journey on a real Android
  API 34 emulator through GitHub Actions, including a real `WallpaperManager`
  apply/restore and 40 in-app rendered checkpoint PNGs. See
  [`docs/TESTING.md`](docs/TESTING.md).

## Known limits

- On modern Android, reading the current wallpaper is blocked for third-party
  apps; automatic restore then relies on the restore image you pick.
  "Apply now" and "Restore" work regardless.
- Wallpaper and notification jobs use inexact repeating alarms; some phones
  restrict background work, so opening the app re-evaluates a missed day.
- Dasha dates can differ by a few days from software that recomputes period
  ends from solar returns (PyJHora differs by ≤ 5 days over the full 120-year
  cycle); lords, order and balance agree.
- Ephemeris data covers 1900 – 2150. Gochara is a classical rule-based guide,
  not a personal prediction; muhurta windows are a daily timing guide, not a
  full muhurta for weddings or housewarming (those also weigh the lagna).
- Sunrise/sunset use the civil upper-limb definition (as the original app and
  timeanddate); PyJHora's Hindu sunrise (no refraction, centre of disc) is
  2–4 minutes earlier, so tithi at sunrise can differ on boundary days.
- Android only (no iOS, web or desktop target). Not installed on a physical
  phone in this round; verification is emulator-only (Android 11 locally
  when available, Android 14 in CI).
- The release APK is signed with the local debug key, so it cannot be uploaded
  to Play as an update; install it after uninstalling any earlier copy.
- The About screen shows an "UNOFFICIAL BUILD" note because this rebuild is
  not signed with the original app's key.

## Credits and licence

Naal 2.1 is built by **Sri Aravindan**; the name and crescent-and-sun mark
are part of this project. It is an independent rebuild of the Dinam 1.1.1 app
and is not affiliated with or endorsed by the original app's publisher.

Calculation rules follow **P.V.R. Narasimha Rao**'s *Vedic Astrology: An
Integrated Approach* and Jagannatha Hora. Ephemeris data: **Swiss Ephemeris**
(Astrodienst). Reference implementation and Ashtakavarga tables: **PyJHora**
(AGPL-3.0-or-later). Places: **GeoNames** (CC BY 4.0). Font: **Instrument
Serif** (SIL OFL 1.1). See [`NOTICE`](NOTICE) and [`LICENSE`](LICENSE)
(AGPL-3.0-or-later).
