# Changelog

## [2.3.0] — 2026-12-27

Porutham, muhurta finder, home widget, alerts, share cards, backup, richer
festival calendar and elder-friendly mode.

### Added

- **Porutham (marriage matching)** from two birth profiles: ten poruthams,
  score /10, explanations, Kuja dosha from both charts; profiles persisted.
- **Muhurta finder**: 30/60/90-day day search for seven purposes using
  weekday, nakshatra, tithi and good Gowri windows.
- **Home-screen app widget** with today's tithi, nakshatra/marks, Tamil month
  day, sunrise/sunset, Rahu kalam and first good time from a Dart-precomputed
  45-day plan (`widgetDays` in `dinam_state.json`), with native fallback.
  More → **Add widget to home screen** pins it through the launcher with a
  styled preview; the emulator CI flow adds the widget for real and checks
  its live text on the home screen.
- **Morning panchangam alert** (configurable time, default 07:00) and
  **personal transit alerts** (08:05: dasha/antardasha change, Sade Sati
  phase, Sani/Guru/Rahu-Ketu peyarchi, janma nakshatra day, Chandra Ashtamam
  start), computed in Dart, delivered by native receivers with channels.
- **Share Jathagam and monthly panchangam cards** as PNG or one-page PDF via
  Android share sheet / FileProvider; PDF built natively with PdfDocument.
- **Backup and restore** of all preferences as a JSON file via share sheet
  and system document picker.
- **Richer festival calendar**: Puthandu, Chitra Pournami, Vaikasi Visakam,
  Aadi Pooram, Aadi Velli, Thai Poosam, Thai Amavasai, Purattasi Saturday,
  Karthigai Somavaram, Vaikunta Ekadasi, Hanuman Jayanthi, Thiruvathirai;
  month filter chips (All/Festivals/Fasting/Moon & stars); “+ Vratham”
  shortcut on panchangam marks (Pradosham/Ekadasi/Purnima/Amavasya presets).
- **Elder-friendly mode**: text scale 1.16, simpler Today layout and
  high-contrast light/dark palettes; good-time-now banner; Today date picker
  for any day's panchangam; Namakaranam name letters in Jathagam (108 pada
  syllables).

### Fixed

- **Accuracy audit (28 Dec 2026 — [`docs/ACCURACY.md`](docs/ACCURACY.md))**:
  Tamil solar month · day now follows the Tamil Nadu sunset rule and counts
  IST civil dates, fixing skipped/duplicated Tamil days; Thai 1 / Pongal is
  15 Jan 2027 (Drik Panchang agrees; 1,460/1,460 days match PyJHora).
  Abhijit muhurta is now the 8th of 15 daytime muhurtas (noon ± day/30) and
  is left out on Wednesdays; Brahma muhurta is the last two of 15 night
  muhurtas (previous sunset → sunrise); both match Drik Panchang's published
  times. More → **Add widget to home screen** (launcher pin) with styled
  widget preview; CI now adds the widget for real and checks its live text
  on the home screen.

### Verified

- `flutter analyze`: 0 issues; `flutter test test/`: 94/94 passed.
- Release APK: version 2.3.0+8, 57,861,569 bytes, manifest no `INTERNET`,
  Tamil label நாள்.
- Android 34 emulator e2e via GitHub Actions with 64 captures, plus
  home-screen widget pin + render check.

## [2.2.0] — 2026-12-27

Full Tamil interface and a fix for nakshatra pada values.

### Added

- **English / தமிழ் language switch** in More → App language, persisted in
  preferences and applied immediately across the app (follows the saved
  choice on next launch; only intentional "Clear all my data" keeps it).
- **Complete Tamil UI** — tabs, Today hero, week strip, calendar, selected-day
  card, panchangam sheet, jathagam chart/planets/dasha/transits/ashtakavarga,
  gochara screen and factor phrases, muhurta, vratham dialogs, shraddha dates
  and explanations, about, pickers, toasts, alerts, dynamic sentences, Tamil
  month/weekday names, Tamil ordinal numbers and Tamil calendar tithi codes.
- **Tamil Android notifications** — Chandra Ashtamam title, body, times,
  "today/tomorrow", rasi names, notification channel name/description and the
  Tamil launcher label (`values-ta/strings.xml`: நாள்), driven by `lang` in
  `dinam_state.json`.
- Tamil tests: core localization, persisted setting, all tabs/sub-tabs and
  dialogs/pickers rendered without overflow, and English↔Tamil switching.

### Fixed

- `Tithi.padaOf` now returns padas 1–4 correctly (the 4th pada of every
  nakshatra was previously clamped to 3).
- Calendar picker weekday header now matches the Sunday-first grid.

### Verified

- `flutter analyze`: 0 issues; `flutter test test/`: 74/74 passed.
- Release APK: 57,167,985 bytes, sha256
  `0e787a10397df4d02050a2a77fefecbe25ba1621fae529a323f63aa39a2be300`;
  manifest versionName 2.2.0, versionCode 7, no `INTERNET`.
- Android 34 emulator e2e via GitHub Actions: 55 rendered captures in
  `shots/e2e/` including 14 Tamil screens; real WallpaperManager apply/restore;
  alarms and native state file verified.

## [2.1.0] — 2026-12-27

New name, new mark, new credit.

### Changed

- **Renamed to Naal** (நாள், "day") across the Android launcher label, in-app
  title, splash, About screen, docs and release. The Android package id
  `app.dinam.calendar` is kept so this installs as an update over Dinam 2.x.
- **New logo** — a cream crescent cradling a golden sun with a four-point
  kolam star (`design/logo.svg`). Generated Android adaptive foreground,
  monochrome, notification and splash vectors, plus the in-app splash and
  About mark (`lib/ui/logo.dart`).
- **Built and credited to Sri Aravindan** in the splash, About screen, footer
  note, NOTICE, README and release notes.
- Version 2.1.0+6 (versionCode 6); release APK rebuilt and named
  `naal-2.1.0-release.apk`.

### Verification

- `flutter analyze`: 0 issues; `flutter test test/`: 67/67 passed.
- Android 34 emulator e2e via GitHub Actions: 40 rendered checkpoint PNGs in
  `shots/e2e/`; real WallpaperManager apply/restore; alarm receivers and
  native state file present.

## [2.0.0] — 2026-12-27

Major rebuild: live Swiss Ephemeris calculations, full jathagam, computed
gochara and a new interface. Offline and no INTERNET permission, as before.

### Added

- **Live astronomy engine** — true sidereal longitudes (Lahiri ayanamsa) for
  nine grahas sampled every 6 hours from 1900 to 2150, built with Swiss
  Ephemeris (`tools/gen_ephemeris.py`). Tithi, nakshatra, yoga, karana,
  Tamil month, lagna and all transits are computed from it; none rely on
  pre-baked lookup rows any more.
- **Jathagam tab** — Rasi (D1) and Navamsa (D9) South Indian charts, nine
  grahas with degree, nakshatra pada, house and dignity, lagna lord, panchanga
  at birth, Kuja dosha, janma nakshatra day, Vimshottari dasha in three
  levels (maha / antar / pratyantar) with running period and progress,
  Sade Sati / Ashtama Sani, Peyarchi, Chandra Ashtamam, Sarvashtakavarga and
  Bhinnashtakavarga.
- **Gochara for all 12 rasis** for any day, computed from classical
  favourable-house rules, with an explained weighted 1–5 score, positives,
  cautions, and the per-graha workings. Replaces the printed 2025–2027 rasi
  palan words, which ran out after 2027.
- **Muhurta** — good windows for the day (good Gowri periods plus Abhijit and
  Brahma muhurta, minus Rahu kalam / Yamagandam / Kuligai), avoid list and
  full day/night Gowri panchangam; browse previous/next day.
- **More tab** — tools (Shraddham, Muhurta, Gochara, Vratham), preferences
  (location, panchangam basis, appearance, alerts) and About & sources.
- **New interface** — palm-leaf paper and midnight-indigo palette, Instrument
  Serif display with Tamil script alongside the transliteration, moon-phase
  discs, floating navigation, bottom sheets for panchangam and day details.
- 6,540 Indian places (GeoNames) including districts and states, searched by
  name or state.
- Panchangam sheet now reads at sunrise or sunset in place, lists good
  windows, and stays available from every calendar day and the week strip.

### Changed

- Today opens with a live tithi hero (moon disc, paksha, progressing tithi),
  seven-day strip, full panchangam card, personalised gochara card, quick
  tools and next observance.
- Calendar marks festivals, fasts, moon days and star days; highlights list
  festivals and observances; selected day card opens the full panchangam.
- Shraddham moved into More (overlay) with the same vriddhi / kshaya rules.
- Vratham wallpapers and background alarms carried forward on the new
  ephemeris; Kotlin receivers read `tithi.json` / `moon.json` generated from
  the same longitudes.
- Release build shrinks lint checks off (AGP lint-vital crash), as in 1.1.1.

### Fixed

- Rasi palan no longer stops at 2027 or falls back to a word pool.
- Ephemeris range extended from 1950–2100 to 1900–2150.
- Birth place coordinates are stored with birth details, so the Lagna is
  computed for the place of birth rather than the current location.
- Place search ranks exact and short matches first, so typing "Chen" finds
  Chennai rather than a long list of villages.
- Applying a wallpaper no longer recreates the Activity (colorMode in
  configChanges), carried over from 1.1.1.

### Verification

- `flutter analyze`: 0 issues.
- `flutter test test/`: 67 tests (21 engine against PyJHora references,
  29 core, 9 controller, 8 widget).
- `python tools/gen_ephemeris.py` interpolation error ≤ 0.0058°.
- Android 34 emulator e2e via GitHub Actions: 40 rendered checkpoint PNGs in
  `shots/e2e/`; real WallpaperManager apply/restore; alarm receivers present;
  normal launch writes `dinam_state.json`.
- Release APK signed with the local debug key; no INTERNET permission.

## [1.1.1] — 2026-12-27

From-scratch rebuild of Dinam 1.1.1 for Android in Flutter, verified against
the shipped APK.

### Added

- **Today** tab: tithi at sunset/sunrise (toggle), Tamil month and day,
  nakshatra, next-observance tag, auto/light/dark theme cycle, lunar-fortnight
  week strip with animated moon phases, panchangam card and changeable
  location, personalised "For you today" with tara bala, janma star, weekday
  lord, Vimshottari dasha, transits and rasi palan.
- Full panchangam sheet: panchangam, Rahu/Yamagandam/Kuligai kalam, Abhijit
  and 16-part Gowri panchangam; also reachable from any calendar day.
- **Vratham** tab: observances with presets or custom tithi selection,
  wallpaper and restore image, apply/restore via Android `WallpaperManager`,
  rename, enable/disable and remove, plus a daily 00:10 background swap and
  restore.
- **Calendar** tab: month grid with festival glyphs, Pradosham tint, today
  outline, "This month" list and legend, month navigation.
- **Shraddham** tab: records with countdown ring, shraddha date for any year
  (vriddhi / kshaya handled), add/edit/remove.
- **Chart** tab: birth details, janma nakshatra day ring, Chandra Ashtamam
  windows, Peyarchi table, twelve-rasi phala screen, About screen and data
  wipe.
- Daily 08:00 Chandra Ashtamam notification, boot receiver re-arming both
  alarms, Android 12+ splash and in-app animated splash, custom icon set.
- 43 Dart unit/controller/widget tests and a 30-screenshot emulator
  integration flow on GitHub Actions.

### Changed from the original app

- Rewritten in Flutter/Dart; Android package id `app.dinam.calendar`; thin
  Kotlin layer only for alarms, receivers, wallpaper and notifications.
- Bottom tabs close the Rasi Phala / About overlay instead of being ignored.
- Image picking goes through the Android photo picker (`image_picker`).
- The About screen keeps the original "UNOFFICIAL BUILD" notice because this
  rebuild cannot be signed with the original author's key.
