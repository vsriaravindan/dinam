import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/rasi_palan.dart';
import '../core/tithi.dart';
import 'glyphs.dart';
import 'palette.dart';

/// "RASI PHALA": the twelve moon signs with today's word.
class RasiPhalaScreen extends StatelessWidget {
  const RasiPhalaScreen({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final t = Tithi.instance;
    final now = c.nowMs;
    final moment = c.basisMoment(now);
    final moon = t.moonSignAt(moment);
    final todayTithi = t.at(moment)[0];
    final todayStart = Tithi.dayStartOf(now);
    final natal = c.prefs.natalMoon;
    final order = <int>[
      if (natal >= 0) natal,
      for (var r = 0; r < 12; r++)
        if (r != natal) r,
    ];
    final rasi = RasiPalan.instance;
    final rows = <Widget>[];
    for (var i = 0; i < order.length; i++) {
      final r = order[i];
      final house = (((moon - r) + 12) % 12) + 1;
      final raw = rasi.publishedWord(todayStart, r) ?? rasi.paliWord(house, todayTithi);
      final word = titleCaseWord(raw);
      final Color color;
      if (palanHeavy.contains(raw)) {
        color = p.vermilion;
      } else if (palanNeutral.contains(raw)) {
        color = p.inkSoft;
      } else {
        color = p.patina;
      }
      rows.add(
        Container(
          key: ValueKey('rasi_row_$r'),
          padding: EdgeInsets.symmetric(horizontal: r == natal ? 8 : 0, vertical: 11),
          decoration: r == natal
              ? BoxDecoration(color: p.patinaPale, borderRadius: BorderRadius.circular(8))
              : null,
          child: Row(
            children: [
              Expanded(
                flex: 58,
                child: Text(Tithi.signs[r], style: displayStyle(19, color: p.ink)),
              ),
              Expanded(
                flex: 42,
                child: Text(
                  word,
                  textAlign: TextAlign.right,
                  style: mediumStyle(15, color: color),
                ),
              ),
            ],
          ),
        ),
      );
      if (i != order.length - 1) {
        // no divider between rows; the original relies on spacing only
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Row(
            children: [
              GestureDetector(
                key: const ValueKey('rasi_back'),
                behavior: HitTestBehavior.opaque,
                onTap: c.closeOverlay,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Transform.rotate(
                    angle: 1.5707963267948966,
                    child: GlyphIcon(GlyphKind.chevron, color: p.ink, size: 22),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text('RASI PHALA', style: monoStyle(10, weight: FontWeight.bold, em: 0.12, color: p.ink)),
            ],
          ),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: p.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: p.line, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: rows,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 10, 6, 0),
          child: Text(
            "Words as printed for 2025-2027; Dinam's own reading resumes after that.",
            style: sansStyle(11, color: p.inkSoft, height: 1.3),
          ),
        ),
      ],
    );
  }
}
