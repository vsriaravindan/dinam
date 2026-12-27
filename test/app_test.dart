import 'dart:convert';

import 'package:dinam/core/dinam_controller.dart';
import 'package:dinam/core/dinam_platform.dart';
import 'package:dinam/core/models.dart';
import 'package:dinam/core/prefs_store.dart';
import 'package:dinam/ui/home_shell.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Fixed "today": 27 Dec 2026, 10:00 IST (04:30 UTC).
DateTime fixedNow() => DateTime.utc(2026, 12, 27, 4, 30);

Future<DinamController> makeController({PrefsData? prefs, FakeDinamPlatform? platform}) async {
  final store = MemoryPrefsStore(prefs == null ? null : jsonEncode(prefs.toJson()));
  return DinamController(
    platform: platform ?? FakeDinamPlatform(),
    store: store,
    clock: fixedNow,
    bundle: rootBundle,
  );
}

Future<void> pumpDinam(WidgetTester tester, DinamController c) async {
  tester.view.physicalSize = const Size(720, 1520);
  tester.view.devicePixelRatio = 2.0;
  addTearDown(tester.view.reset);
  // Asset reads are real I/O; let them finish before pumping the UI.
  await tester.runAsync(() => c.load());
  await tester.pumpWidget(DinamApp(controller: c));
  await tester.pump();
  // Splash timeline: 1140 ms + reveal.
  await tester.pump(const Duration(milliseconds: 1300));
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  await tester.ensureVisible(f.last);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(f.last, warnIfMissed: false);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(ValueKey(key));
  await tester.ensureVisible(f);
  await tester.pump(const Duration(milliseconds: 50));
  await tester.tap(f, warnIfMissed: false);
  await tester.pumpAndSettle(const Duration(milliseconds: 50));
}

void expectClean(WidgetTester tester) {
  final e = tester.takeException();
  expect(e, isNull, reason: 'unexpected exception: $e');
}

void main() {
  testWidgets('today tab shows the original values and toggles basis and theme', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);
    expectClean(tester);

    expect(find.text('DINAM'), findsOneWidget);
    expect(find.text('TONIGHT'), findsOneWidget);
    expect(find.text('KRSNA'), findsOneWidget);
    expect(find.text('THEIPIRAI'), findsOneWidget);
    expect(find.text('Panchami'), findsOneWidget);
    expect(find.text('Margazhi 12  -  Ayilyam'), findsOneWidget);
    expect(find.text('06:33 AM'), findsOneWidget);
    expect(find.text('06:04 PM'), findsOneWidget);
    expect(find.text('Vishkambha'), findsOneWidget);
    expect(find.text('Kaulava'), findsOneWidget);
    expect(find.text('Krsna (theipirai) Panchami'), findsOneWidget);

    // Week strip: today highlighted and seven tithi numbers.
    expect(find.text('12/27'), findsOneWidget);

    // Basis toggle → sunrise changes tithi, nakshatra stays, title updates.
    await tapKey(tester, 'basis_toggle');
    expectClean(tester);
    expect(find.text('SUNRISE'), findsWidgets);
    expect(find.text('Chaturthi'), findsOneWidget);
    expect(find.text('Krsna (theipirai) Chaturthi'), findsOneWidget);
    expect(find.text('TITHI BY DAY  -  AT SUNRISE  -  SWIPE'), findsOneWidget);
    await tapKey(tester, 'basis_toggle');
    expect(find.text('Panchami'), findsOneWidget);

    // Theme cycles AUTO → LIGHT → DARK → AUTO.
    await tapKey(tester, 'theme_toggle');
    expect(find.text('LIGHT'), findsOneWidget);
    await tapKey(tester, 'theme_toggle');
    expect(find.text('DARK'), findsOneWidget);
    expect(c.prefs.themeMode, 'dark');
    await tapKey(tester, 'theme_toggle');
    expect(find.text('AUTO'), findsOneWidget);
    expect(c.prefs.themeMode, 'system');

    // Scroll to the bottom of Today: For You hint and footer.
    await tester.ensureVisible(find.textContaining('Add your birth details under CHART'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Add your birth details under CHART'), findsOneWidget);
    expect(find.textContaining('Tithi is computed from the Chandra - Suryan gap'), findsOneWidget);
    expectClean(tester);
  });

  testWidgets('panchangam sheet opens from the seal and from a calendar day', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);

    await tapKey(tester, 'panchangam_seal');
    expect(find.text('PANCHANGAM'), findsWidgets);
    expect(find.text('GOWRI PANCHANGAM'), findsOneWidget);
    expect(find.text('Daylight and night in eight parts each'), findsOneWidget);
    expect(find.text('Rahu kalam'), findsOneWidget);
    expect(find.text('Yamagandam'), findsOneWidget);
    expect(find.text('Kuligai'), findsOneWidget);
    expect(find.text('ABHIJIT'), findsOneWidget);
    expect(find.text('Sunday, 27 December'), findsOneWidget);
    expect(find.text('DINDIGUL'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    await tapText(tester, 'Close');
    expectClean(tester);
  });

  testWidgets('vratham: add, validate, apply/restore wallpaper, rename, remove', (tester) async {
    final platform = FakeDinamPlatform();
    final c = await makeController(platform: platform);
    await pumpDinam(tester, c);

    await tapKey(tester, 'tab_1');
    expectClean(tester);
    expect(find.text('VRATHAM WALLPAPERS'), findsOneWidget);
    expect(find.textContaining('No observances yet.'), findsOneWidget);

    // Add an observance with the default preset (Pradosham: 13, 28).
    await tapKey(tester, 'add_observance');
    expect(find.text('NEW OBSERVANCE'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('obs_name')), 'My Pradosham');
    await tester.tap(find.text('Choose tithis'));
    await tester.pumpAndSettle();
    expect(find.text('CHOOSE TITHIS'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('Sukla (valarpirai) Pratipada'), findsOneWidget);
    await tapText(tester, 'Done');
    expectClean(tester);
    await tapText(tester, 'Save');
    expectClean(tester);
    expect(c.prefs.observances.length, 1);
    expect(c.prefs.observances.first.name, 'My Pradosham');
    expect(c.prefs.observances.first.tithis, [13, 28]);
    expect(find.text('My Pradosham'), findsOneWidget);
    expect(find.textContaining('Android blocks reading your current wallpaper'), findsOneWidget);
    // Small buttons sit side by side in the row, not stacked full width.
    final applyRect = tester.getRect(find.text('Apply now'));
    final restoreRect = tester.getRect(find.text('Restore'));
    expect((applyRect.center.dy - restoreRect.center.dy).abs(), lessThan(1.0));
    expect(restoreRect.left, greaterThan(applyRect.right + 8));

    // Apply now with no wallpaper → hint flash.
    await tapText(tester, 'Apply now');
    expect(find.text('PICK A WALLPAPER FIRST'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2200));

    // Give the observance a wallpaper and restore image, then apply.
    final o = c.prefs.observances.first.copyWith(
      wallpaperUri: '/tmp/wall.jpg',
      restoreUri: '/tmp/restore.jpg',
    );
    await c.replaceObservance(o);
    await tester.pumpAndSettle();
    await tapText(tester, 'Apply now');
    expect(find.text('WALLPAPER APPLIED'), findsOneWidget);
    expect(platform.applied.last, 'manual:/tmp/wall.jpg');
    await tester.pump(const Duration(milliseconds: 2200));

    await tapText(tester, 'Restore');
    expect(find.text('WALLPAPER RESTORED'), findsOneWidget);
    expect(platform.restored.last, '/tmp/restore.jpg');
    await tester.pump(const Duration(milliseconds: 2200));

    // Toggle off → enabled false, Switch reflects it.
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.prefs.observances.first.enabled, isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(c.prefs.observances.first.enabled, isTrue);

    // Rename.
    await tapText(tester, 'Rename');
    expect(find.text('RENAME OBSERVANCE'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Pradosham v2');
    await tapText(tester, 'Save');
    expectClean(tester);
    expect(c.prefs.observances.first.name, 'Pradosham v2');
    expect(find.text('Pradosham v2'), findsOneWidget);

    // Remove.
    await tapText(tester, 'Remove');
    expectClean(tester);
    expect(c.prefs.observances, isEmpty);
    expect(find.textContaining('No observances yet.'), findsOneWidget);
  });

  testWidgets('calendar: month marks, month shift, day detail, festivals list', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_2');
    expectClean(tester);

    expect(find.text('DECEMBER  2026'), findsOneWidget);
    expect(find.text('Karthigai  -  Margazhi'), findsOneWidget);
    expect(find.byKey(const ValueKey('cal_day_27')), findsOneWidget);
    expect(find.text('LEGEND'), findsOneWidget);
    expect(find.text('Amavasya'), findsOneWidget);
    expect(find.text('Purnima'), findsOneWidget);
    expect(find.text('Ekadasi'), findsOneWidget);

    // Day 27 → panchangam sheet for that day.
    await tapKey(tester, 'cal_day_27');
    expect(find.text('Sunday, 27 December'), findsOneWidget);
    await tapText(tester, 'Close');

    // Next month: January 2027 shows Pongal in THIS MONTH.
    await tapKey(tester, 'cal_next');
    expectClean(tester);
    expect(find.text('JANUARY  2027'), findsOneWidget);
    expect(find.text('THIS MONTH'), findsOneWidget);
    expect(find.text('Pongal'), findsWidgets);
    expect(find.text('Maatu Pongal'), findsWidgets);

    // Back to December.
    await tapKey(tester, 'cal_prev');
    expect(find.text('DECEMBER  2026'), findsOneWidget);
  });

  testWidgets('shraddham: add record, year query, edit, remove', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_3');
    expectClean(tester);
    expect(find.text('SHRADDHAM DATES'), findsOneWidget);
    expect(find.textContaining('Add the date of passing'), findsOneWidget);

    await tapKey(tester, 'add_record');
    expect(find.text('ADD RECORD'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('field_record_name')), 'Thattha');
    await tapText(tester, 'Save');
    expectClean(tester);
    expect(c.prefs.records.length, 1);
    expect(find.text('Thattha'), findsOneWidget);
    expect(find.textContaining('SHRADDHAM  '), findsOneWidget);

    // Expand the row and ask for a shraddha year.
    await tapKey(tester, 'record_head_0');
    expect(find.text('Shraddha date'), findsOneWidget);
    await tapText(tester, 'Shraddha date');
    expect(find.text('SHRADDHA YEAR'), findsOneWidget);
    expect(find.text('WHICH YEAR?'), findsOneWidget);
    await tapText(tester, 'Show');
    expect(find.text('Shraddha date'), findsWidgets);
    expect(find.textContaining('Shraddha: '), findsOneWidget);
    await tapText(tester, 'Close');
    expectClean(tester);

    // Edit the name.
    await tapText(tester, 'Edit');
    expect(find.text('EDIT RECORD'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('field_record_name')), 'Paatti');
    await tapText(tester, 'Save');
    expect(c.prefs.records.first.name, 'Paatti');
    expect(find.text('Paatti'), findsOneWidget);

    // The row stays expanded after an edit; open it if it was collapsed.
    if (find.text('Remove').evaluate().isEmpty) {
      await tapKey(tester, 'record_head_0');
    }
    await tapText(tester, 'Remove');
    expect(find.text('REMOVE RECORD?'), findsOneWidget);
    await tapText(tester, 'Remove');
    expectClean(tester);
    expect(c.prefs.records, isEmpty);
    expect(find.textContaining('Add the date of passing'), findsOneWidget);
  });

  testWidgets('chart: birth details flow, rasi phala screen, about screen, wipe', (tester) async {
    final platform = FakeDinamPlatform();
    final c = await makeController(platform: platform);
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_4');
    expectClean(tester);
    expect(find.text('MY CHART'), findsOneWidget);
    expect(find.text('PEYARCHI'), findsOneWidget);
    expect(find.text('to Kadagam'), findsWidgets);

    // Birth dialog.
    await tapKey(tester, 'set_birth_details');
    expect(find.text('BIRTH DETAILS'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('field_birth_name')), 'Meera');
    // Pick a 1990 birth date through the calendar sheet's typed field.
    await tester.tap(find.byKey(const ValueKey('field_birth_date')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('calendar_typed')), '15-08-1990');
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(c.prefs.birthDate, isEmpty);
    final birthDateField = tester.widget<TextField>(
      find.descendant(of: find.byKey(const ValueKey('field_birth_date')), matching: find.byType(TextField)),
    );
    expect(birthDateField.controller!.text, '15-08-1990');
    await tester.enterText(find.byType(TextField).at(3), 'Madu');
    await tester.pumpAndSettle();
    expect(find.text('Madurai'), findsOneWidget);
    await tester.tap(find.text('Madurai'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save');
    expectClean(tester);
    expect(c.prefs.birthName, 'Meera');
    expect(c.prefs.birthPlace, 'Madurai');
    expect(c.prefs.birthMs, greaterThan(0));
    expect(platform.chandraChecks, greaterThan(0));
    expect(find.text('Meera'), findsOneWidget);
    expect(find.textContaining('CHANDRA IN '), findsOneWidget);
    expect(find.text('JANMA NAKSHATRA DAY'), findsOneWidget);
    expect(find.text('CHANDRA ASHTAMAM'), findsOneWidget);
    expect(find.textContaining('the 8th from your Chandra in'), findsOneWidget);

    // Today tab now shows personalised bullets and Rasi Phala block.
    await tapKey(tester, 'tab_0');
    expectClean(tester);
    await tester.ensureVisible(find.text('MOON TODAY'));
    expect(find.text('MOON TODAY'), findsOneWidget);
    expect(find.text('JANMA STAR'), findsOneWidget);
    expect(find.textContaining('RASI PHALA  -  '), findsOneWidget);
    expect(find.text('TODAY'), findsWidgets);
    expect(find.text('PERIOD'), findsOneWidget);

    // Rasi phala screen.
    await tapKey(tester, 'tab_4');
    await tapText(tester, 'All twelve rasi phala');
    expectClean(tester);
    expect(find.text('RASI PHALA'), findsOneWidget);
    for (var r = 0; r < 12; r++) {
      expect(find.byKey(ValueKey('rasi_row_$r')), findsOneWidget);
    }
    expect(find.textContaining("Words as printed for 2025-2027"), findsOneWidget);
    await tapKey(tester, 'rasi_back');
    expect(find.text('MY CHART'), findsOneWidget);

    // About screen + wipe.
    await tapText(tester, 'About Dinam');
    expectClean(tester);
    expect(find.text('UNOFFICIAL BUILD - the author credit or signing key was altered. This copy is not the original app.'), findsOneWidget);
    expect(find.text('Designed, developed and built by Visakan'), findsOneWidget);
    expect(find.textContaining('tithi - panchangam - vratham - shraddha'), findsOneWidget);
    await tapText(tester, 'Clear all my data');
    expect(find.text('CLEAR ALL DATA?'), findsOneWidget);
    await tapText(tester, 'Clear');
    expectClean(tester);
    expect(c.prefs.birthMs, 0);
    expect(find.text('TONIGHT'), findsOneWidget);
    expect(find.text('AUTO'), findsOneWidget);
  });

  testWidgets('location dialog searches towns and saves coordinates', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);
    await tester.ensureVisible(find.text('Change'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Change'));
    await tester.pumpAndSettle();
    expect(find.text('LOCATION'), findsWidgets);
    expect(find.text('CHOSEN PLACE'), findsOneWidget);
    expect(find.text('Dindigul'), findsWidgets);

    final search = find.widgetWithText(TextField, '').evaluate().isEmpty
        ? find.byType(TextField).first
        : find.byType(TextField).first;
    await tester.enterText(search, 'Chen');
    await tester.pumpAndSettle();
    expect(find.text('Chennai'), findsOneWidget);
    await tester.tap(find.text('Chennai'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Save');
    expectClean(tester);
    expect(c.prefs.locName, 'Chennai');
    expect(c.prefs.lat, closeTo(13.0878, 0.001));
    expect(c.prefs.lon, closeTo(80.2785, 0.001));
    expect(find.text('Chennai'), findsOneWidget);
  });

  testWidgets('date and clock pickers update a text field', (tester) async {
    final c = await makeController();
    await pumpDinam(tester, c);
    await tapKey(tester, 'tab_3');
    await tapKey(tester, 'add_record');
    // Open calendar picker from the date field, step a month, pick a day.
    await tester.tap(find.byKey(const ValueKey('field_record_date')));
    await tester.pumpAndSettle();
    expect(find.text('December  2026'), findsOneWidget);
    await tester.tap(find.text('>'));
    await tester.pumpAndSettle();
    expect(find.text('January  2027'), findsOneWidget);
    // Switch to month/year picker by tapping the title, pick 2025, Go.
    await tester.tap(find.text('January  2027'));
    await tester.pumpAndSettle();
    expect(find.text('2025'), findsWidgets);
    await tester.tap(find.text('2025').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'Go');
    expect(find.text('January  2025'), findsOneWidget);
    await tester.tap(find.text('15').last);
    await tester.pumpAndSettle();
    final dateField = tester.widget<TextField>(
      find.descendant(of: find.byKey(const ValueKey('field_record_date')), matching: find.byType(TextField)),
    );
    expect(dateField.controller!.text, '15-01-2025');
    expectClean(tester);

    // Clock picker: type a time and press Set.
    await tester.tap(find.byKey(const ValueKey('field_record_time')));
    await tester.pumpAndSettle();
    expect(find.text('HOUR'), findsOneWidget);
    expect(find.text('MINUTE'), findsOneWidget);
    await tester.tap(find.text('06').first);
    await tester.tap(find.text('45').first);
    await tester.tap(find.text('AM'));
    await tester.pumpAndSettle();
    expect(find.text('06:45 AM'), findsOneWidget);
    await tapText(tester, 'Set');
    final timeField = tester.widget<TextField>(
      find.descendant(of: find.byKey(const ValueKey('field_record_time')), matching: find.byType(TextField)),
    );
    expect(timeField.controller!.text, '06:45 AM');
    expectClean(tester);

    // Typed input path + invalid input toast.
    await tester.tap(find.byKey(const ValueKey('field_record_time')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('clock_typed')), '25:99');
    await tester.tap(find.text('Go'));
    await tester.pump();
    expect(find.text('Use 03:50 PM'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2200));
    await tester.enterText(find.byKey(const ValueKey('clock_typed')), '03:50 PM');
    await tester.tap(find.text('Go'));
    await tester.pumpAndSettle();
    expect(find.text('03:50 PM'), findsWidgets);
    await tapText(tester, 'Set');
    final timeField2 = tester.widget<TextField>(
      find.descendant(of: find.byKey(const ValueKey('field_record_time')), matching: find.byType(TextField)),
    );
    expect(timeField2.controller!.text, '03:50 PM');

    await tapText(tester, 'Cancel');
    expectClean(tester);
  });
}
