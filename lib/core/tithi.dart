import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

/// Offset of IST from UTC in milliseconds.
const int istOffsetMs = 19800000;

/// A span of a day given in absolute epoch milliseconds.
class Span {
  const Span(this.name, this.start, this.end);
  final String name;
  final int start;
  final int end;
}

/// Lookup tables shipped with the app (1950–2100).
///
/// The tables are the same compact sign-change lists the original Dinam app
/// reads from its assets: every row is `[signIndex, startMinute]` where the
/// minute is counted from 1950-01-01T00:00Z.
class Tithi {
  Tithi._();
  static final Tithi instance = Tithi._();

  static const double tz = 5.5;
  static const int _istOffset = istOffsetMs;

  bool loaded = false;

  late List<int> _tN;
  late List<int> _tStart;
  late List<int> _iSign;
  late List<int> _iStart;
  late List<int> _ySign;
  late List<int> _yStart;
  late List<int> _nSign;
  late List<int> _nStart;
  late List<int> _mSign;
  late List<int> _mStart;
  final Map<String, List<int>> _gSign = {};
  final Map<String, List<int>> _gStart = {};

  static const List<String> names = [
    'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami', 'Shashthi',
    'Saptami', 'Ashtami', 'Navami', 'Dasami', 'Ekadasi', 'Dwadasi',
    'Trayodasi', 'Chaturdasi', 'Amavasya',
  ];
  static const List<String> signs = [
    'Mesham', 'Rishabam', 'Mithunam', 'Kadagam', 'Simmam', 'Kanni',
    'Thulaam', 'Vrichigam', 'Dhanusu', 'Makaram', 'Kumbam', 'Meenam',
  ];
  static const List<String> nakshatras = [
    'Ashwini', 'Bharani', 'Karthigai', 'Rohini', 'Mirugashirisham',
    'Thiruvathirai', 'Punarpoosam', 'Poosam', 'Ayilyam', 'Magam', 'Pooram',
    'Uthiram', 'Hastham', 'Chithirai', 'Swathi', 'Vishakam', 'Anusham',
    'Kettai', 'Moolam', 'Pooradam', 'Uthiradam', 'Thiruvonam', 'Avittam',
    'Sadhayam', 'Poorattathi', 'Uthirattathi', 'Revathi',
  ];
  static const List<String> months = [
    'Chithirai', 'Vaikasi', 'Aani', 'Aadi', 'Aavani', 'Purattasi',
    'Aippasi', 'Karthigai', 'Margazhi', 'Thai', 'Maasi', 'Panguni',
  ];

  static final int baseMs = utcMs(1950, 1, 1, 0, 0);

  /// Loads every ephemeris table. [bundle] defaults to [rootBundle].
  Future<void> load([AssetBundle? bundle]) async {
    if (loaded) return;
    final b = bundle ?? rootBundle;
    final t = _rows(await b.loadString('assets/data/tithi.json'));
    _tN = t.$1;
    _tStart = t.$2;
    final ing = _rows(await b.loadString('assets/data/ingress.json'));
    _iSign = ing.$1;
    _iStart = ing.$2;
    final mo = _rows(await b.loadString('assets/data/moon.json'));
    _mSign = mo.$1;
    _mStart = mo.$2;
    final nk = _rows(await b.loadString('assets/data/nak.json'));
    _nSign = nk.$1;
    _nStart = nk.$2;
    final yg = _rows(await b.loadString('assets/data/yoga.json'));
    _ySign = yg.$1;
    _yStart = yg.$2;
    final gh = jsonDecode(await b.loadString('assets/data/graha.json')) as Map<String, dynamic>;
    final planets = gh['planets'] as Map<String, dynamic>;
    _gSign.clear();
    _gStart.clear();
    for (final entry in planets.entries) {
      final arr = entry.value as List<dynamic>;
      final sg = List<int>.filled(arr.length, 0);
      final st = List<int>.filled(arr.length, 0);
      for (var i = 0; i < arr.length; i++) {
        final r = arr[i] as List<dynamic>;
        sg[i] = (r[0] as num).toInt();
        st[i] = (r[1] as num).toInt();
      }
      _gSign[entry.key] = sg;
      _gStart[entry.key] = st;
    }
    loaded = true;
  }

  static (List<int>, List<int>) _rows(String raw) {
    final rows = (jsonDecode(raw) as Map<String, dynamic>)['rows'] as List<dynamic>;
    final sign = List<int>.filled(rows.length, 0);
    final start = List<int>.filled(rows.length, 0);
    for (var i = 0; i < rows.length; i++) {
      final r = rows[i] as List<dynamic>;
      sign[i] = (r[0] as num).toInt();
      start[i] = (r[1] as num).toInt();
    }
    return (sign, start);
  }

  static int _minutes(int ms) => ((ms - baseMs) / 60000).truncate();

  static int _indexAt(int minutes, List<int> starts) {
    var lo = 0;
    var hi = starts.length - 1;
    var ans = 0;
    while (lo <= hi) {
      final mid = (lo + hi) >>> 1;
      if (starts[mid] <= minutes) {
        ans = mid;
        lo = mid + 1;
      } else {
        hi = mid - 1;
      }
    }
    return ans;
  }

  /// `[tithiNumber (1..30), startMinutesSinceEpoch, endMinutesSinceEpoch]`.
  List<int> at(int ms) {
    final m = _minutes(ms);
    final i = _indexAt(m, _tStart);
    final start = baseMs ~/ 60000 + _tStart[i];
    final end = i + 1 < _tStart.length ? baseMs ~/ 60000 + _tStart[i + 1] : start;
    return [tN(i), start, end];
  }

  int tN(int i) => _tN[i];

  int monthStartFor(int ms) => baseMs + _iStart[_indexAt(_minutes(ms), _iStart)] * 60000;

  List<int> nakshatraSpanFor(int ms) {
    final i = _indexAt(_minutes(ms), _nStart);
    final from = baseMs + _nStart[i] * 60000;
    final to = i + 1 < _nStart.length ? baseMs + _nStart[i + 1] * 60000 : from;
    return [from, to];
  }

  bool retrogradeNow(String planet, int ms) {
    final now = grahaSignAt(planet, ms);
    final next = nextTransit(planet, ms);
    return next != null && next.$1 == ((now + 11) % 12);
  }

  int yogaAt(int ms) => _ySign[_indexAt(_minutes(ms), _yStart)];

  int grahaSignAt(String planet, int ms) {
    final sg = _gSign[planet];
    final st = _gStart[planet];
    if (st == null || sg == null) return 0;
    return sg[_indexAt(_minutes(ms), st)];
  }

  (int, int)? nextTransit(String planet, int fromMs) {
    final sg = _gSign[planet];
    final st = _gStart[planet];
    if (st == null || sg == null) return null;
    final i = _indexAt(_minutes(fromMs), st) + 1;
    if (i >= st.length) return null;
    return (sg[i], baseMs + st[i] * 60000);
  }

  int nakshatraAt(int ms) => _nSign[_indexAt(_minutes(ms), _nStart)];

  int moonSignAt(int ms) => _mSign[_indexAt(_minutes(ms), _mStart)];

  int monthAt(int ms) => _iSign[_indexAt(_minutes(ms), _iStart)];

  /// Moon-sign windows starting at or after [fromMs].
  List<(int, int)> transitWindows(int sign, int fromMs, int count) {
    final out = <(int, int)>[];
    var i = _indexAt(_minutes(fromMs), _mStart);
    while (i + 1 < _mStart.length && out.length < count) {
      if (_mSign[i] == sign) {
        out.add((baseMs + _mStart[i] * 60000, baseMs + _mStart[i + 1] * 60000));
        while (i + 1 < _mStart.length && _mSign[i] == sign) {
          i++;
        }
      } else {
        i++;
      }
    }
    return out;
  }

  String bareName(int n) {
    switch (n) {
      case 15:
        return 'Pournami';
      case 30:
        return 'Amavasya';
      default:
        return names[(n - 1) % 15];
    }
  }

  String label(int n) =>
      (n <= 15 ? 'Sukla (valarpirai) ' : 'Krsna (theipirai) ') + bareName(n);

  /// `[sunriseMinutes, sunsetMinutes]` after local midnight (IST).
  List<double> solar(int noonUtcMs, double lat, double lon) {
    final n = (noonUtcMs - utcMs(2000, 1, 1, 12, 0)) / 86400000.0;
    final l = ((0.9856474 * n) + 280.46) % 360.0;
    final g = _rad(((0.9856003 * n) + 357.528) % 360.0);
    final lambda = _rad((_sin(g) * 1.915) + l + (_sin(2 * g) * 0.02));
    final eps = _rad(23.439 - (4.0e-7 * n));
    final dec = _asin(_sin(eps) * _sin(lambda));
    final ra = _atan2(_cos(eps) * _sin(lambda), _cos(lambda));
    var eqt = (((_rad(l) - ra) * 4.0) * 180.0) / 3.141592653589793;
    while (eqt > 20.0) {
      eqt -= 360.0;
    }
    while (eqt < -20.0) {
      eqt += 360.0;
    }
    final h = _acos((_cos(_rad(90.833)) - (_sin(_rad(lat)) * _sin(dec))) /
        (_cos(_rad(lat)) * _cos(dec)));
    final noon = (720.0 - (lon * 4.0)) - eqt;
    final rise = (noon - (_degrees(h) * 4.0)) + 330.0;
    final set = noon + (_degrees(h) * 4.0) + 330.0;
    return [rise, set];
  }

  static double _rad(double d) => d * 3.141592653589793 / 180.0;
  static double _degrees(double r) => r * 180.0 / 3.141592653589793;
  static double _sin(double x) => math.sin(x);
  static double _cos(double x) => math.cos(x);
  static double _asin(double x) => math.asin(x);
  static double _acos(double x) => math.acos(x);
  static double _atan2(double y, double x) => math.atan2(y, x);

  static int utcMs(int y, int m, int d, int hh, int mm) =>
      DateTime.utc(y, m, d, hh, mm).millisecondsSinceEpoch;

  /// Wall-clock time in IST as a UTC [DateTime] (fields read as Indian time).
  static DateTime local(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms + _istOffset, isUtc: true);

  static DateTime localDt(int ms) => local(ms);

  static int dayStartOf(int ms) {
    final c = local(ms);
    return utcMs(c.year, c.month, c.day, 0, 0) - _istOffset;
  }

  static int noonFor(int ms) {
    final c = local(ms);
    return utcMs(c.year, c.month, c.day, 12, 0) - _istOffset;
  }

  int sunriseFor(int ms, double lat, double lon) {
    final c = local(ms);
    final noon = utcMs(c.year, c.month, c.day, 12, 0) - _istOffset;
    final se = solar(noon, lat, lon);
    final dayStart = utcMs(c.year, c.month, c.day, 0, 0) - _istOffset;
    return (se[0] * 60000).truncate() + dayStart;
  }

  int sunsetFor(int ms, double lat, double lon) {
    final c = local(ms);
    final noon = utcMs(c.year, c.month, c.day, 12, 0) - _istOffset;
    final se = solar(noon, lat, lon);
    final dayStart = utcMs(c.year, c.month, c.day, 0, 0) - _istOffset;
    return (se[1] * 60000).truncate() + dayStart;
  }

  int tithiAtSunsetFor(int ms, double lat, double lon) => at(sunsetFor(ms, lat, lon))[0];

  int tithiAtSunriseToday(double lat, double lon, int nowMs) =>
      at(sunriseFor(nowMs, lat, lon))[0];

  int tithiAtSunsetToday(double lat, double lon, int nowMs) =>
      at(sunsetFor(nowMs, lat, lon))[0];

}
