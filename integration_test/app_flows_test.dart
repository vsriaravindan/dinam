import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dinam/core/dinam_controller.dart';
import 'package:dinam/core/dinam_platform.dart';
import 'package:dinam/core/prefs_store.dart';
import 'package:dinam/ui/home_shell.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

/// 72×152 test wallpaper (gold → teal gradient) used for the real
/// WallpaperManager apply/restore check.
const String kTestWallB64 =
    '/9j/4AAQSkZJRgABAQAAAAAAAAD/2wBDAAMCAgICAgMCAgIDAwMDBAYEBAQEBAgGBgUGCQgKCgkICQkKDA8MCgsOCwkJDRENDg8QEBEQCgwSExIQEw8QEBD/2wBDAQMDAwQDBAgEBAgQCwkLEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBD/wAARCACYAEgDAREAAhEBAxEB/8QAFgABAQEAAAAAAAAAAAAAAAAAAAQH/8QAGhAAAwEBAQEAAAAAAAAAAAAAAAETYVFi8P/EABcBAQEBAQAAAAAAAAAAAAAAAAAEBwj/xAAWEQEBAQAAAAAAAAAAAAAAAAAAEhP/2gAMAwEAAhEDEQA/ANzq8OWIa7RV4IKKvBBRV4IKKvBBRV4IKKvBBRV4IKKvBBSOr6Vwmsq+iCyr6ILKvogsq+iCyr6ILKvogsq+iCyr6ILR10qhLZXRBZXRBZXRBZXRBZXRBZXRBZXRBZXRBaOvorhNRX0IKK+hBRX0IKK+hBRX0IKK+hBRX0IKK+hBSOq0qhLRVaIKKrRBRVaIKKrRBRVaIKKrRBRVaIKKrRBSOr6V5prKvozLKvozLKvozLKvozLKvozLKvozLKvozLKvozLR10qhLZXRBZXRBZXRBZXRBZXRBZXRBZXRBZXRBaSr+ZXCayr+Ygsq/mILKv5iCyr+Ygsq/mILKv5iCyr+Ygsq/mILRU0qhLZTRBZTRBZTRBZTRBZTRBZTRBZTRBZTRBaSulcJrK6ILK6ILK6ILK6ILK6ILK6ILK6ILK6ILR1XSuE1lV0QWVXRBZVdEFlV0QWVXRBZVdEFlV0QWVXRBaOulUJbK6ILK6ILK6ILK6ILK6ILK6ILK6ILK6ILR1fSuE1lX0QWVfRBZV9EFlX0QWVfRBZV9EFlX0QWVfRBaOulWaWyujMsrozLK6MyyujMsrozLK6MyyujMsrozLSVfSuE1FX0QUVfRBRV9EFFX0QUVfRBRV9EFFX0QUVfRBSKq6VQlsquiCyq6ILKrogsquiCyq6ILKrogsquiCyq6ILR1wrhNZXBBZXBBZXBBZXBBZXBBZXBBZXBBZXBBaOulUJbK6ILK6ILK6ILK6ILK6ILK6ILK6ILK6ILSVK4S2VEFlRBZUQWVEFlRBZUQWVEFlRBb//Z';

/// Native platform used for the wallpaper/alarm calls, except that the
/// notification-permission prompt is answered "granted" here so the OS dialog
/// cannot cover the screen during the scripted flow.
class _E2EPlatform implements DinamPlatform {
  final NativeDinamPlatform _real = NativeDinamPlatform();

  @override
  Future<String> applyWallpaper(String path, {required bool manual}) =>
      _real.applyWallpaper(path, manual: manual);

  @override
  Future<bool> captureWallpaper() => _real.captureWallpaper();

  @override
  Future<String> restoreWallpaper(String fallbackPath) => _real.restoreWallpaper(fallbackPath);

  @override
  Future<void> scheduleJobs() => _real.scheduleJobs();

  @override
  Future<void> evaluateNow() => _real.evaluateNow();

  @override
  Future<void> checkChandraNow() => _real.checkChandraNow();

  @override
  Future<void> syncState(String stateJson) => _real.syncState(stateJson);

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<String?> pickImageFile(String filesDir) => _real.pickImageFile(filesDir);
}

/// Fails fast with a readable message if a pump never completes (for example
/// when the app stops receiving frames).
Future<T> withTimeout<T>(Future<T> future, String what, {int seconds = 45}) async {
  var done = false;
  final completer = Completer<T>();
  final timer = Timer(Duration(seconds: seconds), () {
    if (!done) {
      done = true;
      completer.completeError(TestFailure('timed out after ${seconds}s waiting for $what'));
    }
  });
  future.then((value) {
    if (done) return;
    done = true;
    timer.cancel();
    completer.complete(value);
  }, onError: (Object e, StackTrace st) {
    if (done) return;
    done = true;
    timer.cancel();
    completer.completeError(e, st);
  });
  return completer.future;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Dinam full flow on a real Android emulator', (tester) async {
    const e2e = MethodChannel('app.dinam/e2e');
    final shotKey = GlobalKey();
    Future<void> shotLive(String name) async {
      // 1) Render the current widget tree to a PNG inside the app and save it
      //    to filesDir/e2e_shots/<name>.png. The host watcher pulls this file
      //    through `adb exec-out run-as` when it sees the marker below, so
      //    every checkpoint has a real rendered frame even if the emulator's
      //    own screen is covered by a system dialog.
      try {
        final boundary = shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final dpr = MediaQuery.devicePixelRatioOf(shotKey.currentContext!);
        final image = await boundary.toImage(pixelRatio: dpr);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        final dir = await getApplicationSupportDirectory();
        final f = File('${dir.path}/e2e_shots/$name.png');
        await f.parent.create(recursive: true);
        await f.writeAsBytes(data!.buffer.asUint8List(), flush: true);
      } catch (e) {
        // ignore: avoid_print
        print('DINAM_SHOT_CAPTURE_FAILED:$name:$e');
      }
      // 2) Log a marker for the host watcher (also takes a raw screencap as a
      //    fallback when the in-app PNG could not be pulled).
      try {
        await e2e.invokeMethod<void>('log', 'SHOT:$name');
      } catch (_) {
        // ignore: avoid_print
        print('DINAM_SHOT:$name');
      }
      await withTimeout(tester.pump(const Duration(milliseconds: 1700)), 'shot $name', seconds: 20);
    }

    Future<void> settle() => withTimeout(
          tester.pumpAndSettle(
            const Duration(milliseconds: 100),
            EnginePhase.sendSemanticsUpdate,
            const Duration(seconds: 60),
          ),
          'frame settle',
          seconds: 50,
        );

    Future<void> shot(String name) async {
      await settle();
      await shotLive(name);
    }

    Future<void> tapKey(String key) async {
      final f = find.byKey(ValueKey(key));
      await withTimeout(tester.ensureVisible(f), 'ensureVisible $key', seconds: 15);
      await withTimeout(tester.pump(const Duration(milliseconds: 80)), 'pump before $key', seconds: 15);
      await tester.tap(f);
      await settle();
    }

    Future<void> tapText(String text) async {
      final f = find.text(text);
      await withTimeout(tester.ensureVisible(f.last), 'ensureVisible $text', seconds: 15);
      await withTimeout(tester.pump(const Duration(milliseconds: 80)), 'pump before $text', seconds: 15);
      await tester.tap(f.last);
      await settle();
    }

    Future<void> waitForText(String text, {int seconds = 25}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (DateTime.now().isBefore(end)) {
        await withTimeout(tester.pump(const Duration(milliseconds: 250)), 'waitForText $text', seconds: 15);
        if (find.text(text).evaluate().isNotEmpty) return;
      }
    }

    Future<void> typeInto(Finder finder, String text) async {
      // Typing goes through the simulated text-input channel while the real
      // soft keyboard is attached; a prefilled field can get a late composing
      // update from the IME, so clear first, type, and verify the field really
      // holds the text before moving on.
      final editable = find.descendant(of: finder, matching: find.byType(EditableText), matchRoot: true);
      String current() => tester.state<EditableTextState>(editable).textEditingValue.text;
      await withTimeout(tester.tap(finder), 'tap field', seconds: 15);
      await withTimeout(tester.pump(const Duration(milliseconds: 150)), 'pump field', seconds: 15);
      for (var attempt = 0; attempt < 4; attempt++) {
        await withTimeout(tester.enterText(finder, ''), 'clear field', seconds: 15);
        await withTimeout(tester.pump(const Duration(milliseconds: 200)), 'pump after clear', seconds: 15);
        await withTimeout(tester.enterText(finder, text), 'enter text', seconds: 15);
        await withTimeout(tester.pump(const Duration(milliseconds: 350)), 'pump after enter', seconds: 15);
        if (current() == text) break;
      }
      FocusManager.instance.primaryFocus?.unfocus();
      await withTimeout(tester.pump(const Duration(milliseconds: 300)), 'pump after unfocus', seconds: 15);
      expect(current(), text, reason: 'text field should hold "$text"');
    }

    // ---------------------------------------------------------------- boot
    final platform = _E2EPlatform();
    final c = DinamController(
      platform: platform,
      store: MemoryPrefsStore(),
      clock: () => DateTime.utc(2026, 12, 27, 4, 30),
    );
    await tester.pumpWidget(RepaintBoundary(key: shotKey, child: DinamApp(controller: c)));
    // Let the tables load and the splash finish.
    for (var i = 0; i < 80 && !c.loaded; i++) {
      await withTimeout(tester.pump(const Duration(milliseconds: 150)), 'boot wait', seconds: 20);
    }
    expect(c.loaded, isTrue);
    await withTimeout(tester.pump(const Duration(milliseconds: 1400)), 'splash wait', seconds: 20);
    await settle();
    expect(find.text('Panchami'), findsOneWidget);
    await shot('01_home_today');

    // Bottom of Today.
    await withTimeout(tester.ensureVisible(find.textContaining('Add your birth details under CHART')), 'ensureVisible hint', seconds: 15);
    await settle();
    await shot('02_home_bottom');
    await withTimeout(tester.ensureVisible(find.text('TONIGHT')), 'ensureVisible header', seconds: 15);
    await settle();

    // Dark theme then back to AUTO.
    await tapKey('theme_toggle');
    await tapKey('theme_toggle');
    expect(find.text('DARK'), findsOneWidget);
    await shot('03_home_dark');
    await tapKey('theme_toggle');
    expect(find.text('AUTO'), findsOneWidget);

    // Panchangam sheet.
    await tapKey('panchangam_seal');
    expect(find.text('GOWRI PANCHANGAM'), findsOneWidget);
    await shot('04_panchangam_sheet');
    await tapText('Close');

    // Sunrise basis.
    await tapKey('basis_toggle');
    expect(find.text('Chaturthi'), findsOneWidget);
    await shot('05_home_sunrise_basis');
    await tapKey('basis_toggle');
    expect(find.text('Panchami'), findsOneWidget);

    // Location: search and save Chennai, then put Dindigul back.
    await withTimeout(tester.ensureVisible(find.text('Change')), 'ensureVisible Change', seconds: 15);
    await settle();
    await tapText('Change');
    expect(find.text('CHOSEN PLACE'), findsOneWidget);
    await typeInto(find.byType(TextField).first, 'Chen');
    await settle();
    expect(find.text('Chennai'), findsOneWidget);
    await tapText('Chennai');
    await shot('06_location_dialog');
    await tapText('Save');
    expect(find.text('Chennai'), findsOneWidget);
    await withTimeout(tester.ensureVisible(find.text('Change')), 'ensureVisible Change', seconds: 15);
    await settle();
    await tapText('Change');
    await typeInto(find.byType(TextField).first, 'Dindigul');
    await settle();
    await withTimeout(tester.tap(find.text('Dindigul').last), 'tap Dindigul', seconds: 15);
    await settle();
    await tapText('Save');
    expect(c.prefs.locName, 'Dindigul');

    // ------------------------------------------------------------- vratham
    await tapKey('tab_1');
    expect(find.text('VRATHAM WALLPAPERS'), findsOneWidget);
    await shot('07_vratham_empty');

    await tapKey('add_observance');
    expect(find.text('NEW OBSERVANCE'), findsOneWidget);
    await typeInto(find.byKey(const ValueKey('obs_name')), 'Pradosham');
    await tapText('Choose tithis');
    expect(find.text('CHOOSE TITHIS'), findsOneWidget);
    await shot('08_tithi_picker');
    await tapText('Done');
    await shot('09_add_observance');
    await tapText('Save');
    expect(c.prefs.observances.length, 1);
    expect(find.text('Pradosham'), findsOneWidget);
    await shot('10_vratham_item');

    // Real wallpaper apply + restore through WallpaperManager.
    final dir = await getApplicationSupportDirectory();
    final wallPath = '${dir.path}/wall_test.jpg';
    await File(wallPath).writeAsBytes(base64Decode(kTestWallB64), flush: true);
    await c.replaceObservance(c.prefs.observances.first.copyWith(
      wallpaperUri: wallPath,
      restoreUri: wallPath,
    ));
    await settle();
    await tapText('Apply now');
    await waitForText('WALLPAPER APPLIED');
    expect(find.text('WALLPAPER APPLIED'), findsOneWidget);
    await shot('11_wallpaper_applied');
    await withTimeout(tester.pump(const Duration(milliseconds: 2200)), 'flash hide', seconds: 20);
    await settle();
    await tapText('Restore');
    await waitForText('WALLPAPER RESTORED');
    expect(find.text('WALLPAPER RESTORED'), findsOneWidget);
    await shot('12_wallpaper_restored');
    await withTimeout(tester.pump(const Duration(milliseconds: 2200)), 'flash hide', seconds: 20);
    await settle();

    // Toggle off then on.
    await withTimeout(tester.tap(find.byType(Switch)), 'tap switch', seconds: 15);
    await settle();
    expect(c.prefs.observances.first.enabled, isFalse);
    await withTimeout(tester.tap(find.byType(Switch)), 'tap switch', seconds: 15);
    await settle();
    expect(c.prefs.observances.first.enabled, isTrue);

    // Rename.
    await tapText('Rename');
    expect(find.text('RENAME OBSERVANCE'), findsOneWidget);
    await typeInto(find.byType(TextField).last, 'Pradosham v2');
    await shot('13_rename_dialog');
    await tapText('Save');
    expect(find.text('Pradosham v2'), findsOneWidget);

    // Remove.
    await tapText('Remove');
    expect(c.prefs.observances, isEmpty);
    expect(find.textContaining('No observances yet.'), findsOneWidget);

    // ------------------------------------------------------------ calendar
    await tapKey('tab_2');
    expect(find.text('DECEMBER  2026'), findsOneWidget);
    await shot('14_calendar');
    await tapKey('cal_next');
    expect(find.text('JANUARY  2027'), findsOneWidget);
    expect(find.text('Pongal'), findsWidgets);
    await shot('15_calendar_january');
    await tapKey('cal_prev');
    await tapKey('cal_day_27');
    expect(find.text('Sunday, 27 December'), findsOneWidget);
    await shot('16_day_panchangam');
    await tapText('Close');

    // ----------------------------------------------------------- shraddham
    await tapKey('tab_3');
    await shot('17_shraddham_empty');
    await tapKey('add_record');
    await typeInto(find.byKey(const ValueKey('field_record_name')), 'Thattha');
    await shot('18_add_record');
    await tapText('Save');
    expect(find.text('Thattha'), findsOneWidget);
    expect(find.textContaining('SHRADDHAM  '), findsOneWidget);
    await shot('19_shraddham_record');
    await tapKey('record_head_0');
    await shot('20_shraddham_actions');
    await tapText('Shraddha date');
    expect(find.text('SHRADDHA YEAR'), findsOneWidget);
    await shot('21_year_dialog');
    await tapText('Show');
    expect(find.textContaining('Shraddha: '), findsOneWidget);
    await shot('22_shraddha_result');
    await tapText('Close');

    // Edit name.
    if (find.text('Edit').evaluate().isEmpty) await tapKey('record_head_0');
    await tapText('Edit');
    await typeInto(find.byKey(const ValueKey('field_record_name')), 'Paatti');
    await tapText('Save');
    expect(c.prefs.records.first.name, 'Paatti');
    expect(find.text('Paatti'), findsOneWidget);

    // Remove with confirmation.
    if (find.text('Remove').evaluate().isEmpty) await tapKey('record_head_0');
    await tapText('Remove');
    expect(find.text('REMOVE RECORD?'), findsOneWidget);
    await tapText('Remove');
    expect(c.prefs.records, isEmpty);
    expect(find.textContaining('Add the date of passing'), findsOneWidget);

    // --------------------------------------------------------------- chart
    await tapKey('tab_4');
    await shot('23_chart_empty');
    await tapKey('set_birth_details');
    expect(find.text('BIRTH DETAILS'), findsOneWidget);
    await typeInto(find.byKey(const ValueKey('field_birth_name')), 'Meera');
    await withTimeout(tester.tap(find.byKey(const ValueKey('field_birth_date'))), 'tap birth date', seconds: 15);
    await settle();
    await typeInto(find.byKey(const ValueKey('calendar_typed')), '15-08-1990');
    await tapText('Go');
    expect(find.text('BIRTH DETAILS'), findsOneWidget);
    // PlaceField: type in the search box (inside the still-open birth dialog).
    final birthSearch = find.byType(TextField).at(3);
    await typeInto(birthSearch, 'Madu');
    await settle();
    expect(find.text('Madurai'), findsOneWidget);
    await withTimeout(tester.tap(find.text('Madurai')), 'tap Madurai', seconds: 15);
    await settle();
    await shot('24_birth_dialog');
    await tapText('Save');
    expect(c.prefs.birthName, 'Meera');
    expect(c.prefs.birthPlace, 'Madurai');
    expect(find.text('Meera'), findsOneWidget);
    expect(find.text('JANMA NAKSHATRA DAY'), findsOneWidget);
    expect(find.text('CHANDRA ASHTAMAM'), findsOneWidget);
    await shot('25_chart_filled');

    await withTimeout(tester.ensureVisible(find.text('All twelve rasi phala')), 'ensureVisible rasi button', seconds: 15);
    await settle();
    await shot('26_chart_bottom');
    await tapText('All twelve rasi phala');
    expect(find.text('RASI PHALA'), findsOneWidget);
    await shot('27_rasi_phala');
    await tapKey('rasi_back');

    await tapText('About Dinam');
    expect(find.textContaining('UNOFFICIAL BUILD'), findsOneWidget);
    await shot('28_about');
    await tapText('Clear all my data');
    await shot('29_clear_confirm');
    await tapText('Clear');
    expect(c.prefs.birthMs, 0);
    expect(find.text('TONIGHT'), findsOneWidget);
    expect(find.text('Panchami'), findsOneWidget);
    await shot('30_home_after_wipe');

    // Done marker for the host watcher.
    try {
      await e2e.invokeMethod<void>('log', 'DONE');
    } catch (_) {}
  }, timeout: const Timeout(Duration(minutes: 14)));
}
