import 'package:material_ui/material_ui.dart';

import '../core/astro.dart';
import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/tithi.dart';
import 'dialogs_extra.dart';
import 'glyphs.dart';
import 'palette.dart';
import 'widgets.dart';

class ChartTab extends StatelessWidget {
  const ChartTab({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _MyChart(controller: c),
        _Ashtama(controller: c),
        _Peyarchi(controller: c),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SheetButton('All twelve rasi phala', filled: false, palette: p, onTap: c.openRasi),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SheetButton('About Dinam', filled: false, palette: p, onTap: c.openAbout),
          ),
        ),
      ],
    );
  }
}

class _MyChart extends StatelessWidget {
  const _MyChart({required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final prefs = c.prefs;
    final title = SectionTitle('MY CHART', accent: p.patina, palette: p);
    if (prefs.birthMs == 0 && prefs.natalMoon < 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          title,
          CardBox(
            border: p.patina,
            palette: p,
            children: [
              HintText('Add your birth details and the app will mark your Chandra Ashtamam days.', palette: p),
              SealButton(
                key: const ValueKey('set_birth_details'),
                label: 'Set birth details',
                palette: p,
                onTap: () => showBirthDialog(context, c),
              ),
            ],
          ),
        ],
      );
    }
    final t = Tithi.instance;
    final natal = prefs.natalMoon >= 0 ? prefs.natalMoon : t.moonSignAt(prefs.birthMs);
    final name = prefs.birthName.isEmpty ? 'Me' : prefs.birthName;
    final details = '${fmtDateIso(prefs.birthDate)}  ${fmtTime12(prefs.birthTime)} - ${prefs.birthPlace}';
    final natalNak = prefs.natalNak;
    (int, int)? next;
    if (natalNak >= 0) {
      next = prefs.birthMs > 0
          ? nextStarBirthday(prefs.birthMs, natalNak, c.nowMs, c.now.year, c.lat, c.lon)
          : nextMonthlyStarDay(natalNak, c.nowMs, c.lat, c.lon);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        title,
        CardBox(
          border: p.patina,
          palette: p,
          children: [
            Text(name, style: displayStyle(17, color: p.ink)),
            const SizedBox(height: 2),
            Text(details, style: sansStyle(12.5, color: p.inkSoft, height: 1.25)),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: p.patinaPale, borderRadius: BorderRadius.circular(5)),
                child: Text(
                  'CHANDRA IN ${Tithi.signs[natal].toUpperCase()}',
                  style: monoStyle(10.5, weight: FontWeight.bold, em: 0.06, color: p.patina, height: 1.2),
                ),
              ),
            ),
            if (next != null) ...[
              DividerLine(p),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'JANMA NAKSHATRA DAY',
                          style: monoStyle(9.5, weight: FontWeight.bold, em: 0.1, color: p.patina),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: Text(
                            dateEeeDMmmY(next.$1),
                            style: displayStyle(15, color: p.ink, height: 1.15),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            '${Tithi.nakshatras[natalNak]} - ${prefs.birthMs > 0 ? 'the birth star, in your birth month' : 'monthly return'}',
                            style: sansStyle(12.5, color: p.inkSoft, height: 1.25),
                          ),
                        ),
                      ],
                    ),
                  ),
                  RingView(
                    next.$2,
                    size: 60,
                    accent: p.goldDeep,
                    track: p.line,
                    label: p.ink,
                    muted: p.inkSoft,
                  ),
                ],
              ),
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: SmallButton(
                'Change birth details',
                palette: p,
                onTap: () => showBirthDialog(context, c),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Ashtama extends StatelessWidget {
  const _Ashtama({required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final prefs = c.prefs;
    if (prefs.birthMs == 0 || prefs.natalMoon < 0) return const SizedBox.shrink();
    final natal = prefs.natalMoon;
    final eighth = (natal + 7) % 12;
    final t = Tithi.instance;
    final windows = t.transitWindows(eighth, c.nowMs, 1);
    final children = <Widget>[
      Text(
        'Moon in ${Tithi.signs[eighth]}, the 8th from your Chandra in ${Tithi.signs[natal]}.',
        style: sansStyle(12.5, color: p.inkSoft, height: 1.3),
      ),
    ];
    for (var i = 0; i < windows.length; i++) {
      final w = windows[i];
      if (i > 0) children.add(DividerLine(p));
      children.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${dateDMonY(w.$1)}  ${timeHHmm(w.$1)}  to  ${dateDMonY(w.$2)}  ${timeHHmm(w.$2)} IST',
              style: monoStyle(12, weight: FontWeight.bold, color: i == 0 ? p.vermilion : p.ink, height: 1.3),
            ),
            if (i == 0)
              Text('in progress or next', style: monoStyle(9.5, color: p.inkSoft)),
          ],
        ),
      ));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionTitle('CHANDRA ASHTAMAM', accent: p.vermilion, palette: p),
        CardBox(border: p.goldEdge, palette: p, children: children),
      ],
    );
  }
}

class _Peyarchi extends StatelessWidget {
  const _Peyarchi({required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final t = Tithi.instance;
    final now = c.nowMs;
    const order = [
      ('jupiter', 'Guru'),
      ('saturn', 'Sani'),
      ('rahu', 'Rahu'),
      ('ketu', 'Ketu'),
      ('sun', 'Suryan'),
      ('mars', 'Sevvai'),
      ('venus', 'Sukran'),
      ('mercury', 'Budhan'),
    ];
    final children = <Widget>[
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text('When each graha next changes rasi.', style: sansStyle(12.5, color: p.inkSoft)),
      ),
    ];
    for (final e in order) {
      final nt = t.nextTransit(e.$1, now);
      if (nt == null) continue;
      children.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              flex: 34,
              child: Text(
                e.$2.toUpperCase(),
                style: monoStyle(10.5, weight: FontWeight.bold, em: 0.08, color: p.inkSoft, height: 1.2),
              ),
            ),
            Expanded(
              flex: 34,
              child: Text('to ${Tithi.signs[nt.$1]}', style: sansStyle(13.5, color: p.ink, height: 1.25)),
            ),
            Expanded(
              flex: 32,
              child: Text(dateDMonY(nt.$2), style: monoStyle(11, color: p.indigo, height: 1.2)),
            ),
          ],
        ),
      ));
      children.add(DividerLine(p));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionTitle('PEYARCHI', accent: p.indigo, palette: p),
        CardBox(border: p.indigoEdge, palette: p, children: children),
      ],
    );
  }
}
