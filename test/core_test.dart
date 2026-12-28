import 'package:dinam/core/astro.dart';
import 'package:dinam/core/chandra_alerts.dart';
import 'package:dinam/core/dasha.dart';
import 'package:dinam/core/festivals.dart';
import 'package:dinam/core/formats.dart';
import 'package:dinam/core/jyotisha.dart';
import 'package:dinam/core/models.dart';
import 'package:dinam/core/names.dart';
import 'package:dinam/core/panchangam.dart';
import 'package:dinam/core/tithi.dart';
import 'package:flutter_test/flutter_test.dart';

// Dindigul, the app's default location.
const double lat = 10.3624;
const double lon = 77.9695;

/// Epoch ms for an IST wall-clock time.
int utcMsIst(int y, int m, int d, int hh, int mm) =>
    DateTime.utc(y, m, d, hh, mm).millisecondsSinceEpoch - istOffsetMs;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Tithi.instance.load();
  });

  group('panchanga at sunset', () {
    test('should read Krsna Panchami, Ayilyam, Vishkambha and Kaulava on 27 Dec 2026', () {
      final t = Tithi.instance;
      final noon = utcMsIst(2026, 12, 27, 12, 0);
      final sunset = t.sunsetFor(noon, lat, lon);
      final th = t.at(sunset);
      expect(th[0], 20);
      expect(t.bareName(th[0]), 'Panchami');
      expect(t.label(th[0]), 'Krsna (theipirai) Panchami');
      expect(t.scriptName(th[0]), 'பஞ்சமி');
      expect(t.nakshatraAt(sunset), 8);
      expect(Tithi.nakshatras[t.nakshatraAt(sunset)], 'Ayilyam');
      expect(t.yogaAt(sunset), 0);
      expect(yogaNames[t.yogaAt(sunset)], 'Vishkambha');
      expect(karanaNameOf(t.karanaAt(sunset)), 'Kaulava');
    });

    test('should give 06:33 and 18:04 sunrise/sunset on 27 Dec 2026 at Dindigul', () {
      final t = Tithi.instance;
      final noon = utcMsIst(2026, 12, 27, 12, 0);
      final d = Tithi.local(noon);
      final se = t.solar(Tithi.utcMs(d.year, d.month, d.day, 12, 0) - istOffsetMs, lat, lon);
      expect(fmtClock(se[0]), '06:33 AM');
      expect(fmtClock(se[1]), '06:04 PM');
      final dayStart = Tithi.utcMs(d.year, d.month, d.day, 0, 0) - istOffsetMs;
      expect(fmtClock((t.sunriseFor(noon, lat, lon) - dayStart) / 60000), '06:33 AM');
      expect(fmtClock((t.sunsetFor(noon, lat, lon) - dayStart) / 60000), '06:04 PM');
    });

    test('should call 27 Dec 2026 Margazhi 12', () {
      final t = Tithi.instance;
      final noon = utcMsIst(2026, 12, 27, 12, 0);
      final moment = t.sunsetFor(noon, lat, lon);
      expect(Tithi.months[t.monthAt(noon)], 'Margazhi');
      expect(((moment - t.monthStartFor(moment)) ~/ 86400000) + 1, 12);
    });

    test('should list the same week-strip tithi numbers 27 Dec 2026 .. 2 Jan 2027', () {
      final t = Tithi.instance;
      final nums = <int>[];
      for (var i = 0; i < 7; i++) {
        final ms = utcMsIst(2026, 12, 27 + i, 12, 0);
        final th = t.at(t.sunsetFor(ms, lat, lon))[0];
        nums.add(th <= 15 ? th : th - 15);
      }
      expect(nums, [5, 6, 7, 8, 9, 10, 11]);
    });

    test('should compute spans in the 20th century as well (1905)', () {
      final t = Tithi.instance;
      final ms = utcMsIst(1905, 6, 15, 12, 0);
      final th = t.at(ms);
      expect(th[0], inInclusiveRange(1, 30));
      expect(t.monthAt(ms), inInclusiveRange(0, 11));
      expect(th[1], lessThan(ms));
      expect(th[2], greaterThan(ms));
    });
  });

  group('festivals', () {
    Map<int, List<String>> monthMarks(int year, int month) {
      final out = <int, List<String>>{};
      final days = DateTime(year, month + 1, 0).day;
      for (var d = 1; d <= days; d++) {
        final ms = DateTime.utc(year, month, d, 12).millisecondsSinceEpoch;
        final t = Tithi.instance;
        final basis = t.sunsetFor(ms, lat, lon);
        final marks = Festivals.instance.forDay(ms, lat, lon, basis);
        if (marks.isNotEmpty) out[d] = marks.map((m) => m.id).toList();
      }
      return out;
    }

    test('should mark December 2026 like the Tamil calendar', () {
      final marks = monthMarks(2026, 12);
      expect(marks[4], ['EKADASI']);
      expect(marks[6], ['BULL']);
      expect(marks[7], ['KARTHIGAI_SOMAVARAM']);
      expect(marks[8], ['MOON_NEW']);
      expect(marks[13], ['NAMAM']);
      expect(marks[14], ['KARTHIGAI_SOMAVARAM', 'NAMAM']);
      expect(marks[20], ['VAIKUNTA_EKADASI', 'EKADASI']);
      expect(marks[21], ['BULL']);
      expect(marks[22], ['KIRUTHIGAI']);
      expect(marks[24], ['THIRUVATHIRAI', 'MOON_FULL']);
      expect(marks.containsKey(27), isFalse);
    });

    test('should put major festivals before minor marks', () {
      // Makara sankranti 2027 falls at 21:07 IST on 14 Jan, after sunset,
      // so Thai 1 / Pongal is Friday 15 Jan (Drik Panchang agrees).
      final ms = utcMsIst(2027, 1, 15, 12, 0);
      final marks = Festivals.instance.forDay(ms, lat, lon, Tithi.instance.sunsetFor(ms, lat, lon));
      expect(marks.first.name, 'Pongal');
      expect(marks.first.major, isTrue);
      expect(marks.first.tone, Tone.festival);
      final before = utcMsIst(2027, 1, 14, 12, 0);
      final prev = Festivals.instance.forDay(before, lat, lon, Tithi.instance.sunsetFor(before, lat, lon));
      expect(prev.any((m) => m.id == 'PONGAL_POT'), isFalse);
    });

    test('should tie Pradosham to the sunset tithi', () {
      final ms = utcMsIst(2026, 12, 21, 12, 0);
      final t = Tithi.instance;
      final sunset = t.sunsetFor(ms, lat, lon);
      final marks = Festivals.instance.forDay(ms, lat, lon, sunset);
      expect(marks.any((m) => m.id == 'BULL'), isTrue);
    });
  });

  group('Tamil solar calendar', () {
    (int, int) mdAt(int y, int m, int d) {
      final t = Tithi.instance;
      final ms = utcMsIst(y, m, d, 12, 0);
      return Festivals.instance.monthAndDay(t.sunriseFor(ms, lat, lon), lat, lon);
    }

    test('should follow the Tamil Nadu sunset rule for sankranti', () {
      // 2027 Makara sankranti: 14 Jan 21:07 IST (after sunset) -> Thai 1 = 15 Jan.
      expect(mdAt(2027, 1, 14), (8, 30));
      expect(mdAt(2027, 1, 15), (9, 1));
      // Chithirai 1 = 14 Apr 2027 (sankranti 15:19, before sunset).
      expect(mdAt(2027, 4, 14), (0, 1));
      expect(mdAt(2027, 4, 15), (0, 2));
      // 2029 Panguni: sankranti 12 Feb 22:17 (after sunset) -> 13 Feb.
      expect(mdAt(2029, 2, 12), (9, 30));
      expect(mdAt(2029, 2, 13), (10, 1));
    });

    test('should number every Tamil month day once, in order, for 2027-2029', () {
      final t = Tithi.instance;
      var prevMonth = -1, prevDay = 0;
      for (var i = 0; i < 1095; i++) {
        final ms = utcMsIst(2027, 1, 1, 12, 0) + i * 86400000;
        final md = Festivals.instance.monthAndDay(t.sunriseFor(ms, lat, lon), lat, lon);
        if (i == 0) {
          expect(md.$2, 17); // Margazhi 17 on 1 Jan 2027
        } else if (md.$1 == prevMonth) {
          expect(md.$2, prevDay + 1, reason: 'Tamil day sequence at ${Tithi.local(ms)}');
        } else {
          expect(md.$1, (prevMonth + 1) % 12);
          expect(md.$2, 1);
        }
        expect(md.$2, inInclusiveRange(1, 32));
        prevMonth = md.$1;
        prevDay = md.$2;
      }
    });
  });

  group('panchangam timing', () {
    test('should place Rahu kalam, Yamagandam and Kuligai in their Sunday octants', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final sunrise = Tithi.instance.sunriseFor(ms, lat, lon);
      final sunset = Tithi.instance.sunsetFor(ms, lat, lon);
      final k = Panchangam.instance.kalam(ms, sunrise, sunset);
      expect(Panchangam.instance.weekdayIndex(ms), 0);
      expect(k.$1.name, 'Rahu kalam');
      final dayLen = sunset - sunrise;
      expect(k.$1.start - sunrise, closeTo(dayLen * 7 / 8, 2));
      expect(k.$2.start - sunrise, closeTo(dayLen * 4 / 8, 2));
      expect(k.$3.start - sunrise, closeTo(dayLen * 6 / 8, 2));
    });

    test('should centre Abhijit at midday with one-thirtieth of the day either side', () {
      // 8000 ms day: noon 5000, half-width 8000/30 = 266.
      final ab = Panchangam.instance.abhijit(1000, 9000);
      expect(ab.start, 5000 - 266);
      expect(ab.end, 5000 + 266);
    });

    test('should give Brahma muhurta as the last two of 15 night muhurtas', () {
      // Night of 12 h (43,200,000 ms): muhurta = 2,880,000 ms.
      const sunrise = 100000000;
      const prevSunset = sunrise - 12 * 3600000;
      final b = Panchangam.instance.brahmaMuhurta(sunrise, prevSunset);
      expect(b.start, sunrise - 2 * 2880000);
      expect(b.end, sunrise - 2880000);
    });

    test('should build 16 Gowri spans starting at sunrise and sunset', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final t = Tithi.instance;
      final sunrise = t.sunriseFor(ms, lat, lon);
      final sunset = t.sunsetFor(ms, lat, lon);
      final next = t.sunriseFor(ms + 86400000, lat, lon);
      final g = Panchangam.instance.gowri(ms, sunrise, sunset, next);
      expect(g.length, 16);
      expect(g.first.start, sunrise);
      expect(g[8].start, sunset);
      expect(Panchangam.instance.isAuspicious('Amirtham'), isTrue);
      expect(Panchangam.instance.isAuspicious('Rogam'), isFalse);
    });

    test('should return good windows that avoid every kalam window', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final t = Tithi.instance;
      final sunrise = t.sunriseFor(ms, lat, lon);
      final sunset = t.sunsetFor(ms, lat, lon);
      final next = t.sunriseFor(ms + 86400000, lat, lon);
      final prevSunset = t.sunsetFor(sunrise - 86400000, lat, lon);
      final good = Panchangam.instance.goodWindows(ms, sunrise, sunset, next, prevSunset);
      expect(good, isNotEmpty);
      final (rk, yk, kk) = Panchangam.instance.kalam(ms, sunrise, sunset);
      for (final w in good) {
        expect(w.end, greaterThan(w.start));
        for (final bad in [rk, yk, kk]) {
          expect(w.end <= bad.start || w.start >= bad.end, isTrue, reason: '${w.name} overlaps ${bad.name}');
        }
      }
      // Sorted and non-overlapping.
      for (var i = 1; i < good.length; i++) {
        expect(good[i].start, greaterThanOrEqualTo(good[i - 1].end));
      }
    });

    test('should match Drik Panchang timing anchors for New Delhi on 28 Dec 2026', () {
      const dLat = 28.6356, dLon = 77.2244;
      final ms = utcMsIst(2026, 12, 28, 12, 0);
      final t = Tithi.instance;
      final sunrise = t.sunriseFor(ms, dLat, dLon);
      final sunset = t.sunsetFor(ms, dLat, dLon);
      final prevSunset = t.sunsetFor(sunrise - 86400000, dLat, dLon);
      int minuteOf(int m) => ((m - utcMsIst(2026, 12, 28, 0, 0)) / 60000).round();
      final ab = Panchangam.instance.abhijit(sunrise, sunset);
      // Drik Panchang 28 Dec 2026: Abhijit 12:02–12:43 PM, Brahma 05:23–06:18 AM.
      expect((minuteOf(ab.start) - (12 * 60 + 2)).abs(), lessThanOrEqualTo(2));
      expect((minuteOf(ab.end) - (12 * 60 + 43)).abs(), lessThanOrEqualTo(2));
      final bm = Panchangam.instance.brahmaMuhurta(sunrise, prevSunset);
      expect((minuteOf(bm.start) - (5 * 60 + 23)).abs(), lessThanOrEqualTo(2));
      expect((minuteOf(bm.end) - (6 * 60 + 18)).abs(), lessThanOrEqualTo(2));
      // Drik Gowri: Amirtham 07:13–08:30, Visham 08:30–09:48.
      final g = Panchangam.instance.gowri(ms, sunrise, sunset, t.sunriseFor(sunset + 12 * 3600000, dLat, dLon));
      expect(g[0].name, 'Amirtham');
      expect((minuteOf(g[0].end) - (8 * 60 + 30)).abs(), lessThanOrEqualTo(2));
      expect(g[1].name, 'Visham');
      expect((minuteOf(g[1].end) - (9 * 60 + 48)).abs(), lessThanOrEqualTo(2));
    });

    test('should leave Abhijit out of good windows on Wednesdays', () {
      final ms = utcMsIst(2026, 12, 30, 12, 0); // Wednesday
      final t = Tithi.instance;
      final sunrise = t.sunriseFor(ms, lat, lon);
      final sunset = t.sunsetFor(ms, lat, lon);
      final next = t.sunriseFor(sunset + 12 * 3600000, lat, lon);
      final prevSunset = t.sunsetFor(sunrise - 86400000, lat, lon);
      final good = Panchangam.instance.goodWindows(ms, sunrise, sunset, next, prevSunset);
      expect(good.any((s) => s.name.contains('Abhijit')), isFalse);
    });
  });

  group('dasha', () {
    test('should start the Vimshottari cycle from the birth nakshatra lord', () {
      final birth = utcMsIst(1990, 6, 15, 8, 30);
      final t = Tithi.instance;
      final nak = t.nakshatraAt(birth);
      final cur = Dasha.instance.current(birth, nak, birth + 1000);
      expect(cur, isNotNull);
      expect(cur!.maha, Dasha.lords[nak % 9]);
      expect(cur.mahaEnd, greaterThan(birth));
      expect(cur.antarEnd, lessThanOrEqualTo(cur.mahaEnd));
      expect(Dasha.lords, contains(cur.pratyantar));
    });

    test('should have no dasha without birth details', () {
      expect(Dasha.instance.current(0, -1, 1000), isNull);
    });
  });

  group('chandra alerts', () {
    test('should produce no alert without a natal moon', () {
      expect(ChandraAlerts.instance.message(natalMoon: -1, nowMs: 0), isNull);
    });

    test('should title the alert today/tomorrow and name the 8th sign', () {
      final t = Tithi.instance;
      final now = utcMsIst(2026, 12, 27, 10, 0);
      final windows = t.transitWindows(7, now, 2);
      expect(windows, isNotEmpty);
      final start = windows.first.$1;
      final live = ChandraAlerts.instance.message(natalMoon: 0, nowMs: start + 60000);
      expect(live, isNotNull);
      expect(live!.$1, 'Chandra Ashtamam today');
      expect(live.$2, contains('Vrichigam'));
      expect(live.$2, contains('the 8th from your Chandra'));
      final before = ChandraAlerts.instance.message(natalMoon: 0, nowMs: start - 86400000);
      if (before != null) {
        expect(before.$1, 'Chandra Ashtamam tomorrow');
        expect(before.$2, contains('tomorrow'));
      }
    });
  });

  group('shraddha', () {
    test('should keep the shraddha date in the same Tamil month and tithi', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final t = Tithi.instance;
      final res = shraddhaDate(death, 2027, lat, lon);
      expect(res, isNotNull);
      final ms = res!.$1;
      expect(t.monthAt(ms), t.monthAt(death));
      expect(res.$2, isNotEmpty);
      expect(t.at(t.sunriseFor(ms, lat, lon))[0], t.at(death)[0]);
    });

    test('should find the next occurrence in the future within ~13 months', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final now = utcMsIst(2026, 12, 27, 10, 0);
      final next = nextOccurrence(death, now, 2026, lat, lon);
      expect(next, isNotNull);
      expect(next!.$1, greaterThanOrEqualTo(now - 86400000));
      expect(next.$1, lessThan(now + 400 * 86400000));
      expect(next.$2, greaterThanOrEqualTo(0));
    });

    test('should include month, tithi, date and reason in the shraddha text', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final text = shraddhaText(death, 2027, lat, lon);
      expect(text, contains('Shraddha: '));
      expect(text, contains(Tithi.instance.label(Tithi.instance.at(death)[0])));
    });
  });

  group('star birthdays', () {
    test('should find the janma nakshatra day in the birth month', () {
      final birth = utcMsIst(1992, 8, 14, 6, 45);
      final t = Tithi.instance;
      final nak = t.nakshatraAt(birth);
      final next = nextStarBirthday(birth, nak, utcMsIst(2026, 12, 27, 10, 0), 2026, lat, lon);
      expect(next, isNotNull);
      expect(t.nakshatraAt(next!.$1), nak);
      expect(t.monthAt(next.$1), t.monthAt(birth));
    });
  });

  group('guidance narrative', () {
    test('should produce gochara, dasha and transit sentences with birth data', () {
      final birth = utcMsIst(1990, 6, 15, 8, 30);
      final t = Tithi.instance;
      final natal = t.moonSignAt(birth);
      final nak = t.nakshatraAt(birth);
      final now = utcMsIst(2026, 12, 27, 10, 0);
      final g = guidanceNarrative(
        natal: natal,
        natalNak: nak,
        birthMs: birth,
        nowMs: now,
        lat: lat,
        lon: lon,
        basisMomentMs: t.sunsetFor(now, lat, lon),
      );
      expect(g.today, isNotEmpty);
      expect(g.period, isNotEmpty);
      expect(g.period.first, startsWith('You are in '));
      expect(g.today.any((s) => s.contains('tara bala is')), isTrue);
      expect(g.today.first, startsWith('Gochara is '));
      expect(g.transits, isNotEmpty);
    });
  });

  group('gochara scoring', () {
    test('should weigh slow grahas and return explainable factors', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final g = GocharaReading.forRasi(1, ms);
      expect(g.rasi, 1);
      expect(g.factors.length, 9);
      final sat = g.factors.firstWhere((f) => f.planet == 6);
      // Saturn in Meenam (11) is the 11th from Rishabam (1): favourable.
      expect(sat.house, 11);
      expect(sat.favourable, isTrue);
      expect(sat.weight, 3.0);
      expect(g.positives.first.weight, greaterThanOrEqualTo(g.positives.last.weight));
      // Score is consistent with the weighted good ratio.
      final good = g.factors.where((f) => f.favourable).fold<double>(0, (a, f) => a + f.weight);
      final total = g.factors.fold<double>(0, (a, f) => a + f.weight);
      expect(g.ratio, closeTo(good / total, 1e-9));
    });

    test('should give the same reading for the same inputs and different for another rasi', () {
      final ms = utcMsIst(2026, 12, 27, 12, 0);
      final a = GocharaReading.forRasi(3, ms);
      final b = GocharaReading.forRasi(3, ms);
      expect(a.stars, b.stars);
      expect(a.summary, b.summary);
      final c = GocharaReading.forRasi(9, ms);
      expect(c.factors.map((f) => f.house).toList() == a.factors.map((f) => f.house).toList(), isFalse);
    });
  });

  group('birth chart extras', () {
    test('should detect Kuja dosha from Lagna or Chandra and compute navamsa', () {
      final ms = utcMsIst(1990, 8, 15, 10, 30);
      final chart = BirthChart.compute(birthMs: ms, lat: 9.9252, lon: 78.1198, place: 'Madurai');
      // Mars in Mesham is the 7th from Thulaam Lagna and the 12th from Rishabam Moon.
      expect(chart.planets[2].house, 7);
      expect(chart.manglikFromLagna(), isTrue);
      expect(chart.manglikFromMoon(), isTrue);
      expect(chart.planets[1].name, 'Chandran');
      expect(chart.tithiName, startsWith('Krsna'));
      expect(chart.rasiChart()[chart.lagna.sign], contains('Lagna'));
      expect(chart.houseOccupants(7), contains('Sevvai'));
      expect(chart.houseOccupants(1), isEmpty);
    });
  });

  group('observances & parsing', () {
    test('should round-trip observance JSON', () {
      const o = Observance(
        id: 'x',
        name: 'Pradosham',
        tithis: [13, 28],
        wallpaperUri: '/tmp/w.jpg',
        restoreUri: '',
        enabled: true,
      );
      final back = Observance.fromJson(o.toJson());
      expect(back.id, o.id);
      expect(back.name, o.name);
      expect(back.tithis, o.tithis);
      expect(back.wallpaperUri, o.wallpaperUri);
      expect(back.restoreUri, '');
      expect(back.enabled, isTrue);
      expect(back.matches(13), isTrue);
      expect(back.matches(14), isFalse);
    });

    test('should parse dates and times like the original formats', () {
      expect(parseDate('27-12-2026'), (27, 12, 2026));
      expect(parseDate('2026-12-27'), (27, 12, 2026));
      expect(parseDate('bad'), isNull);
      expect(fmtDate(5, 3, 2026), '05-03-2026');
      expect(fmtDateIso('2026-12-27'), '27-12-2026');
      expect(fmtTime12('00:05'), '12:05 AM');
      expect(fmtTime12('13:45'), '01:45 PM');
      expect(parseTime('03:50 PM'), (15, 50));
      expect(parseTime('12:00 AM'), (0, 0));
      expect(parseTime('12:00 PM'), (12, 0));
      expect(parseTime('10:05'), (10, 5));
      expect(ordinal(1), '1st');
      expect(ordinal(12), '12th');
      expect(ordinal(8), '8th');
      expect(shortLabel(16), 'Krsna Pratipada');
      expect(tithiName(15), 'Pournami');
      expect(tithiName(30), 'Amavasya');
      expect(tithiName(20), 'Panchami');
    });

    test('should return nakshatra padas 1..4 across the zodiac', () {
      final t = Tithi.instance;
      for (var pada = 0; pada < 4; pada++) {
        for (var nak = 0; nak < 27; nak++) {
          final lon = (nak + (pada + 0.5) / 4) * (360.0 / 27.0);
          expect(t.padaOf(lon), pada + 1, reason: 'nak $nak pada ${pada + 1}');
        }
      }
    });

    test('should find the next observance within 46 days', () {
      const obs = [
        Observance(
          id: 'p',
          name: 'Pradosham',
          tithis: [13, 28],
          wallpaperUri: '',
          restoreUri: '',
          enabled: true,
        ),
      ];
      final next = nextObservance(obs, utcMsIst(2026, 12, 27, 10, 0), lat, lon);
      expect(next, isNotNull);
      expect(next!.$1, 'Pradosham');
      expect(next.$3, inInclusiveRange(0, 45));
    });

    test('should use IST midnight as the chandra day start', () {
      final ms = utcMsIst(2026, 12, 27, 10, 0);
      expect(ChandraAlerts.dayStart(ms), utcMsIst(2026, 12, 27, 0, 0));
    });
  });
}
