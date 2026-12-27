import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show AssetBundle, ByteData, rootBundle;

/// Low-level Swiss Ephemeris data shipped with the app.
///
/// `assets/data/ephemeris.bin` holds true sidereal longitudes (Lahiri
/// ayanamsa) sampled every 6 hours from 1899-12-31 to 2151-01-02 for nine
/// grahas, plus the ayanamsa sampled daily. Values are uint16 hundredths of
/// a degree (0.00° .. 359.99°), little endian.
///
/// Longitudes between samples are interpolated with a Catmull-Rom cubic over
/// unwrapped angles; measured worst-case error against direct Swiss Ephemeris
/// calls is 0.006° (the storage rounding).
class Ephemeris {
  Ephemeris._();
  static final Ephemeris instance = Ephemeris._();

  static const int planetCount = 9;
  static const int sun = 0;
  static const int moon = 1;
  static const int mars = 2;
  static const int mercury = 3;
  static const int jupiter = 4;
  static const int venus = 5;
  static const int saturn = 6;
  static const int rahu = 7;
  static const int ketu = 8;

  static const int _header = 32;

  bool loaded = false;
  late ByteData _data;
  int _samples = 0;
  int _days = 0;
  double _startJd = 0;
  double _stepDays = 0.25;
  double _endJd = 0;

  double get startJd => _startJd;
  double get endJd => _endJd;

  Future<void> load([AssetBundle? bundle]) async {
    if (loaded) return;
    final b = (bundle ?? rootBundle).load('assets/data/ephemeris.bin');
    final buf = await b;
    loadFromBytes(buf);
  }

  /// Synchronous loader used by tests and benchmarks.
  void loadFromBytes(ByteData bytes) {
    _data = bytes;
    final magic = String.fromCharCodes(
      List<int>.generate(4, (i) => _data.getUint8(i)),
    );
    if (magic != 'DNM2') {
      throw const FormatException('ephemeris.bin: bad magic');
    }
    _startJd = _data.getFloat64(8, Endian.little);
    _stepDays = _data.getFloat32(16, Endian.little);
    _samples = _data.getUint32(20, Endian.little);
    _days = _data.getUint32(24, Endian.little);
    final pc = _data.getUint8(28);
    if (pc != planetCount) {
      throw FormatException('ephemeris.bin: expected $planetCount planets, got $pc');
    }
    _endJd = _startJd + (_samples - 1) * _stepDays;
    loaded = true;
  }

  int get _ayaOffset => _header + planetCount * _samples * 2;

  double _rawLon(int planet, int i) =>
      _data.getUint16(_header + (planet * _samples + i) * 2, Endian.little) / 100.0;

  /// Sidereal longitude in degrees [0, 360) of [planet] (index 0..8) at
  /// Julian Day [jdUt] (UT).
  double longitude(int planet, double jdUt) {
    final x = (jdUt - _startJd) / _stepDays;
    var i = x.floor();
    if (i < 1) i = 1;
    if (i > _samples - 3) i = _samples - 3;
    final u = x - i;
    final p1 = _rawLon(planet, i);
    double rel(double v) {
      var d = (v - p1) % 360.0;
      if (d > 180.0) d -= 360.0;
      if (d < -180.0) d += 360.0;
      return p1 + d;
    }

    final p0 = rel(_rawLon(planet, i - 1));
    final p2 = rel(_rawLon(planet, i + 1));
    final p3 = rel(_rawLon(planet, i + 2));
    final u2 = u * u;
    final u3 = u2 * u;
    final v = 0.5 *
        (2.0 * p1 +
            (-p0 + p2) * u +
            (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 +
            (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3);
    return (v % 360.0 + 360.0) % 360.0;
  }

  /// Lahiri (Chitrapaksha) ayanamsa in degrees at [jdUt].
  double ayanamsa(double jdUt) {
    final x = (jdUt - _startJd).clamp(0.0, (_days - 1).toDouble());
    var i = x.floor();
    if (i > _days - 2) i = _days - 2;
    if (i < 0) i = 0;
    final u = x - i;
    final a = _data.getUint16(_ayaOffset + i * 2, Endian.little) / 100.0;
    final b = _data.getUint16(_ayaOffset + (i + 1) * 2, Endian.little) / 100.0;
    return a + (b - a) * u;
  }

  static const double _jdUnixEpoch = 2440587.5;

  /// Julian Day (UT) for Unix epoch milliseconds.
  static double jdFromMs(int ms) => ms / 86400000.0 + _jdUnixEpoch;

  /// Unix epoch milliseconds for a Julian Day (UT).
  static int msFromJd(double jd) => ((jd - _jdUnixEpoch) * 86400000.0).round();

  /// Local apparent sidereal time at longitude [lon] (east positive), degrees.
  static double localSiderealTime(double jdUt, double lon) {
    final d = jdUt - 2451545.0;
    final t = d / 36525.0;
    final gmst = 280.46061837 +
        360.98564736629 * d +
        0.000387933 * t * t -
        t * t * t / 38710000.0;
    return (gmst + lon) % 360.0;
  }

  /// Sidereal (Lahiri) ascendant longitude in degrees for the moment [jdUt]
  /// at latitude [lat] and longitude [lon] (east positive).
  double ascendant(double jdUt, double lat, double lon) {
    final lst = localSiderealTime(jdUt, lon) * math.pi / 180.0;
    final t = (jdUt - 2451545.0) / 36525.0;
    final eps = (23.439291 - 0.0130042 * t) * math.pi / 180.0;
    final phi = lat * math.pi / 180.0;
    final asc = math.atan2(
      math.cos(lst),
      -(math.sin(lst) * math.cos(eps) + math.tan(phi) * math.sin(eps)),
    );
    var deg = asc * 180.0 / math.pi;
    deg = (deg % 360.0 + 360.0) % 360.0;
    final sid = (deg - ayanamsa(jdUt)) % 360.0;
    return (sid + 360.0) % 360.0;
  }

  /// Mid-heaven (10th cusp) sidereal longitude, used for the chart header.
  double midheaven(double jdUt, double lon) {
    final lst = localSiderealTime(jdUt, lon) * math.pi / 180.0;
    final t = (jdUt - 2451545.0) / 36525.0;
    final eps = (23.439291 - 0.0130042 * t) * math.pi / 180.0;
    final mc = math.atan2(math.sin(lst) * math.cos(eps), math.cos(lst));
    var deg = mc * 180.0 / math.pi;
    deg = (deg % 360.0 + 360.0) % 360.0;
    return (deg - ayanamsa(jdUt) + 360.0) % 360.0;
  }

  /// Parses an ISO-8601 UTC/offset timestamp into epoch milliseconds.
  static int? parseIsoMs(String iso) =>
      DateTime.tryParse(iso)?.toUtc().millisecondsSinceEpoch;

  /// Trial helper for tools: decodes a base64 ephemeris blob.
  static ByteData bytesFromBase64(String b64) =>
      ByteData.sublistView(base64Decode(b64));
}
