# Dinam 2.0.0

Offline Tamil panchangam, jathagam and gochara companion — now computed live
from Swiss Ephemeris sidereal longitudes on the phone, with a brand-new
interface. Still **no `INTERNET` permission**.

## Highlights

- **Live astronomy instead of lookup rows.** `assets/data/ephemeris.bin`
  holds true sidereal longitudes (Lahiri ayanamsa) for Sun, Moon, Mars,
  Mercury, Jupiter, Venus, Saturn, Rahu and Ketu every 6 hours from **1900 to
  2150**, built with Swiss Ephemeris (the engine behind Jagannatha Hora).
  Interpolation error ≤ 0.0058°. Every tithi, nakshatra, yoga, karana, Tamil
  month, lagna and transit is computed from it.
- **Jathagam** — Rasi (D1) and Navamsa (D9) South Indian charts; all nine
  grahas with degree, nakshatra pada, house, dignity and retrograde; lagna
  lord; panchanga at birth; Kuja dosha from Lagna and Chandra; janma nakshatra
  day; **Vimshottari dasha** in three levels with running period, progress and
  expandable antardashas; Sade Sati / Ashtama Sani; Peyarchi; Chandra
  Ashtamam; **Sarvashtakavarga** bars and **Bhinnashtakavarga** per graha.
- **Gochara for all 12 rasis, any day.** Classical favourable-house rules
  from P.V.R. Narasimha Rao's *Vedic Astrology: An Integrated Approach*,
  weighted (Sani, Guru and the nodes count most) into a 1–5 score with
  positives, cautions and the per-graha workings. Replaces the printed
  2025–2027 rasi palan words, which ran out after 2027.
- **Muhurta** — good windows for the day (auspicious Gowri periods, Abhijit,
  Brahma muhurta, minus Rahu kalam / Yamagandam / Kuligai), avoid list and
  full day/night Gowri panchangam; previous/next day.
- **New interface** — palm-leaf paper and midnight-indigo palettes, Instrument
  Serif display with Tamil script alongside the transliteration, live
  moon-phase discs, floating bottom navigation, bottom sheets for panchangam
  and day details, five tabs: Today · Calendar · Jathagam · Vratham · More.
- **Calendar** — month grid with tithi short names and festival / fast / moon
  / star dots, solar-month range in English and Tamil, selected-day card,
  "This month" highlights list, day panchangam sheet.
- **Today** — tithi hero with moon disc, paksha, tithi progress and
  sunrise/sunset toggle; seven-day moon strip; panchangam card with kalam
  tiles; full panchangam sheet; For You card (gochara, tara bala, Moon house,
  running dasha, Chandra Ashtamam); quick tiles; next observance.
- **6,540 Indian places** from GeoNames (name, state) plus the original Tamil
  Nadu list; search ranks exact and shorter matches first.
- **Vratham** wallpapers (real `WallpaperManager` apply/restore, daily 00:10
  swap), **Shraddham** dates (vriddhi / kshaya), **Chandra Ashtamam** alerts,
  boot receiver — all carried forward on the new ephemeris.
- Birth place coordinates are now stored, so the Lagna is computed for the
  place of birth (not the current location).
- App source is AGPL-3.0-or-later, matching the ephemeris and rule-table
  sources.

## Verification

| Check | Result |
| --- | --- |
| `flutter analyze` | 0 issues |
| `flutter test test/` | 67/67 passed — 21 engine, 29 core, 9 controller, 8 widget |
| Engine vs PyJHora 5.0.8.5 | 7 panchanga cases (1900–2149): tithi, nakshatra, yoga, karana and all 9 graha signs exact, degrees ≤ 0.03°, lagna ≤ 0.05°. 3 birth charts: Rasi ≤ 0.05°, Navamsa signs exact, Vimshottari lords exact, BAV/SAV exact (total 337) |
| Ephemeris interpolation vs direct Swiss Ephemeris | ≤ 0.0058° over 250 random instants |
| Release APK | 57.0 MB (57,003,341 bytes), sha256 `42e89ed3846fa494211b51fba6aa9398c4f613dc9f5b22c3eaf2758df8e02ded` |
| Release manifest | `app.dinam.calendar`, versionName 2.0.0, versionCode 4, targetSdk 35, compileSdk 36; **no INTERNET permission** |
| CI run (unit + Android API 34 emulator e2e) | **green** — [run 52088844179](https://github.com/vsriaravindan/dinam/actions/runs/52088844179) on commit `a191498`; 40 in-app rendered checkpoint PNGs in `shots/e2e/`, real WallpaperManager apply + restore, both daily alarms in `dumpsys alarm`, no crash lines in logcat |

## Install

APK: `dinam-2.0.0-release.apk` (signed with the local debug key, like 1.1.1 —
uninstall the original first; not a Play upload key). Android 8.0+ (minSdk 26).

## Data and credits

Swiss Ephemeris (Astrodienst, AGPL-3.0) via pyswisseph; rules follow P.V.R.
Narasimha Rao's *Vedic Astrology: An Integrated Approach* and Jagannatha Hora;
reference vectors and Ashtakavarga tables from PyJHora (AGPL-3.0-or-later);
places from GeoNames (CC BY 4.0); Instrument Serif (SIL OFL 1.1). Original
Dinam 1.1.1 by Visakan; this rebuild is independent and not endorsed by him.
Details in `docs/DATA.md`, `NOTICE` and `LICENSE`.
