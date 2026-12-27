import 'package:dinam/core/astro.dart';
import 'package:dinam/core/chandra_alerts.dart';
import 'package:dinam/core/dasha.dart';
import 'package:dinam/core/festivals.dart';
import 'package:dinam/core/formats.dart';
import 'package:dinam/core/models.dart';
import 'package:dinam/core/panchangam.dart';
import 'package:dinam/core/rasi_palan.dart';
import 'package:dinam/core/tithi.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

// Dindigul, the app's default location.
const double lat = 10.3624;
const double lon = 77.9695;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await Tithi.instance.load();
  });

  group('tithi tables', () {
    test('27 Dec 2026 is Krsna Panchami, Ayilyam, Vishkambha at sunset', () {
      final t = Tithi.instance;
      final noon = utcMsIst(2026, 12, 27, 12, 0);
      final sunset = t.sunsetFor(noon, lat, lon);
      final th = t.at(sunset);
      expect(th[0], 20);
      expect(t.bareName(th[0]), 'Panchami');
      expect(t.label(th[0]), 'Krsna (theipirai) Panchami');
      expect(t.nakshatraAt(sunset), 8);
      expect(Tithi.nakshatras[t.nakshatraAt(sunset)], 'Ayilyam');
      expect(t.yogaAt(sunset), 0);
      expect(yogaNames[t.yogaAt(sunset)], 'Vishkambha');
      final ti = t.at(sunset);
      final half = ((sunset ~/ 60000) - ti[1]) / (ti[2] - ti[1]) >= 0.5;
      expect(karanaName(th[0], half), 'Kaulava');
    });

    test('sunrise and sunset for 27 Dec 2026 at Dindigul', () {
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

    test('Tamil month and day on 27 Dec 2026 are Margazhi 12', () {
      final t = Tithi.instance;
      final noon = utcMsIst(2026, 12, 27, 12, 0);
      final moment = t.sunsetFor(noon, lat, lon);
      expect(Tithi.months[t.monthAt(noon)], 'Margazhi');
      expect(((moment - t.monthStartFor(moment)) ~/ 86400000) + 1, 12);
    });

    test('week strip tithi numbers 27 Dec 2026 .. 2 Jan 2027', () {
      final t = Tithi.instance;
      final nums = <int>[];
      for (var i = 0; i < 7; i++) {
        final ms = utcMsIst(2026, 12, 27 + i, 12, 0);
        final th = t.at(t.sunsetFor(ms, lat, lon))[0];
        nums.add(th <= 15 ? th : th - 15);
      }
      expect(nums, [5, 6, 7, 8, 9, 10, 11]);
    });

    test('lookup before the table start clamps to the first row', () {
      final t = Tithi.instance;
      final th = t.at(Tithi.utcMs(1949, 1, 1, 0, 0));
      expect(th[0], inInclusiveRange(1, 30));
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

    test('December 2026 marks match the original calendar', () {
      final marks = monthMarks(2026, 12);
      expect(marks[4], ['EKADASI']);
      expect(marks[6], ['BULL']);
      expect(marks[8], ['MOON_NEW']);
      expect(marks[13], ['NAMAM']);
      expect(marks[14], ['NAMAM']);
      expect(marks[20], ['EKADASI']);
      expect(marks[21], ['BULL']);
      expect(marks[22], ['KIRUTHIGAI']);
      expect(marks[24], ['MOON_FULL']);
      expect(marks.containsKey(27), isFalse);
    });

    test('major festivals come before minor marks', () {
      final ms = utcMsIst(2027, 1, 14, 12, 0);
      final marks = Festivals.instance.forDay(ms, lat, lon, Tithi.instance.sunsetFor(ms, lat, lon));
      expect(marks.first.name, 'Pongal');
      expect(marks.first.major, isTrue);
      expect(marks.first.tone, Tone.festival);
    });

    test('Pradosham follows the basis tithi (sunset by default)', () {
      final ms = utcMsIst(2026, 12, 21, 12, 0);
      final t = Tithi.instance;
      final sunset = t.sunsetFor(ms, lat, lon);
      final marks = Festivals.instance.forDay(ms, lat, lon, sunset);
      expect(marks.any((m) => m.id == 'BULL'), isTrue);
    });
  });

  group('panchangam', () {
    test('kalam octants for Sunday 27 Dec 2026', () {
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

    test('abhijit is 48 minutes around noon', () {
      final ab = Panchangam.instance.abhijit(1000, 9000);
      expect(ab.start, 5000 - 1440000);
      expect(ab.end, 5000 + 1440000);
    });

    test('gowri has 16 spans and knows auspicious names', () {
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
  });

  group('dasha', () {
    test('Ketu first period starts from the birth nakshatra position', () {
      final birth = utcMsIst(1990, 6, 15, 8, 30);
      final t = Tithi.instance;
      final nak = t.nakshatraAt(birth);
      final cur = Dasha.instance.current(birth, nak, birth + 1000);
      expect(cur, isNotNull);
      expect(cur!.maha, Dasha.lords[nak % 9]);
      expect(cur.mahaEnd, greaterThan(birth));
      expect(cur.antarEnd, lessThanOrEqualTo(cur.mahaEnd));
    });

    test('no dasha without birth details', () {
      expect(Dasha.instance.current(0, -1, 1000), isNull);
    });
  });

  group('chandra alerts', () {
    test('no alert without a natal moon', () {
      expect(ChandraAlerts.instance.message(natalMoon: -1, nowMs: 0), isNull);
    });

    test('message title is today/tomorrow and body names the 8th sign', () {
      final t = Tithi.instance;
      // Find an Ashtamam window for natal moon in Mesham (0): 8th is Vrichigam (7).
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

  group('rasi palan', () {
    setUpAll(() async {
      final text = await rootBundle.loadString('assets/data/rasi_palan.txt');
      RasiPalan.instance.loadText(text);
    });

    test('printed word for 27 Dec 2026 Mesham exists and is a known word', () {
      final dayStart = utcMsIst(2026, 12, 27, 0, 0);
      final w = RasiPalan.instance.publishedWord(dayStart, 0);
      expect(w, isNotNull);
      expect(w, isNotEmpty);
      expect(RasiPalan.instance.publishedWord(utcMsIst(2024, 12, 31, 0, 0), 0), isNull);
      expect(RasiPalan.instance.publishedWord(utcMsIst(2028, 1, 2, 0, 0), 0), isNull);
    });

    test('pali fallback is deterministic per house and tithi', () {
      final a = RasiPalan.instance.paliWord(1, 20);
      final b = RasiPalan.instance.paliWord(1, 20);
      expect(a, b);
      expect(RasiPalan.paliLight.contains('Expense'), isFalse);
      expect(RasiPalan.moonEase(8), isFalse);
      expect(RasiPalan.moonEase(9), isTrue);
    });
  });

  group('shraddha', () {
    test('shraddha date for a known passing in 2027 is in the same Tamil month', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final t = Tithi.instance;
      final res = shraddhaDate(death, 2027, lat, lon);
      expect(res, isNotNull);
      final ms = res!.$1;
      expect(t.monthAt(ms), t.monthAt(death));
      expect(res.$2, isNotEmpty);
      // The tithi at sunrise on the computed day matches the death tithi.
      expect(t.at(t.sunriseFor(ms, lat, lon))[0], t.at(death)[0]);
    });

    test('next occurrence is in the future and within ~13 months', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final now = utcMsIst(2026, 12, 27, 10, 0);
      final next = nextOccurrence(death, now, 2026, lat, lon);
      expect(next, isNotNull);
      expect(next!.$1, greaterThanOrEqualTo(now - 86400000));
      expect(next.$1, lessThan(now + 400 * 86400000));
      expect(next.$2, greaterThanOrEqualTo(0));
    });

    test('shraddha text carries the month, tithi, date and reason', () {
      final death = utcMsIst(2019, 3, 5, 14, 20);
      final text = shraddhaText(death, 2027, lat, lon);
      expect(text, contains('Shraddha: '));
      expect(text, contains(Tithi.instance.label(Tithi.instance.at(death)[0])));
    });
  });

  group('star birthdays', () {
    test('janma nakshatra day falls in the birth month', () {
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
    test('produces today, period and transit sentences with birth data', () {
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
      expect(g.today.first, contains('tara bala is'));
    });
  });

  group('observances & parsing', () {
    test('observance JSON round-trips', () {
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

    test('date and time parsing follows the original formats', () {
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
    });

    test('next observance search finds a match within 46 days', () {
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

    test('chandra day start is IST midnight', () {
      final ms = utcMsIst(2026, 12, 27, 10, 0);
      expect(ChandraAlerts.dayStart(ms), utcMsIst(2026, 12, 27, 0, 0));
    });
  });
}

/// Epoch ms for an IST wall-clock time.
int utcMsIst(int y, int m, int d, int hh, int mm) =>
    DateTime.utc(y, m, d, hh, mm).millisecondsSinceEpoch - istOffsetMs;
