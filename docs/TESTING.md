# Testing Dinam

Everything runs on the studio's GitHub Actions rig
(`.github/workflows/android-e2e.yml`); test infrastructure is ephemeral and
nothing stays running after a job.

## Jobs

| Job | What it runs |
| --- | --- |
| `unit` | `flutter analyze` (0 issues) + `flutter test test/` — 43 Dart tests |
| `e2e` | debug APK build, KVM Android API 34 emulator (pixel_6, x86_64, google_apis), `flutter test integration_test/app_flows_test.dart -d emulator-5554` (up to 3 attempts — the live binding occasionally hangs at 0 tests passed, as in the studio's other apps), host-side `adb screencap` watcher (tag `DINAM`), relaunch + alarm/file checks, logcat |

The e2e job uploads `artifacts/`:

- `screenshots/*.png` — one real emulator capture per checkpoint (30 shots),
- `integration-test.txt` — flutter test output,
- `logcat.txt`, `alarms.txt`, `wallpaper.txt`, `app-files.txt`, `dinam_state.json`,
- `checks.txt` — alarms registered for `app.dinam.calendar` (DailyReceiver and
  ChandraAlertReceiver), files in the app's `files/` dir, and the screenshot list.

The job fails on a test assertion, a non-zero `flutter test` exit, or a native
crash line in logcat.

The emulator step runs `scripts/ci_e2e.sh`, which first dismisses boot-time
ANR dialogs and keeps the screen on, then tries the flow up to three times
(a fresh emulator occasionally traps `flutter test`'s live binding at
`0 tests passed`; the next attempt runs cleanly), and finally installs the
debug APK fresh to check a normal launch, the native state file and both
registered alarms.

## Local commands

```bash
export ANDROID_HOME="$HOME/android-sdk"
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-amd64

cd /home/ubuntu/projects/dinam
flutter pub get
flutter analyze
flutter test test/ --reporter expanded
flutter build apk --debug
flutter build apk --release
```

Run the emulator flow locally on the headless `mf30` AVD (Android 11, no KVM,
slow — see `/home/ubuntu/projects/android-emulator-mf30`):

```bash
cd /home/ubuntu/projects/android-emulator-mf30 && ./scripts/run-emulator.sh && ./scripts/wait-for-boot.sh
cd /home/ubuntu/projects/dinam
bash scripts/capture_screenshots.sh 1200 &
# install once so the notification permission can be pre-granted (otherwise the
# system permission dialog covers the birth-details step on API 33+)
flutter build apk --debug
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell pm grant app.dinam.calendar android.permission.POST_NOTIFICATIONS
flutter test integration_test/app_flows_test.dart -d emulator-5554
```

## Unit / controller / widget tests (`test/`)

| File | Covers |
| --- | --- |
| `core_test.dart` | Table lookups for 27 Dec 2026 at Dindigul (Krsna Panchami, Ayilyam, Vishkambha, Kaulava, sunrise 06:33, sunset 06:04, Margazhi 12), week strip tithis 5–11, December 2026 festival marks (Ekadasi 4 & 20, Pradosham 6 & 21, Amavasya 8, Thiruvonam 13–14, Kiruthigai 22, Purnima 24) and Pongal 14 Jan 2027, kalam octants, Abhijit, 16-part Gowri, Vimshottari dasha, Chandra alert text, rasi palan bounds & fallback, shraddha date in the same Tamil month, next occurrence, shraddha text, janma star day, guidance narrative, observance JSON round-trip, date/time parsing, next observance search, IST day start |
| `controller_test.dart` | Fresh load defaults + Dindigul places + background calls + native state sync; stored prefs round trip (theme, basis, location, birth, observances, records); theme/basis/location persistence; birth save and notification permission flow; observance CRUD + wallpaper apply/restore calls + image pick; shraddha record CRUD; wipe; navigation/overlay/calendar month helpers; moon phase extremes |
| `app_test.dart` | Eight widget tests at 360×760 dp: Today values + basis + theme cycle + For You hint + footer; panchangam sheet content; Vratham add observance with tithi picker, empty-wallpaper guard, apply/restore with a fake platform, switch, rename, remove; Calendar month marks and shift to January 2027 with Pongal, day detail sheet; Shraddham add, expand, year query result, edit, remove with confirm; Chart birth details (typed date in the calendar sheet, place search), janma nakshatra day, Ashtama, twelve-rasi phala screen, About + wipe; location search and coordinates; date picker (month shift, month/year wheel, day tap) and clock picker (chips, typed input, invalid-input toast). Every assertion checks `tester.takeException()` is null |

## Emulator flow (`integration_test/app_flows_test.dart`)

Boots `DinamApp` with in-memory prefs, the real `NativeDinamPlatform`
(`app.dinam/native` MethodChannel) and a fixed clock (27 Dec 2026, 10:00 IST)
so values are deterministic. Each checkpoint calls the `app.dinam/e2e` log
bridge → `Log.i("DINAM", "SHOT:<name>")` and holds the frame ~1.7 s while
`scripts/capture_screenshots.sh` saves `adb exec-out screencap -p`.

At each checkpoint the test renders the widget tree to a PNG with a
`RepaintBoundary` (`toImage`) and saves it to `files/e2e_shots/<name>.png`
before writing the `SHOT:<name>` marker; `scripts/capture_screenshots.sh`
pulls that PNG through `adb exec-out run-as` (debug build) and falls back to
a raw `screencap` when the file is not available.

Checkpoints:

| # | Shot | What it proves |
| --- | --- | --- |
| 01 | `01_home_today` | splash done, Panchami, Margazhi 12 – Ayilyam, week strip, panchangam card |
| 02 | `02_home_bottom` | For You hint and footer |
| 03 | `03_home_dark` | dark palette via the theme pill |
| 04 | `04_panchangam_sheet` | full panchangam sheet with Gowri |
| 05 | `05_home_sunrise_basis` | sunrise basis changes tithi to Chaturthi |
| 06 | `06_location_dialog` | place search finds Chennai, lat/lon filled |
| 07 | `07_vratham_empty` | empty Vratham tab |
| 08 | `08_tithi_picker` | 30-tithi checkbox picker |
| 09 | `09_add_observance` | new observance form |
| 10 | `10_vratham_item` | observance saved (Pradosham, Trayodasi both pakshas) |
| 11 | `11_wallpaper_applied` | real `WallpaperManager.setBitmap` → "WALLPAPER APPLIED" |
| 12 | `12_wallpaper_restored` | real restore → "WALLPAPER RESTORED" |
| 13 | `13_rename_dialog` | rename sheet |
| 14 | `14_calendar` | December 2026 grid, glyphs, legend |
| 15 | `15_calendar_january` | January 2027 with Pongal in This month |
| 16 | `16_day_panchangam` | day 27 panchangam sheet from the grid |
| 17 | `17_shraddham_empty` | empty Shraddham tab |
| 18 | `18_add_record` | add-record form |
| 19 | `19_shraddham_record` | record with SHRADDHAM date pill |
| 20 | `20_shraddham_actions` | expanded actions |
| 21 | `21_year_dialog` | shraddha year query |
| 22 | `22_shraddha_result` | computed shraddha date with reason |
| 23 | `23_chart_empty` | empty Chart tab + Peyarchi table |
| 24 | `24_birth_dialog` | birth details filled (date via picker, Madurai) |
| 25 | `25_chart_filled` | chart with Chandra pill, janma star ring, Ashtama |
| 26 | `26_chart_bottom` | Peyarchi end + rasi/about buttons |
| 27 | `27_rasi_phala` | twelve-rasi phala screen |
| 28 | `28_about` | About screen with unofficial-build note |
| 29 | `29_clear_confirm` | wipe confirmation |
| 30 | `30_home_after_wipe` | back to a fresh Today tab |

The test also asserts the controller state transitions (observance added and
removed, wallpaper strings, record name edit, birth details saved, wipe), so a
visual-only regression cannot pass unnoticed.

## What is not covered by automation

- Picking a wallpaper image through the system DocumentsUI/photo picker (the
  emulator's picker is unreliable under software rendering); the apply and
  restore paths are covered with a real image file written to the app's
  files dir.
- The actual 00:10 / 08:00 alarm firings and the notification's appearance on
  a real device (the alarms are asserted in `dumpsys alarm`, and the receiver
  logic is a direct port of the original that the unit tests exercise for the
  message text).
