import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:flutter/foundation.dart';

import 'dinam_platform.dart';
import 'models.dart';
import 'prefs_store.dart';
import 'rasi_palan.dart';
import 'tithi.dart';

/// The single source of truth for the app: persisted preferences, loaded
/// tables, the current tab and every action that changes them.
class DinamController extends ChangeNotifier {
  DinamController({
    required this.platform,
    required this.store,
    DateTime Function()? clock,
    AssetBundle? bundle,
  })  : _clock = clock ?? DateTime.now,
        _bundle = bundle ?? rootBundle;

  final DinamPlatform platform;
  final PrefsStore store;
  final DateTime Function() _clock;
  final AssetBundle _bundle;

  PrefsData prefs = PrefsData();
  bool loaded = false;
  List<(String, double, double)> places = const [];

  int tab = 0;
  bool aboutOpen = false;
  bool rasiOpen = false;
  int tabDirection = 0;
  int? calYear;
  int? calMonth;
  bool moonSweepDone = false;

  /// Set to true once the splash reveal has happened (UI-only).
  bool contentReady = false;
  bool revealPending = false;
  bool splashShown = false;

  String? _filesDir;

  int get nowMs => _clock().millisecondsSinceEpoch;
  DateTime get now => _clock();

  Tithi get t => Tithi.instance;
  double get lat => prefs.lat;
  double get lon => prefs.lon;

  bool get hasBirth => prefs.birthMs != 0 && prefs.natalMoon >= 0;

  int basisMoment(int ms) => prefs.tithiBasis == 'sunrise'
      ? Tithi.instance.sunriseFor(ms, lat, lon)
      : Tithi.instance.sunsetFor(ms, lat, lon);

  Future<void> load() async {
    try {
      final raw = await store.read();
      if (raw != null && raw.isNotEmpty) {
        prefs = PrefsData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      }
    } catch (_) {
      prefs = PrefsData();
    }
    await Tithi.instance.load(_bundle);
    try {
      final raw = await _bundle.loadString('assets/data/places.json');
      final arr = (jsonDecode(raw) as Map<String, dynamic>)['places'] as List<dynamic>;
      places = arr
          .map((e) => (
                (e as List<dynamic>)[0] as String,
                ((e)[1] as num).toDouble(),
                ((e)[2] as num).toDouble(),
              ))
          .toList();
    } catch (_) {
      places = const [
        ('Dindigul', 10.3624, 77.9695),
        ('Karur', 10.9601, 78.0766),
        ('Chennai', 13.0827, 80.2707),
        ('Madurai', 9.9252, 78.1198),
        ('Coimbatore', 11.0168, 76.9558),
      ];
    }
    try {
      RasiPalan.instance.loadText(await _bundle.loadString('assets/data/rasi_palan.txt'));
    } catch (_) {}
    loaded = true;
    notifyListeners();
    // Same background work the original starts in onCreate.
    await _save(notify: false);
    unawaited(platform.scheduleJobs());
    unawaited(platform.evaluateNow());
    unawaited(platform.checkChandraNow());
  }

  Future<String> filesDir() async => _filesDir ??= await store.filesDir();

  Map<String, dynamic> nativeState() => {
        'lat': prefs.lat,
        'lon': prefs.lon,
        'tithiBasis': prefs.tithiBasis,
        'natalMoon': prefs.natalMoon,
        'observances': prefs.observances.map((o) => o.toJson()).toList(),
      };

  Future<void> _save({bool notify = true}) async {
    try {
      await store.write(jsonEncode(prefs.toJson()));
    } catch (_) {}
    unawaited(platform.syncState(jsonEncode(nativeState())));
    if (notify) notifyListeners();
  }

  // ---------------------------------------------------------------- theme
  Future<void> cycleTheme() async {
    final cur = prefs.themeMode;
    prefs.themeMode = cur == 'system' ? 'light' : (cur == 'light' ? 'dark' : 'system');
    await _save();
  }

  // ------------------------------------------------------------- location
  Future<void> toggleBasis() async {
    prefs.tithiBasis = prefs.tithiBasis == 'sunrise' ? 'sunset' : 'sunrise';
    await _save();
  }

  Future<void> setLocation(String name, double lat, double lon) async {
    prefs.locName = name;
    prefs.lat = lat;
    prefs.lon = lon;
    await _save();
  }

  // ---------------------------------------------------------------- birth
  Future<void> saveBirth({
    required int birthMs,
    required int natalMoon,
    required int natalNak,
    required String name,
    required String isoDate,
    required String hhmm,
    required String place,
  }) async {
    prefs.birthMs = birthMs;
    prefs.natalMoon = natalMoon;
    prefs.natalNak = natalNak;
    prefs.birthName = name.trim().isEmpty ? 'Me' : name;
    prefs.birthDate = isoDate;
    prefs.birthTime = hhmm;
    prefs.birthPlace = place.trim().isEmpty ? 'Custom' : place;
    await _save();
    unawaited(platform.scheduleJobs());
    unawaited(platform.checkChandraNow());
  }

  Future<bool> askNotifications({required bool force}) async {
    if (prefs.notifAsked && !force) return false;
    prefs.notifAsked = true;
    unawaited(_save(notify: false));
    return platform.requestNotificationPermission();
  }

  // ---------------------------------------------------------- observances
  Future<void> addObservance(Observance o) async {
    prefs.observances = [...prefs.observances, o];
    await _save();
  }

  Future<void> replaceObservance(Observance o) async {
    prefs.observances = [
      for (final e in prefs.observances) e.id == o.id ? o : e,
    ];
    await _save();
  }

  Future<void> removeObservance(String id) async {
    prefs.observances = prefs.observances.where((e) => e.id != id).toList();
    await _save();
  }

  Future<void> setObservanceEnabled(String id, bool enabled) async {
    prefs.observances = [
      for (final e in prefs.observances) e.id == id ? e.copyWith(enabled: enabled) : e,
    ];
    await _save();
  }

  Future<String> applyObservanceWallpaper(Observance o) async {
    await platform.captureWallpaper();
    return platform.applyWallpaper(o.wallpaperUri, manual: true);
  }

  Future<String> restoreObservanceWallpaper(Observance o) =>
      platform.restoreWallpaper(o.restoreUri);

  Future<String?> pickImage() async {
    final dir = await filesDir();
    return platform.pickImageFile(dir);
  }

  // ------------------------------------------------------------- records
  Future<void> saveRecord(int index, ShraddhaRecord r) async {
    final list = [...prefs.records];
    if (index >= 0 && index < list.length) {
      list[index] = r;
    } else {
      list.add(r);
    }
    prefs.records = list;
    await _save();
  }

  Future<void> removeRecordAt(int index) async {
    final list = [...prefs.records];
    if (index >= 0 && index < list.length) list.removeAt(index);
    prefs.records = list;
    await _save();
  }

  // ---------------------------------------------------------------- wipe
  Future<void> wipeAll() async {
    prefs = PrefsData();
    tab = 0;
    aboutOpen = false;
    rasiOpen = false;
    calYear = null;
    calMonth = null;
    await store.wipeFiles();
    await _save();
  }

  // ---------------------------------------------------------- navigation
  void setTab(int i) {
    if (i > tab) {
      tabDirection = 1;
    } else if (i < tab) {
      tabDirection = -1;
    } else {
      tabDirection = 0;
    }
    tab = i;
    aboutOpen = false;
    rasiOpen = false;
    notifyListeners();
  }

  void openAbout() {
    aboutOpen = true;
    rasiOpen = false;
    tabDirection = 0;
    notifyListeners();
  }

  void openRasi() {
    rasiOpen = true;
    aboutOpen = false;
    tabDirection = 0;
    notifyListeners();
  }

  void closeOverlay() {
    aboutOpen = false;
    rasiOpen = false;
    notifyListeners();
  }

  void shiftCalendarMonth(int delta) {
    var m = (calMonth ?? Tithi.local(nowMs).month - 1) + delta;
    var y = calYear ?? Tithi.local(nowMs).year;
    if (m < 0) {
      m = 11;
      y--;
    }
    if (m > 11) {
      m = 0;
      y++;
    }
    calMonth = m;
    calYear = y;
    notifyListeners();
  }

  void markMoonSweepDone() {
    moonSweepDone = true;
  }

  /// `(luminosity 0..1, waning)` at [momentMs] from the running tithi.
  (double, bool) moonPhaseAt(int momentMs) {
    final th = Tithi.instance.at(momentMs);
    final n = th[0];
    final start = th[1] * 60000;
    final end = th[2] * 60000;
    double travelled;
    if (end > start) {
      travelled = ((momentMs - start) / (end - start)).clamp(0.0, 1.0);
    } else {
      travelled = 0.5;
    }
    final tau = (n - 1) + travelled;
    final k = (1.0 - _cosDeg(12.0 * tau)) / 2.0;
    return (k, n > 15);
  }

  static double _cosDeg(double degrees) =>
      math.cos(degrees * 3.141592653589793 / 180.0);
}
