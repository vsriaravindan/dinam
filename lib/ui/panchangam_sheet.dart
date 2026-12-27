import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/panchangam.dart';
import '../core/tithi.dart';
import 'palette.dart';
import 'widgets.dart';

Future<void> showPanchangamSheet(BuildContext context, DinamController c, int dayMs) {
  final p = Palette.of(context);
  return showSheet<void>(
    context,
    builder: (ctx) {
      final size = MediaQuery.sizeOf(ctx);
      final width = math.min(size.width * 0.94, 560.0);
      final height = size.height * 0.88;
      return Center(
        child: SizedBox(
          width: width,
          height: height,
          child: Container(
            decoration: BoxDecoration(color: p.paper, borderRadius: BorderRadius.circular(20)),
            clipBehavior: Clip.antiAlias,
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: SingleChildScrollView(
              child: _PanchangamBody(controller: c, palette: p, dayMs: dayMs),
            ),
          ),
        ),
      );
    },
  );
}

class _PanchangamBody extends StatelessWidget {
  const _PanchangamBody({required this.controller, required this.palette, required this.dayMs});
  final DinamController controller;
  final Palette palette;
  final int dayMs;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final t = Tithi.instance;
    final lat = controller.lat;
    final lon = controller.lon;
    final sunrise = t.sunriseFor(dayMs, lat, lon);
    final sunset = t.sunsetFor(dayMs, lat, lon);
    final nextSunrise = t.sunriseFor(86400000 + dayMs, lat, lon);
    final ti = t.at(sunrise);
    final tn = ti[0];
    final half = ((sunrise ~/ 60000) - ti[1]) / math.max(ti[2] - ti[1], 1) >= 0.5;
    final kalam = Panchangam.instance.kalam(dayMs, sunrise, sunset);
    final ab = Panchangam.instance.abhijit(sunrise, sunset);
    final gowri = Panchangam.instance.gowri(dayMs, sunrise, sunset, nextSunrise);

    String span(Span s) => '${timeHmmA(s.start)}  -  ${timeHmmA(s.end)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(dateEeeeDMMMM(dayMs), style: displayStyle(24, color: p.ink)),
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 2, 0, 4),
          child: Text(
            controller.prefs.locName.toUpperCase(),
            style: monoStyle(9.5, em: 0.1, color: p.inkSoft),
          ),
        ),
        _head('PANCHANGAM'),
        _row('Tithi', '${tn <= 15 ? 'Sukla' : 'Krsna'} ${t.bareName(tn)}'),
        _row('Nakshatra', Tithi.nakshatras[t.nakshatraAt(sunrise)]),
        _row('Yoga', yogaNames[t.yogaAt(sunrise)]),
        _row('Karana', karanaName(tn, half)),
        _row('Sunrise', timeHmmA(sunrise)),
        _row('Sunset', timeHmmA(sunset)),
        _head('KALAM'),
        _row(kalam.$1.name, span(kalam.$1)),
        _row(kalam.$2.name, span(kalam.$2)),
        _row(kalam.$3.name, span(kalam.$3)),
        _head('ABHIJIT'),
        Text(span(ab), style: sansStyle(15, color: p.patina)),
        _head('GOWRI PANCHANGAM'),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('Daylight and night in eight parts each', style: sansStyle(11, color: p.inkSoft)),
        ),
        for (final s in gowri)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Expanded(
                  flex: 52,
                  child: Text(span(s), style: monoStyle(10.5, color: p.inkSoft, height: 1.2)),
                ),
                Expanded(
                  flex: 48,
                  child: Text(
                    s.name,
                    style: sansStyle(
                      13,
                      color: Panchangam.instance.isAuspicious(s.name) ? p.patina : p.inkSoft,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SheetButton('Close', filled: false, palette: p, onTap: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ],
    );
  }

  Widget _head(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(0, 16, 0, 6),
        child: Text(title, style: monoStyle(9.5, weight: FontWeight.bold, em: 0.1, color: palette.patina)),
      );

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.only(top: 1, right: 8),
                child: Text(k, style: monoStyle(9.5, em: 0.1, color: palette.inkSoft, height: 1.2)),
              ),
            ),
            Expanded(
              flex: 6,
              child: Text(v, style: sansStyle(13.5, color: palette.ink, height: 1.25)),
            ),
          ],
        ),
      );
}
