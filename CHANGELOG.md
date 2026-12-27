# Changelog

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
