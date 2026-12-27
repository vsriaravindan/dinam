# Naal 2.1.0

Tamil panchangam, jathagam and gochara — offline, computed live from Swiss
Ephemeris sidereal longitudes on the phone, with **no `INTERNET` permission**.

Naal (நாள், "day") is the new name and mark of the app; it is an independent
rebuild of the Dinam 1.1.1 Android app, built by **Sri Aravindan**.

## What is new in 2.1

- **New name: Naal** — shown on the launcher, in-app title, splash, About
  screen, docs and release. The package id stays `app.dinam.calendar`, so
  this build installs as an update over 2.0.x.
- **New logo** — a cream crescent cradling a golden sun with a four-point
  kolam star. Master `design/logo.svg`; Android adaptive icon, themed
  monochrome icon, notification icon and the Android 12+ splash mark are
  generated from it; the in-app splash and About hero draw the same mark.
- **Built by Sri Aravindan** — splash, About, footer, NOTICE and README.
- Everything from 2.0 stays: live Swiss Ephemeris engine (1900–2150),
  Rasi/Navamsa charts, three-level Vimshottari dasha, Ashtakavarga, gochara
  for all twelve rasis on any day, muhurta windows, panchangam sheet,
  calendar, vratham wallpapers, shraddha dates, Chandra Ashtamam alerts and
  6,540 Indian places.

## Verification

| Check | Result |
| --- | --- |
| `flutter analyze` | 0 issues |
| `flutter test test/` | 67/67 passed — 21 engine (against PyJHora 5.0.8.5), 29 core, 9 controller, 8 widget |
| Engine vs PyJHora | 7 panchanga cases (1900–2149): tithi, nakshatra, yoga, karana and all 9 graha signs exact, degrees ≤ 0.03°, lagna ≤ 0.05°; 3 birth charts: Rasi ≤ 0.05°, Navamsa signs exact, Vimshottari lords exact, BAV/SAV exact (337) |
| Ephemeris interpolation vs direct Swiss Ephemeris | ≤ 0.0058° over 250 random instants |
| Release APK | 57.0 MB (57,020,189 bytes), sha256 `74c6e55c13037fbba8df037d30b0c78eee4ab26187109c68ab47f28fb4f82d2a` |
| Release manifest | `app.dinam.calendar` (package id kept so it updates over 2.0.x), label **Naal**, versionName `2.1.0`, versionCode `6`, targetSdk 35, compileSdk 36; permissions SET_WALLPAPER, READ_EXTERNAL_STORAGE (≤32), RECEIVE_BOOT_COMPLETED, READ_MEDIA_IMAGES, POST_NOTIFICATIONS — **no `INTERNET`** |
| CI run (unit + Android API 34 emulator e2e) | **green** — [run 52091642100](https://github.com/vsriaravindan/dinam/actions/runs/52091642100) on commit `c5a2899` (attempt 3 after the known live-binding hang; unit + unit/widget tests green); 41 captures in `shots/e2e/` including the About screen with the new mark, real WallpaperManager apply + restore, both daily alarms and `dinam_state.json`, no crash lines in logcat |

## Install

APK: `naal-2.1.0-release.apk` (signed with the local debug key — uninstall any
earlier copy first; not a Play upload key). Android 8.0+ (minSdk 26).

## Data and credits

Built by Sri Aravindan. Swiss Ephemeris (Astrodienst, AGPL-3.0) via
pyswisseph; rules follow P.V.R. Narasimha Rao's *Vedic Astrology: An
Integrated Approach* and Jagannatha Hora; reference vectors and Ashtakavarga
tables from PyJHora (AGPL-3.0-or-later); places from GeoNames (CC BY 4.0);
Instrument Serif (SIL OFL 1.1). Independent rebuild of the Dinam 1.1.1 app;
not affiliated with or endorsed by the original app's publisher. Details in
`docs/DATA.md`, `NOTICE` and `LICENSE`.
