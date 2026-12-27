# Naal 2.3.0

Porutham, muhurta finder, home widget, alerts, share cards, backup, richer
festival calendar and elder-friendly mode.

## What changed

- **Porutham (marriage matching)**: two birth profiles → ten poruthams
  (Dina, Gana, Mahendra, Stree Deerga, Yoni, Rasi, Rasiyathipati, Vashya,
  Varna, Nadi), score out of 10, item details and Kuja dosha from both charts.
- **Muhurta finder**: choose a purpose (wedding, housewarming, vehicle
  purchase, naming, upanayanam, business opening, travel) and scan 30/60/90
  days for matching days with good Gowri windows.
- **Home-screen widget** (tithi, nakshatra/marks, Tamil month day, sunrise/
  sunset, Rahu kalam, first good time) fed by a 45-day Dart-precomputed plan.
- **Morning panchangam alert** (configurable time) and **personal transit
  alerts** at 08:05 (dasha/antardasha change, Sade Sati phase, Sani/Guru/
  Rahu-Ketu peyarchi, janma nakshatra day, Chandra Ashtamam start).
- **Share Jathagam and monthly panchangam cards** as image or one-page PDF.
- **Backup and restore** all local data as one JSON file.
- **Richer festival calendar**: Puthandu, Chitra Pournami, Vaikasi Visakam,
  Aadi Pooram, Aadi Velli, Thai Poosam, Thai Amavasai, Purattasi Saturday,
  Karthigai Somavaram, Vaikunta Ekadasi, Hanuman Jayanthi, Thiruvathirai;
  All / Festivals / Fasting / Moon & stars filters; “+ Vratham” on day marks.
- **Elder-friendly mode**: larger text, simpler Today and high contrast;
  good-time-now banner; Today date picker for any date's panchangam;
  Namakaranam name letters in Jathagam.

## Verification

- `flutter analyze`: 0 issues; `flutter test test/`: 89/89 passed.
- Android API 34 emulator e2e: CI run PENDING, 64 captures including the new
  features; WallpaperManager apply/restore, alarms, widget/alert receivers
  and native state checked.
- Release APK: 57,794,977 bytes, sha256
  `cd4c9b69f65423d008beb03b67e236a6679ab6311e1e5457c42e904fae781416`;
  manifest versionName 2.3.0, versionCode 8, label Naal (Tamil: நாள்), no `INTERNET`.

APK: `naal-2.3.0-release.apk`, signed with the local debug key (not for Play).
