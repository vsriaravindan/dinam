import 'dart:convert';
import 'dart:io';

import 'package:dinam/core/dasha.dart';
import 'package:dinam/core/ephemeris.dart';
import 'package:dinam/core/jyotisha.dart';
import 'package:dinam/core/names.dart';
import 'package:dinam/core/tithi.dart';
import 'package:flutter_test/flutter_test.dart';

/// ISO date `yyyy-mm-dd` of an epoch-ms instant in IST.
String istDate(int ms) {
  final c = DateTime.fromMillisecondsSinceEpoch(ms + istOffsetMs, isUtc: true);
  return '${c.year.toString().padLeft(4, '0')}-${c.month.toString().padLeft(2, '0')}-${c.day.toString().padLeft(2, '0')}';
}

DateTime parseIsoDate(String d) {
  final p = d.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

int istMs(String date, String hhmm) {
  final d = date.split('-').map(int.parse).toList();
  final t = hhmm.split(':').map(int.parse).toList();
  return DateTime.utc(d[0], d[1], d[2], t[0], t[1]).millisecondsSinceEpoch - istOffsetMs;
}

String hhmmOfIst(int ms) {
  final c = DateTime.fromMillisecondsSinceEpoch(ms + istOffsetMs, isUtc: true);
  return '${c.hour.toString().padLeft(2, '0')}:${c.minute.toString().padLeft(2, '0')}';
}

int minutesOf(String hhmm) {
  final p = hhmm.split(':').map(int.parse).toList();
  return p[0] * 60 + p[1];
}

String tamilLord(String english) => planetTamilNames[planetKeys.indexOf(english)];

double angularDiff(double a, double b) {
  final d = (a - b) % 360.0;
  return d > 180 ? 360 - d : (d < -180 ? 360 + d : d).abs();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final ref = jsonDecode(File('test/fixtures/pyjhora_reference.json').readAsStringSync()) as Map<String, dynamic>;

  setUpAll(() async {
    await Tithi.instance.load();
  });

  group('Ephemeris table', () {
    test('should cover 1900 through 2150', () {
      final e = Ephemeris.instance;
      expect(e.startJd, lessThan(Ephemeris.jdFromMs(Tithi.utcMs(1900, 1, 1, 0, 0) - istOffsetMs)));
      expect(e.endJd, greaterThan(Ephemeris.jdFromMs(Tithi.utcMs(2150, 12, 31, 23, 59) - istOffsetMs)));
    });

    test('should carry Lahiri ayanamsa near 24.2 degrees in 2026', () {
      final jd = Ephemeris.jdFromMs(Tithi.utcMs(2026, 12, 27, 6, 30));
      expect(Ephemeris.instance.ayanamsa(jd), closeTo(24.234, 0.02));
    });
  });

  group('Panchanga against PyJHora', () {
    final cases = (ref['panchanga'] as List<dynamic>).cast<Map<String, dynamic>>();
    for (final c in cases) {
      test('should match ${c['label']}', () {
        final t = Tithi.instance;
        final ms = istMs(c['date'] as String, c['time_ist'] as String);
        expect(t.tithiAt(ms), c['tithi'], reason: 'tithi');
        expect(t.nakshatraAt(ms) + 1, c['nakshatra'], reason: 'nakshatra (PyJHora is 1-based)');
        expect(t.yogaAt(ms) + 1, c['yoga'], reason: 'yoga (PyJHora is 1-based)');
        expect(t.karanaAt(ms), c['karana'], reason: 'karana');

        final place = c['place'] as Map<String, dynamic>;
        final lat = (place['lat'] as num).toDouble();
        final lon = (place['lon'] as num).toDouble();
        final jd = Ephemeris.jdFromMs(ms);
        final asc = Ephemeris.instance.ascendant(jd, lat, lon);
        final expLagna = (c['lagna'] as List<dynamic>).cast<num>();
        expect((asc / 30).floor() % 12, expLagna[0], reason: 'lagna sign');
        expect(angularDiff(asc % 30, expLagna[1].toDouble()), lessThan(0.05), reason: 'lagna degree');

        final planets = c['planets'] as Map<String, dynamic>;
        for (final entry in planets.entries) {
          final exp = (entry.value as List<dynamic>).cast<num>();
          final lonp = t.longitude(entry.key, ms);
          expect((lonp / 30).floor() % 12, exp[0], reason: '${entry.key} sign');
          expect(angularDiff(lonp % 30, exp[1].toDouble()), lessThan(0.03), reason: '${entry.key} degree');
        }

        // Sunrise/sunset: PyJHora uses Hindu (no-refraction, centre) rising,
        // our civil sunrise/sunset matches timeanddate and the original app.
        final rise = hhmmOfIst(t.sunriseFor(ms, lat, lon));
        final set = hhmmOfIst(t.sunsetFor(ms, lat, lon));
        expect((minutesOf(rise) - minutesOf(c['sunrise_ist'] as String)).abs(), lessThanOrEqualTo(4),
            reason: 'sunrise $rise vs ${c['sunrise_ist']}');
        expect((minutesOf(set) - minutesOf(c['sunset_ist'] as String)).abs(), lessThanOrEqualTo(4),
            reason: 'sunset $set vs ${c['sunset_ist']}');
      });
    }
  });

  group('Birth charts against PyJHora', () {
    final cases = (ref['charts'] as List<dynamic>).cast<Map<String, dynamic>>();
    for (final c in cases) {
      test('should match ${c['label']}', () {
        final place = c['place'] as Map<String, dynamic>;
        final ms = istMs(c['date'] as String, c['time_ist'] as String);
        final chart = BirthChart.compute(
          birthMs: ms,
          lat: (place['lat'] as num).toDouble(),
          lon: (place['lon'] as num).toDouble(),
          place: place['name'] as String,
        );

        // Rasi chart: signs and degrees.
        final rasi = c['rasi'] as Map<String, dynamic>;
        for (final entry in rasi.entries) {
          final exp = (entry.value as List<dynamic>).cast<num>();
          final PlanetPlacement p = entry.key == 'lagna' ? chart.lagna : chart.planet(planetKeys.indexOf(entry.key))!;
          expect(p.sign, exp[0], reason: '${entry.key} sign');
          expect(angularDiff(p.degree, exp[1].toDouble()), lessThan(0.05), reason: '${entry.key} degree');
        }

        // Navamsa chart signs.
        final nav = c['navamsa'] as Map<String, dynamic>;
        for (final entry in nav.entries) {
          final idx = entry.key == 'lagna' ? -1 : planetKeys.indexOf(entry.key);
          expect(chart.navamsaSignOfPlanet(idx), entry.value, reason: '${entry.key} navamsa');
        }

        // Vimshottari mahadashas.
        final mahas = (c['mahadashas'] as List<dynamic>).cast<Map<String, dynamic>>();
        expect(chart.dasha.mahadashas.length, 9);
        for (var i = 0; i < 9; i++) {
          final got = chart.dasha.mahadashas[i];
          final exp = mahas[i];
          expect(got.lord, tamilLord(exp['lord'] as String), reason: 'maha $i lord');
          final expStart = parseIsoDate(exp['start'] as String);
          final expEnd = parseIsoDate(exp['end'] as String);
          final gotStart = DateTime.parse('${istDate(got.startMs)}T00:00:00Z');
          final gotEnd = DateTime.parse('${istDate(got.endMs)}T00:00:00Z');
          expect(gotStart.difference(expStart).inDays.abs(), lessThanOrEqualTo(5),
              reason: 'maha $i start ${istDate(got.startMs)} vs ${exp['start']}');
          expect(gotEnd.difference(expEnd).inDays.abs(), lessThanOrEqualTo(5),
              reason: 'maha $i end ${istDate(got.endMs)} vs ${exp['end']}');
        }

        // First mahadasha's antardashas.
        final antaras = (c['mahadasha0_antardashas'] as List<dynamic>).cast<Map<String, dynamic>>();
        final firstAntars = chart.dasha.mahadashas.first.children;
        expect(firstAntars.length, 9);
        for (var i = 0; i < 9; i++) {
          final got = firstAntars[i];
          final exp = antaras[i];
          expect(got.lord, tamilLord(exp['antar'] as String), reason: 'antar $i lord');
          final gotStart = DateTime.parse('${istDate(got.startMs)}T00:00:00Z');
          final expStart = parseIsoDate(exp['start'] as String);
          expect(gotStart.difference(expStart).inDays.abs(), lessThanOrEqualTo(4),
              reason: 'antar $i start ${istDate(got.startMs)} vs ${exp['start']}');
        }

        // Ashtakavarga.
        expect(chart.ashtakavarga.sav, (c['sav'] as List<dynamic>).map((e) => (e as num).toInt()).toList());
        final bav = (c['bav'] as List<dynamic>)
            .map((row) => (row as List<dynamic>).map((e) => (e as num).toInt()).toList())
            .toList();
        expect(chart.ashtakavarga.bav, bav);
      });
    }
  });

  group('Engine details', () {
    test('should give the panchangam the original app showed for 27 Dec 2026 at sunset', () {
      final t = Tithi.instance;
      final ms = Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs;
      const lat = 10.3624, lon = 77.9695;
      final sunset = t.sunsetFor(ms, lat, lon);
      expect(t.tithiAt(sunset), 20);
      expect(t.bareName(t.tithiAt(sunset)), 'Panchami');
      expect(t.nakshatraAt(sunset), 8);
      expect(nakshatraNames[t.nakshatraAt(sunset)], 'Ayilyam');
      expect(t.yogaAt(sunset), 0);
      expect(t.karanaAt(sunset), 39);
      expect(karanaNameOf(t.karanaAt(sunset)), 'Kaulava');
      expect(t.monthAt(sunset), 8);
      expect(tamilMonths[t.monthAt(sunset)], 'Margazhi');
      final rise = Tithi.local(t.sunriseFor(ms, lat, lon));
      final set = Tithi.local(sunset);
      expect(rise.hour * 60 + rise.minute, 393); // 06:33
      expect(set.hour * 60 + set.minute, 1084); // 18:04
    });

    test('should find a tithi whose midpoint reports the same tithi and bounds', () {
      final t = Tithi.instance;
      final ms = Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs;
      final span = t.at(ms);
      expect(span[0], 19);
      expect(span[1], lessThan(ms));
      expect(span[2], greaterThan(ms));
      final start = span[1];
      final end = span[2];
      expect(t.tithiAt(start - 60000), 18);
      expect(t.tithiAt(start + 60000), 19);
      expect(t.tithiAt(end - 60000), 19);
      expect(t.tithiAt(end + 60000), 20);
    });

    test('should find the next Saturn transit that matches the sign table', () {
      final t = Tithi.instance;
      final ms = Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs;
      final tr = t.nextTransit('saturn', ms);
      expect(tr, isNotNull);
      expect(tr!.$1, isNot(t.grahaSignAt('saturn', ms)));
      expect(t.grahaSignAt('saturn', tr.$2), tr.$1);
      expect(t.grahaSignAt('saturn', tr.$2 - 2 * 3600000), isNot(tr.$1));
    });

    test('should mark Saturn retrograde only when its longitude decreases', () {
      final t = Tithi.instance;
      final ms = Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs;
      // Saturn is direct in late December 2026; Jupiter is retrograde.
      expect(t.retrogradeNow('saturn', ms), isFalse);
      expect(t.retrogradeNow('jupiter', ms), isTrue);
      expect(t.retrogradeNow('sun', ms), isFalse);
      expect(t.retrogradeNow('rahu', ms), isTrue);
    });

    test('should give Moon-sign windows that contain the queried sign', () {
      final t = Tithi.instance;
      final ms = Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs;
      final windows = t.transitWindows(4, ms, 2);
      expect(windows.length, 2);
      for (final w in windows) {
        expect(t.moonSignAt(w.$1 + 60000), 4);
        expect(t.moonSignAt(w.$2 - 60000), 4);
        expect(t.moonSignAt(w.$2 + 60000), isNot(4));
      }
      expect(windows[0].$2, lessThanOrEqualTo(windows[1].$1));
    });

    test('should compute navamsa with the universal D9 rule', () {
      expect(navamsaSignOf(6 * 30 + 2.848), 6);
      expect(navamsaSignOf(3 * 30 + 28.40), 11);
      expect(navamsaSignOf(0.0), 0);
      expect(navamsaSignOf(29.999), 8);
    });

    test('should start Vimshottari from the Moon nakshatra with a full 120-year cycle', () {
      final ms = Tithi.utcMs(1990, 8, 15, 10, 30) - istOffsetMs;
      final tree = Vimshottari.forBirthMoment(ms);
      expect(tree.mahadashas.first.lord, 'Chandran');
      final first = tree.mahadashas.first;
      final last = tree.mahadashas.last;
      final spanYears = (last.endMs - first.startMs) / (Vimshottari.siderealYearDays * 86400000.0);
      expect(spanYears, closeTo(120.0, 0.01));
      final active = tree.activeAt(Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs);
      expect(active.length, 3);
      expect(active[0].lord, 'Guru');
      expect(active[1].lord, anyOf(isNotEmpty));
      expect(active[0].contains(Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs), isTrue);
    });

    test('should read a Gochara score in 1..5 stars for every rasi', () {
      final ms = Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs;
      for (var r = 0; r < 12; r++) {
        final g = GocharaReading.forRasi(r, ms);
        expect(g.stars, inInclusiveRange(1, 5));
        expect(g.factors.length, 9);
        expect(g.summary, isNotEmpty);
        expect(g.factors.map((f) => f.house).every((h) => h >= 1 && h <= 12), isTrue);
      }
    });

    test('should compute Sade Sati phases from Saturn transit from natal Moon', () {
      final ms = Tithi.utcMs(2026, 12, 27, 12, 0) - istOffsetMs;
      final sat = Tithi.instance.grahaSignAt('saturn', ms);
      // Saturn in Meenam (11). Natal Moon in Mesham (0) sees it in the 12th.
      expect(sat, 11);
      expect(sadeSatiAt(ms, 0).active, isTrue);
      expect(sadeSatiAt(ms, 0).house, 12);
      expect(sadeSatiAt(ms, 1).active, isFalse);
    });
  });
}
