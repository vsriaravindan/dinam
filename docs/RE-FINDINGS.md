# Reverse-engineering notes — Dinam 1.1.1

Target: `Dinam-1.1.1.apk` (2,211,435 bytes)
SHA-256: `9f55b48d4ef0a568c022059d5e3e1cfc06421b9bd413e18195550e2fc690fc9a`

Everything below was observed from the shipped artifact, not from runtime
execution of the original app in production.

## Artifact facts

| Fact | Value |
| --- | --- |
| Package | the original Dinam 1.1.1 app (this rebuild is `app.dinam.calendar`) |
| Version | 1.1.1 (versionCode 3) |
| SDK | min 26, target 35, compile 36 |
| Signing | APK Signature Scheme v2, one signer; cert SHA-256 `974c71fa2a9831616c59b568a4908bb1279c27f3e6ca5e8fbedd13e5162cbf1c` (this is also the hash hard-coded in `Authorship.SIGNATURE_SHA256` for its tamper check) |
| Components | 1 activity (`MainActivity`), 3 receivers (`DailyReceiver`, `ChandraAlertReceiver`, `BootReceiver` with `BOOT_COMPLETED`) |
| Permissions | `SET_WALLPAPER`, `READ_EXTERNAL_STORAGE` (maxSdk 32), `RECEIVE_BOOT_COMPLETED`, `READ_MEDIA_IMAGES`, `POST_NOTIFICATIONS` — **no `INTERNET`** |
| Code | 3 DEX files, 752 classes total; only 22 classes in the original app package — no AndroidX/Compose; custom framework views only |
| Debuggable | `true` in the shipped APK |

Evidence from REA (`inspect_android_package`, REA-JADX bridge with
`jadx-headless-mcp-0.8.0`, SHA-256 `4b9a01c23845c123c217840182d2b5f2c26a7ca20dec3d08810b310fc80a2372`):
`ev_d28deff40ff373fca3f0b55de9db0338992ab50864b093cb758899a579cd2f14`.
Resources were decoded with apktool 2.12.0; full class sources were read with
JADX 1.5.7 (the one method JADX could not decompile, `calendarSection`, was
read from REA's smali and CFR 0.152 output).

## Classes in the original app package

| Area | Classes |
| --- | --- |
| Screen + dialogs | `MainActivity` (6,635 lines of decompiled Java; all five tabs, sheets, pickers, forms in one activity) |
| Ephemeris | `Tithi` (tithi/nakshatra/yoga/moon/graha lookups + NOAA-style sunrise/sunset), `Panchangam` (Rahu/Yama/Kuligai kalam, Abhijit, Gowri), `Festivals`, `Dasha` (Vimshottari maha/antar), `ChandraAlerts` |
| Persistence | `Observance`, `ObservanceStore` (JSON list in SharedPreferences `dinam`), `Scheduler`, `WallpaperEngine` |
| Custom drawing | `Glyph` + `IconPaths` (14 line icons, 24-unit viewport), `CalendarGlyph` + `CalendarGlyphs` (24 festival glyphs), `MoonGlyph`, `RingView`, `ChevronView`, `SplashOverlay` (mark painter) |
| Receivers | `DailyReceiver`, `ChandraAlertReceiver`, `BootReceiver` |
| Integrity | `Authorship` (credit string + signing-cert SHA-256 check, shows "UNOFFICIAL BUILD" when altered) |

## Shipped data assets

| Asset | Size | Shape |
| --- | --- | --- |
| `tithi.json` | 759,835 B | `{base:"1950-01-01T00:00:00Z", rows:[[tithi 1..30, startMinute], …]}` — 56,032 rows to 2101-01-01 |
| `nak.json` | 735,302 B | 54,506 nakshatra change rows (0..26) |
| `moon.json` | 315,605 B | 24,225 Moon sign-change rows (0..11) |
| `yoga.json` | 790,287 B | 58,582 yoga change rows (0..26) |
| `ingress.json` | 23,658 B | 1,813 Tamil solar month ingress rows (0..11) |
| `graha.json` | 98,546 B | 8 graha lists: sun, mars, mercury, jupiter, venus, saturn, rahu, ketu sign-change rows |
| `places.json` | 13,506 B | 415 towns/cities `[name, lat, lon]` (Tamil Nadu focus) |
| `rasi_palan.txt` | 38,422 B | 2025-01-01 start, 38-word table, 1,095 daily rows × 12 rasis |
| `fonts/instrument_serif.otf` | 46,400 B | Instrument Serif (SIL OFL 1.1) |

All tables are read once at startup; lookups are binary searches over
`startMinute` arrays. No network code exists anywhere in the APK.

## Behaviour reproduced

- **Today**: header (tithi at sunset by default, toggle to sunrise; Tamil month
  and day; nakshatra; next observance or "Vratham today" tag; theme cycle
  Auto → Light → Dark), week strip (lunar-fortnight cells from last to next
  Purnima/Amavasya with moon-phase glyphs), panchangam card (tithi, nakshatra,
  yoga, karana, sunrise, sunset, Rahu kalam, location chooser), "For you
  today" (moon, tara bala, janma star, weekday lord direction/number/colour,
  dasha and transit narrative, printed rasi-palan word).
- **Vratham**: observance list with presets, tithi checkboxes, wallpaper +
  restore image picker, enable switch, Apply now / Restore via
  `WallpaperManager`, top-right status flash.
- **Calendar**: month grid with festival glyphs, Pradosham tint, today's
  outline, "This month" majors and observances, legend sorted by tone; day
  tap opens the full panchangam sheet (panchangam, kalam, Abhijit, 16-part
  Gowri).
- **Shraddham**: records with next-occurrence ring; shraddha date for any year
  using the sunrise / aparahna (vriddhi, kshaya) rules; add/edit/remove.
- **Chart**: birth details (date/time IST, place, optional rasi/nakshatra),
  janma nakshatra day, Chandra Ashtamam windows, Peyarchi table, full twelve
  rasi phala screen, About screen with data wipe.
- **Background**: daily 00:10 alarm swaps a matching observance wallpaper and
  restores it afterwards; daily 08:00 alarm posts a Chandra Ashtamam
  notification when the Moon is in the 8th from the natal Moon; both re-armed
  on boot.

## Deliberate differences in this rebuild

- Written from scratch in Flutter/Dart; the background alarms, receivers,
  wallpaper engine and notification are the thin Kotlin layer
  (`android/app/src/main/kotlin/app/dinam/calendar/`).
- Package id is `app.dinam.calendar` (not the original's id) and the release
  APK is signed with a local debug key, so the app honestly reports itself as
  an unofficial build on the About screen.
- Tapping a bottom tab while the Rasi Phala/About overlay is open closes the
  overlay (the original left the overlay up and only changed the tab state).
- Image picking uses the Android photo picker through `image_picker` instead
  of a direct `ACTION_OPEN_DOCUMENT` intent.
- The tamper check compares the signing certificate with the original's hash
  in code; this rebuild does not, because it cannot be signed with that key.
- The manifest keeps the Activity alive across `colorMode` changes, so
  applying a wallpaper (which changes Android's dynamic colours) no longer
  recreates the Activity mid-use.
