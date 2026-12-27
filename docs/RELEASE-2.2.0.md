# Naal 2.2.0

Full Tamil interface for Naal, plus the nakshatra pada fix.

## What changed

- **English / தமிழ் switch** in More → App language. The choice is saved in
  preferences and restored on every launch.
- **Every screen, sheet, dialog, picker, chart and message is translated**:
  panchangam terms, calendar (Tamil month/weekday names, Tamil ordinal
  numbers, Tamil tithi codes), jathagam (charts, grahas, dignity, dasha,
  transits, Sade Sati, Peyarchi, Ashtakavarga), gochara readings and factor
  sentences, muhurta, vratham, shraddha dates/explanations, About, toasts,
  errors and the Chandra Ashtamam notification (title, body, dates, rasi
  names, channel name/description).
- **Tamil launcher label** on Tamil devices (`values-ta/strings.xml`: நாள்);
  English label stays Naal.
- Fixed `padaOf` (4th pada was clamped to 3) and the calendar picker weekday
  header order.
- 74 Dart tests: 21 engine, 30 core, 9 controller, 8 widget, 6 Tamil
  localization/UI; `flutter analyze` 0 issues.
- Android API 34 emulator e2e green: [run 52104288831](https://github.com/vsriaravindan/dinam/actions/runs/52104288831)
  on commit `bd90585`, 55 captures in `shots/e2e/` including 14 Tamil screens,
  WallpaperManager apply/restore, alarms and native state verified.

## Build

- Version 2.2.0+7 (versionCode 7); package `app.dinam.calendar`.
- APK: `naal-2.2.0-release.apk`, 57,167,985 bytes,
  sha256 `0e787a10397df4d02050a2a77fefecbe25ba1621fae529a323f63aa39a2be300`.
- Manifest: label Naal (Tamil: நாள்), targetSdk 35, compileSdk 36; no
  `INTERNET` permission.
- Signed with the local debug key (not for Play upload).
