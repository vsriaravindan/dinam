import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/festivals.dart';
import '../core/formats.dart';
import '../core/tithi.dart';
import 'glyphs.dart';
import 'palette.dart';
import 'panchangam_sheet.dart';

class CalendarTab extends StatelessWidget {
  const CalendarTab({super.key, required this.controller});
  final DinamController controller;

  Color _toneColor(Palette p, Tone tone) {
    switch (tone) {
      case Tone.festival:
        return p.vermilion;
      case Tone.fast:
        return p.patina;
      case Tone.moon:
        return p.indigo;
      case Tone.star:
        return p.goldDeep;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final t = Tithi.instance;
    final now = c.nowMs;
    final nowIst = Tithi.local(now);
    final year = c.calYear ?? (c.calYear = nowIst.year);
    final month = c.calMonth ?? (c.calMonth = nowIst.month - 1);
    final lat = c.lat;
    final lon = c.lon;

    final firstMs = DateTime(year, month + 1, 1, 12).millisecondsSinceEpoch;
    final daysInMonth = DateTime(year, month + 2, 0).day;
    final lastMs = DateTime(year, month + 1, daysInMonth, 12).millisecondsSinceEpoch;
    final tamil1 = Tithi.months[t.monthAt(firstMs)];
    final tamil2 = Tithi.months[t.monthAt(lastMs)];
    final tamilLabel = tamil1 == tamil2 ? tamil1 : '$tamil1  -  $tamil2';

    // Month navigation header.
    final header = Padding(
      padding: const EdgeInsets.fromLTRB(4, 14, 4, 10),
      child: Row(
        children: [
          _arrow(p, true, () => c.shiftCalendarMonth(-1)),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${gregMonths[month].toUpperCase()}  $year',
                  key: const ValueKey('calendar_month'),
                  textAlign: TextAlign.center,
                  style: displayStyle(24, color: p.ink, height: 1.1),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    tamilLabel,
                    textAlign: TextAlign.center,
                    style: monoStyle(9.5, em: 0.08, color: p.inkSoft),
                  ),
                ),
              ],
            ),
          ),
          _arrow(p, false, () => c.shiftCalendarMonth(1)),
        ],
      ),
    );

    final weekdays = Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
      child: Row(
        children: [
          for (final w in const ['S', 'M', 'T', 'W', 'T', 'F', 'S'])
            Expanded(
              child: Text(w, textAlign: TextAlign.center, style: monoStyle(9, color: p.inkSoft)),
            ),
        ],
      ),
    );

    final screenW = MediaQuery.sizeOf(context).width;
    final cellH = (((screenW - 8) / 7) * 1.45).clamp(76.0, 112.0);
    final firstWeekdaySun0 = DateTime(year, month + 1, 1).weekday % 7;
    final total = firstWeekdaySun0 + daysInMonth;
    final cells = <Widget>[];
    final observances = c.prefs.observances.where((o) => o.enabled && o.tithis.isNotEmpty).toList();
    final marksForLegend = <String, (String, Tone, String)>{};
    final thisMonth = <(int, String)>[];

    for (var i = 0; i < total; i++) {
      if (i < firstWeekdaySun0) {
        cells.add(Expanded(child: SizedBox(height: cellH + 4)));
        continue;
      }
      final day = i - firstWeekdaySun0 + 1;
      final cellMs = DateTime(year, month + 1, day, 12).millisecondsSinceEpoch;
      final basisMs = c.basisMoment(cellMs);
      final tithi = t.at(basisMs)[0];
      final isToday = nowIst.year == year && nowIst.month == month + 1 && nowIst.day == day;
      final isPast = cellMs < now - 86400000;
      final marks = Festivals.instance.forDay(cellMs, lat, lon, basisMs);
      final pradosham = marks.any((m) => m.id == 'BULL');
      final shown = marks.take(2).toList();

      cells.add(
        Expanded(
          child: GestureDetector(
            key: ValueKey('cal_day_$day'),
            behavior: HitTestBehavior.opaque,
            onTap: () => showPanchangamSheet(context, c, cellMs),
            child: Container(
              height: cellH,
              margin: const EdgeInsets.all(2),
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 5),
              decoration: BoxDecoration(
                color: pradosham ? p.patinaPale : p.cardBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isToday ? p.goldDeep : p.line,
                  width: isToday ? 2 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '$day',
                    textAlign: TextAlign.end,
                    style: monoStyle(13, weight: FontWeight.bold, color: isPast ? p.inkSoft : p.ink, height: 1.2),
                  ),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Row(
                        children: [
                          for (final m in shown)
                            Padding(
                              padding: const EdgeInsets.only(right: 3),
                              child: CalendarGlyphIcon(
                                m.id,
                                color: _toneColor(p, m.tone),
                                size: m.major ? 15 : 12,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // Month list + legend bookkeeping (same order as the original loop).
      for (final m in marks) {
        final key = '${m.id}|${m.name}';
        if (!marksForLegend.containsKey(key)) {
          marksForLegend[key] = (m.id, m.tone, m.name);
        }
      }
      Mark? major;
      for (final m in marks) {
        if (m.major) {
          major = m;
          break;
        }
      }
      if (major != null) {
        thisMonth.add((day, major.name));
      } else {
        for (final o in observances) {
          if (o.matches(tithi)) {
            thisMonth.add((day, o.name));
            break;
          }
        }
      }
    }
    while (cells.length % 7 != 0) {
      cells.add(Expanded(child: SizedBox(height: cellH + 4)));
    }
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 7) {
      rows.add(Row(children: cells.sublist(i, i + 7)));
    }

    final out = <Widget>[
      header,
      weekdays,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(children: rows),
      ),
    ];

    if (thisMonth.isNotEmpty) {
      out.add(Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 0, 6),
        child: Text('THIS MONTH', style: monoStyle(9.5, weight: FontWeight.bold, em: 0.1, color: p.goldDeep)),
      ));
      for (final e in thisMonth) {
        out.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text('${two(e.$1)}  ${monthShortUpper(month)}', style: monoStyle(10, color: p.inkSoft)),
              ),
              Flexible(child: Text(e.$2, style: sansStyle(13.5, color: p.ink))),
            ],
          ),
        ));
      }
    }

    if (marksForLegend.isNotEmpty) {
      out.add(Padding(
        padding: const EdgeInsets.fromLTRB(8, 20, 0, 6),
        child: Text('LEGEND', style: monoStyle(9.5, weight: FontWeight.bold, em: 0.1, color: p.inkSoft)),
      ));
      const order = [Tone.festival, Tone.moon, Tone.fast, Tone.star];
      final entries = marksForLegend.values.toList()
        ..sort((a, b) {
          final c1 = order.indexOf(a.$2).compareTo(order.indexOf(b.$2));
          return c1 != 0 ? c1 : a.$3.compareTo(b.$3);
        });
      for (final e in entries) {
        out.add(Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: CalendarGlyphIcon(e.$1, color: _toneColor(p, e.$2), size: 15),
              ),
              Flexible(child: Text(e.$3, style: sansStyle(12.5, color: p.inkSoft))),
            ],
          ),
        ));
      }
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: out);
  }

  Widget _arrow(Palette p, bool left, VoidCallback onTap) => GestureDetector(
        key: ValueKey(left ? 'cal_prev' : 'cal_next'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Transform.rotate(
            angle: left ? math.pi / 2 : -math.pi / 2,
            child: GlyphIcon(GlyphKind.chevron, color: p.inkSoft, size: 24),
          ),
        ),
      );
}
