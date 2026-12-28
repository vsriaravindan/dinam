# Testing Naal 2.1

Everything runs on the studio's GitHub Actions rig
(`.github/workflows/android-e2e.yml`); test infrastructure is ephemeral and
nothing stays running after a job.

## Jobs

| Job | What it runs |
| --- | --- |
| `unit` | `flutter analyze` (0 issues) + `flutter test test/` — 94 Dart tests (21 engine, 34 core, 9 controller, 9 app, 7 Tamil, 14 features) |
| `e2e` | debug APK build, KVM Android API 34 emulator (pixel_6, x86_64, google_apis), `flutter test integration_test/app_flows_test.dart -d emulator-5554` (up to 3 attempts — the live binding occasionally hangs at 0 tests passed, as in the studio's other apps), host-side `adb screencap` watcher (tag `DINAM`), relaunch + alarm/file checks, logcat |

The e2e job uploads `artifacts/`:

- `screenshots/*.png` — one real capture per checkpoint (64 shots, rendered
  in-app via `RepaintBoundary` and pulled with `run-as`),
- `widget-home.png` — real emulator home screen after pinning the panchangam
  widget via More → Add widget to home screen, plus `home_ui.xml`,
  `appwidget.txt` and `widget_step*.xml`,
- `integration-test.txt` — flutter test output,
- `logcat*.txt`, `alarms.txt`, `wallpaper.txt`, `app-files.txt`, `dinam_state.json`,
- `checks.txt` — alarms registered for `app.dinam.calendar` (DailyReceiver and
  ChandraAlertReceiver), files in the app's `files/` dir, and the screenshot list.

The job fails on a test assertion, a non-zero `flutter test` exit, fewer than
62 screenshots, or a native crash line in logcat.

The emulator step runs `scripts/ci_e2e.sh`: it dismisses boot-time ANR dialogs
and keeps the screen on, tries the flow up to three times, then installs the
saved debug APK fresh to check a normal launch, `dinam_state.json` and both
registered alarms. It then opens the app's More tab, taps **Add widget to
home screen**, confirms Pixel Launcher's pin sheet, and fails the job unless
`dumpsys appwidget` lists `CalendarWidgetProvider` and the home-screen UI
(`home_ui.xml`) contains the widget's live text (Sunrise, Rahu kalam, Good
time); `widget-home.png` is the actual home screen captured after pinning.

## Local commands

```bash
export ANDROID_HOME=/home/ubuntu/android-sdk

cd /home/ubuntu/projects/dinam
flutter pub get
flutter analyze
flutter test test/ --reporter expanded
flutter build apk --debug
flutter build apk --release
```

The local headless `mf30` AVD (Android 11) needs software CPU emulation when
`/dev/kvm` is missing, which is very slow; CI's KVM emulator is the reliable
path. Where a local emulator is booted:

```bash
cd /home/ubuntu/projects/dinam
bash scripts/capture_screenshots.sh 1500 &
# install once so the notification permission can be pre-granted
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell pm grant app.dinam.calendar android.permission.POST_NOTIFICATIONS
flutter test integration_test/app_flows_test.dart -d emulator-5554
touch artifacts/.test-done
```

(The integration test's `_E2EPlatform` answers the notification permission
request "granted" itself, so the system dialog cannot cover the flow even
without the grant.)

## Unit / controller / widget tests (`test/`)

| File | Count | Covers |
| --- | --- | --- |
| `engine_test.dart` | 21 | **PyJHora reference comparison** (fixture `test/fixtures/pyjhora_reference.json`, PyJHora 5.0.8.5): 7 panchanga cases from 1900 to 2149 — tithi, nakshatra, yoga, karana exact; all nine grahas sign exact and degrees ≤ 0.03°; lagna sign and degrees ≤ 0.05°; civil sunrise/sunset within 4 min of PyJHora's Hindu sunrise. 3 birth charts — Rasi signs/degrees ≤ 0.05°, Navamsa signs exact, all 9 mahadasha lords and starts/ends within days over 120 years, first mahadasha's 9 antardashas, Bhinnashtakavarga 8×12 and Sarvashtakavarga exact. Plus ephemeris coverage 1900–2150, Lahiri ayanamsa, 27 Dec 2026 panchangam (Krsna Panchami, Ayilyam, Vishkambha, Kaulava, Margazhi 12, 06:33 / 18:04), tithi span boundaries, Saturn transit search, retrograde detection, Moon-sign windows, navamsa rule, 120-year Vimshottari cycle, gochara score range, Sade Sati phases |
| `core_test.dart` | 34 | Panchanga at sunset (27 Dec 2026), sunrise/sunset, Margazhi 12, week-strip tithis 5–11, 1905 spans, December 2026 festival marks (Ekadasi 4 & 20, Pradosham 6 & 21, Amavasya 8, Thiruvonam 13–14, Kiruthigai 22, Purnima 24) and Pongal 15 Jan 2027, Pradosham basis, kalam octants, Abhijit (noon ± day/30), Brahma muhurta (last two of 15 night muhurtas), 16-part Gowri, good windows avoid all kalam windows and are sorted, Drik Panchang timing anchor for New Delhi 28 Dec 2026, no Abhijit on Wednesdays, Tamil solar calendar (Nadu sunset rule + 1,095-day sequential numbering), Vimshottari start lord, Chandra alert text, shraddha date / next occurrence / text, janma star day, guidance narrative, gochara weights & ratio, Kuja dosha, navamsa, observance JSON, date/time parsing, next observance search, IST day start |
| `controller_test.dart` | 9 | Fresh load defaults + 6,540 places with states + background calls + native state sync; stored prefs round trip; theme/basis/location persistence; birth save and notification permission flow; observance CRUD + wallpaper apply/restore calls + image pick; shraddha record CRUD; wipe; navigation/overlay/calendar month helpers; moon phase extremes |
| `app_test.dart` | 8 | 360×760 dp widget tests: Today hero / panchangam card / basis toggle / theme cycle / panchangam sheet (sunrise + sunset readings) / week strip / location search; Today after birth details (For You card, gochara link, jathagam link); Calendar month grid, selection, day sheet, January 2027 Pongal, back to today; Jathagam birth dialog flow (typed date, place search) + Rasi/Navamsa + Dasha + Transits + Gochara overlay + Ashtakavarga chips + full scroll; Gochara screen day arrows and rasi expansion; More — Muhurta day arrows, Shraddham add/expand/year query/edit/remove, About and wipe; Vratham add + tithi picker + apply/restore + switch + rename + remove; dark mode across all tabs. Every step asserts `tester.takeException()` is null |
| `tamil_test.dart` | 7 | Tamil core localization (names, dates, tithi/yoga/karana, gochara, Sade Sati, shraddha, alerts, persisted language, wipe keeps language), every main tab/sub-tab and dialogs/pickers rendered in Tamil without overflow, English↔Tamil switch from More. |
| `features_test.dart` | 14 | Porutham engine and rules, muhurta finder rule checks, alert plan (45 days morning/personal/widget), 108 Namakaranam syllables, new festival marks, controller alert/backup persistence, UI for porutham, muhurta finder, calendar filters, share sheets, + Vratham, alert switches/backup/elder mode, Today date picker |

Engine tests assert against PyJHora, not hand-written expectations. The
dasha date tolerance (≤ 5 days over the 120-year cycle, ≤ 4 days on antardasha
starts) is documented in `docs/DATA.md`.

## Emulator flow (`integration_test/app_flows_test.dart`)

Boots `DinamApp` (the app widget class) with in-memory prefs, the real `NativeDinamPlatform`
(`app.dinam/native` MethodChannel) and a fixed clock (27 Dec 2026, 10:00 IST).
At each checkpoint the test renders the widget tree to a PNG with a
`RepaintBoundary` (`toImage`), writes it to `files/e2e_shots/<name>.png`,
calls the `app.dinam/e2e` log bridge (`SHOT:<name>`), and holds the frame
~1.7 s. `scripts/capture_screenshots.sh` pulls each PNG with
`adb exec-out run-as` and falls back to a raw `screencap`.

| # | Shot | What it proves |
| --- | --- | --- |
| 00 | `00_splash` | startup capture taken just after tables load (the splash animation may already have finished on a slow emulator, in which case this is the first Today frame) |
| 01 | `01_home_today` | splash done, Today hero: Panchami, பஞ்சமி, Krsna Paksham, Margazhi 12, At sunset, week strip, panchangam rows |
| 02 | `02_home_bottom` | quick tiles, next observance area and privacy note at the bottom |
| 03 | `03_home_dark` | dark palette via the theme pill |
| 04 | `04_panchangam_sheet` | full panchangam sheet: Kalam, Good windows, Gowri |
| 05 | `05_home_sunrise_basis` | sunrise basis changes the hero tithi to Chaturthi |
| 06 | `06_location_dialog` | location search with chosen place and fields |
| 07 | `07_calendar` | December 2026 grid, tithi codes, festival dots, highlights, selected day 27 |
| 08 | `08_calendar_january` | January 2027 with Pongal and Maatu Pongal in This month |
| 09 | `09_calendar_day` | selected day 27 card with tithi, nakshatra and sun times |
| 10 | `10_day_panchangam` | full panchangam sheet from the calendar day |
| 11 | `11_jathagam_empty` | Jathagam empty state with chart illustration |
| 12 | `12_birth_dialog` | birth details filled (typed date in the calendar sheet, Madurai chosen) |
| 13 | `13_jathagam_chart` | Rasi D1 chart, At a glance, Janma nakshatra day |
| 14 | `14_jathagam_grahas` | graha rows with degree, nakshatra, pada, house |
| 15 | `15_jathagam_navamsa` | Navamsa D9 chart after the toggle |
| 16 | `16_jathagam_dasha` | Running now card and Vimshottari timeline |
| 17 | `17_jathagam_dasha_expanded` | antardashas of the expanded mahadasha |
| 18 | `18_jathagam_transits` | Sade Sati card, gochara panel and button |
| 19 | `19_gochara` | Gochara screen: featured natal rasi card and all 12 rasis |
| 20 | `20_gochara_tomorrow` | next-day reading (date moves, scores recompute) |
| 21 | `21_gochara_rasi_detail` | a second rasi expanded with per-graha factors |
| 22 | `22_jathagam_ashtakavarga` | Sarvashtakavarga bars and totals |
| 23 | `23_jathagam_bav_sani` | Bhinnashtakavarga for Sani |
| 24 | `24_more` | More tab: tools, preferences, about |
| 25 | `25_muhurta` | auspicious windows and avoid list |
| 26 | `26_shraddham_empty` | Shraddham overlay empty state |
| 27 | `27_add_record` | add-record form |
| 28 | `28_shraddham_record` | record saved with next shraddha date |
| 29 | `29_shraddha_year` | shraddha year query dialog |
| 30 | `30_shraddha_result` | computed shraddha date with reason |
| 31 | `31_about` | About screen with sources and unofficial-build note |
| 32 | `32_clear_confirm` | wipe confirmation |
| 33 | `33_home_after_wipe` | fresh Today after wipe |
| 34 | `34_vratham_empty` | empty Vratham tab |
| 35 | `35_tithi_picker` | 30-tithi checkbox picker |
| 36 | `36_add_observance` | new observance form |
| 37 | `37_vratham_item` | observance saved (Pradosham, both Trayodasis) |
| 38 | `38_wallpaper_applied` | real `WallpaperManager.setBitmap` → "WALLPAPER APPLIED" |
| 39 | `39_wallpaper_restored` | real restore → "WALLPAPER RESTORED" |
| 40 | `40_rename_dialog` | rename sheet |

The test also asserts controller state (observance added, enabled/disabled and
removed, record renamed and removed, birth details saved, wipe), so a
visual-only regression cannot pass unnoticed.

## What is not covered by automation

- Picking a wallpaper image through the system DocumentsUI/photo picker; the
  apply and restore paths are covered with a real image file written to the
  app's files dir.
- The actual 00:10 / 08:00 alarm firings and the notification appearance on a
  physical phone (both alarms are asserted in `dumpsys alarm`; receiver logic
  is covered by unit tests and the same code path as 1.1.1).
- No physical phone was used; verification is emulator-only.
