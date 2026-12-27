import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/astro.dart';
import '../core/dinam_controller.dart';
import '../core/formats.dart';
import '../core/models.dart';
import '../core/rasi_palan.dart';
import '../core/tithi.dart';
import 'dialogs_extra.dart';
import 'glyphs.dart';
import 'palette.dart';
import 'panchangam_sheet.dart';
import 'widgets.dart';

class TodayTab extends StatelessWidget {
  const TodayTab({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Header(controller: controller),
        _WeekStrip(controller: controller),
        _PanchangamSection(controller: controller),
        _ForYouSection(controller: controller),
      ],
    );
  }
}

// ------------------------------------------------------------------ header
class _Header extends StatelessWidget {
  const _Header({required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final t = Tithi.instance;
    final now = c.nowMs;
    final moment = c.basisMoment(now);
    final tonight = t.at(moment)[0];
    final month = Tithi.months[t.monthAt(now)];
    final obs = c.prefs.observances.where((o) => o.enabled && o.matches(tonight)).toList();
    final paksha = tonight <= 15 ? 'SUKLA - VALARPIRAI' : 'KRSNA - THEIPIRAI';
    final tname = t.bareName(tonight);
    final nak = Tithi.nakshatras[t.nakshatraAt(moment)];
    final mday = ((moment - t.monthStartFor(moment)) ~/ 86400000) + 1;
    final mode = c.prefs.themeMode;
    final modeLabel = mode == 'light' ? 'LIGHT' : (mode == 'dark' ? 'DARK' : 'AUTO');
    final basis = c.prefs.tithiBasis;

    final parts = paksha.split(' - ');
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 10, 4, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(color: p.gold, borderRadius: BorderRadius.circular(1)),
              ),
              Text('DINAM', style: monoStyle(11, weight: FontWeight.bold, em: 0.12, color: p.ink)),
              const Spacer(),
              GestureDetector(
                key: const ValueKey('theme_toggle'),
                behavior: HitTestBehavior.opaque,
                onTap: c.cycleTheme,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: p.paperDeep,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: p.line, width: 1),
                  ),
                  child: Text(modeLabel, style: monoStyle(9.5, weight: FontWeight.bold, em: 0.1, color: p.inkSoft)),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 26, bottom: 6),
            child: Text('TONIGHT', style: monoStyle(10, em: 0.06, color: p.inkSoft)),
          ),
          Row(
            children: [
              for (var i = 0; i < parts.length; i++) ...[
                if (i > 0)
                  Container(
                    width: 13,
                    height: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 9),
                    color: p.patina,
                  ),
                Flexible(
                  child: Text(
                    parts[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: monoStyle(11, weight: FontWeight.bold, em: 0.06, color: p.patina, height: 1.15),
                  ),
                ),
              ],
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 2, 8, 6),
                  child: Text(
                    tname,
                    key: const ValueKey('tonight_tithi'),
                    style: displayStyle(40, color: p.ink, height: 1.05),
                  ),
                ),
              ),
              GestureDetector(
                key: const ValueKey('panchangam_seal'),
                behavior: HitTestBehavior.opaque,
                onTap: () => showPanchangamSheet(context, c, now),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: GlyphIcon(GlyphKind.panchangamSeal, color: p.goldDeep, size: 38),
                ),
              ),
            ],
          ),
          Text('$month $mday  -  $nak', style: sansStyle(12.5, color: p.inkSoft)),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    'TITHI AND NAKSHATRA AT',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: monoStyle(9.5, em: 0.08, color: p.inkSoft),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  key: const ValueKey('basis_toggle'),
                  behavior: HitTestBehavior.opaque,
                  onTap: c.toggleBasis,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(9, 4, 7, 4),
                    decoration: BoxDecoration(
                      color: p.goldPale,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: p.goldEdge, width: 1),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(basis.toUpperCase(),
                            style: monoStyle(9.5, weight: FontWeight.bold, em: 0.06, color: p.ink, height: 1.15)),
                        const SizedBox(width: 3),
                        GlyphIcon(GlyphKind.chevron, color: p.inkSoft, size: 11),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(height: 1, margin: const EdgeInsets.only(top: 18), color: p.line),
          if (obs.isEmpty) _nextObservanceTag(c, p) else _vrathamTag(obs, p),
        ],
      ),
    );
  }

  Widget _vrathamTag(List<Observance> obs, Palette p) => Align(
        alignment: Alignment.centerLeft,
        child: TagPill(
          'VRATHAM TODAY  -  ${obs.map((o) => o.name).join(', ')}',
          bg: p.gold,
          fg: p.onGold,
        ),
      );

  Widget _nextObservanceTag(DinamController c, Palette p) {
    final next = nextObservance(c.prefs.observances, c.nowMs, c.lat, c.lon);
    if (next == null) return const SizedBox.shrink();
    final (name, ms, days) = next;
    final w = days == 0 ? 'tonight' : (days == 1 ? 'tomorrow' : 'in $days days');
    final d = dateDMon(ms);
    return Align(
      alignment: Alignment.centerLeft,
      child: TagPill('NEXT  -  $name  -  $w ($d)', bg: p.patinaPale, fg: p.patina),
    );
  }
}

// --------------------------------------------------------------- week strip
class _WeekStrip extends StatefulWidget {
  const _WeekStrip({required this.controller});
  final DinamController controller;

  @override
  State<_WeekStrip> createState() => _WeekStripState();
}

class _WeekStripState extends State<_WeekStrip> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.controller.moonSweepDone = true;
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = widget.controller;
    final t = Tithi.instance;
    final obs = c.prefs.observances.where((o) => o.enabled && o.tithis.isNotEmpty).toList();
    final now = c.nowMs;

    int tithiOf(int ms) => t.at(c.basisMoment(ms))[0];
    int boundary(int dir) {
      for (var i = 0; i < 40; i++) {
        final th = tithiOf(now + dir * i * 86400000);
        if (th == 15 || th == 30) return i;
      }
      return 15;
    }

    final back = boundary(-1);
    final forward = boundary(1);
    final count = back + forward + 1;
    final firstMs = now - back * 86400000;
    const gap = 6.0;
    final screenW = MediaQuery.sizeOf(context).width;
    final cellW = ((screenW - 32) / 7) - gap;
    final animate = !c.moonSweepDone;

    final cells = <Widget>[];
    for (var i = 0; i < count; i++) {
      final ms = firstMs + i * 86400000;
      final th = tithiOf(ms);
      final hasObs = obs.any((o) => o.matches(th));
      final isToday = i == back;
      final phase = c.moonPhaseAt(Tithi.noonFor(ms));
      final dayMs = c.basisMoment(Tithi.noonFor(ms));
      final tamilDay = ((dayMs - t.monthStartFor(dayMs)) ~/ 86400000) + 1;
      final englishDay = Tithi.local(ms).day;
      final letter = const ['M', 'T', 'W', 'T', 'F', 'S', 'S'][Tithi.local(ms).weekday - 1];
      cells.add(
        Container(
          width: cellW,
          margin: const EdgeInsets.only(right: gap),
          padding: const EdgeInsets.symmetric(vertical: 5),
          decoration: BoxDecoration(
            color: th <= 15 ? p.goldPale : p.indigoPale,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isToday ? p.goldDeep : Colors.transparent,
              width: isToday ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 13,
                child: Center(
                  child: Text(letter, style: monoStyle(9, em: 0.05, color: p.inkSoft, height: 1.0)),
                ),
              ),
              SizedBox(
                height: 18,
                child: Center(
                  child: Text('${th <= 15 ? th : th - 15}',
                      style: monoStyle(12, weight: FontWeight.bold, color: p.ink, height: 1.0)),
                ),
              ),
              const SizedBox(height: 3),
              MoonGlyph(
                litFraction: phase.$1,
                waning: phase.$2,
                unlitColor: p.dark ? p.paper : p.inkSoft,
                litColor: p.dark ? p.inkSoft : p.paper,
                ringColor: p.inkSoft,
                size: 26,
                delayMs: animate ? math.min(i, 7) * 20 : 0,
              ),
              const SizedBox(height: 3),
              SizedBox(
                height: 13,
                child: Center(
                  child: Text('$tamilDay/$englishDay',
                      style: monoStyle(9, em: 0.02, color: p.inkSoft, height: 1.0)),
                ),
              ),
              const SizedBox(height: 5),
              Container(
                width: hasObs ? 18 : 6,
                height: 3,
                decoration: BoxDecoration(
                  color: hasObs ? p.goldDeep : p.line,
                  borderRadius: BorderRadius.circular(1.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final target = ((cellW + gap) * back) - (gap * 2);
      final max = _scroll.position.maxScrollExtent;
      _scroll.jumpTo(target.clamp(0.0, max));
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 10, 0, 6),
          child: Text(
            'TITHI BY DAY  -  AT ${c.prefs.tithiBasis.toUpperCase()}  -  SWIPE',
            style: monoStyle(9.5, em: 0.1, color: p.inkSoft),
          ),
        ),
        SingleChildScrollView(
          key: const ValueKey('week_strip'),
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(children: cells),
        ),
      ],
    );
  }
}

// ------------------------------------------------------- panchangam section
class _PanchangamSection extends StatelessWidget {
  const _PanchangamSection({required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final t = Tithi.instance;
    final now = c.nowMs;
    final d = Tithi.local(now);
    final noon = Tithi.utcMs(d.year, d.month, d.day, 12, 0) - istOffsetMs;
    final se = t.solar(noon, c.lat, c.lon);
    final dayStart = Tithi.utcMs(d.year, d.month, d.day, 0, 0) - istOffsetMs;
    final sunrise = dayStart + (se[0] * 60000).truncate();
    final basis = c.basisMoment(now);
    final ti = t.at(basis);
    final tithi = ti[0];
    final nak = Tithi.nakshatras[t.nakshatraAt(basis)];
    final yoga = yogaNames[t.yogaAt(basis)];
    final half = ((basis ~/ 60000) - ti[1]) / math.max(ti[2] - ti[1], 1) >= 0.5;
    final karana = karanaName(tithi, half);
    final vara = weekdayLong[c.now.weekday - 1];
    final seg = (se[1] - se[0]) / 8.0;
    final rIdx = PanchangamRahu.index(javaWeekday(c.now));
    final rStart = se[0] + ((rIdx - 1) * seg);
    final rEnd = rStart + seg;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SectionTitle('PANCHANGAM', accent: p.gold, palette: p),
        CardBox(
          border: p.goldEdge,
          palette: p,
          children: [
            Text('$vara  -  ${Tithi.months[t.monthAt(sunrise)]}', style: displayStyle(17, color: p.ink)),
            const SizedBox(height: 2),
            _line(p, 'Tithi', t.label(tithi)),
            _line(p, 'Nakshatra', nak),
            _line(p, 'Yoga', yoga),
            _line(p, 'Karana', karana),
            _line(p, 'Sunrise', fmtClock(se[0])),
            _line(p, 'Sunset', fmtClock(se[1])),
            _line(p, 'Rahu kalam', '${fmtClock(rStart)} - ${fmtClock(rEnd)}'),
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 2),
              child: Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 1, right: 8),
                      child: Text('LOCATION', style: monoStyle(9.5, em: 0.1, color: p.inkSoft, height: 1.2)),
                    ),
                  ),
                  Expanded(
                    flex: 6,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(c.prefs.locName, style: sansStyle(13.5, color: p.ink, height: 1.2)),
                        ),
                        GestureDetector(
                          key: const ValueKey('change_location'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () => showLocationDialog(context, c),
                          child: Container(
                            height: 32,
                            margin: const EdgeInsets.only(left: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.paperDeep,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: p.lineStrong, width: 1),
                            ),
                            child: Text('Change', style: mediumStyle(12, color: p.ink)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Tithi, nakshatra, yoga and karana at ${c.prefs.tithiBasis} - as a panchangam reads them.',
                style: sansStyle(11, color: p.inkSoft, height: 1.25),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _line(Palette p, String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.only(top: 1, right: 8),
                child: Text(k.toUpperCase(), style: monoStyle(9.5, em: 0.1, color: p.inkSoft, height: 1.2)),
              ),
            ),
            Expanded(
              flex: 6,
              child: Text(v, style: sansStyle(13.5, color: p.ink, height: 1.25)),
            ),
          ],
        ),
      );
}

/// Rahu kalam octant by Java weekday (Sunday = 1 … Saturday = 7).
class PanchangamRahu {
  static int index(int weekday) {
    switch (weekday) {
      case 1:
        return 8;
      case 2:
        return 2;
      case 3:
        return 7;
      case 4:
        return 5;
      case 5:
        return 6;
      case 6:
        return 4;
      default:
        return 3;
    }
  }
}

// ------------------------------------------------------------ for you today
class _ForYouSection extends StatelessWidget {
  const _ForYouSection({required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    final prefs = c.prefs;
    final title = SectionTitle('FOR YOU TODAY', accent: p.patina, palette: p);
    if (prefs.birthMs == 0) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          title,
          CardBox(
            border: p.patina,
            palette: p,
            children: [HintText('Add your birth details under CHART to see how the day sits against your chart.', palette: p)],
          ),
        ],
      );
    }
    final t = Tithi.instance;
    final now = c.nowMs;
    final lat = c.lat;
    final lon = c.lon;
    final sunset = t.sunsetFor(now, lat, lon);
    final birthMs = prefs.birthMs;
    final natalMoon = prefs.natalMoon >= 0 ? prefs.natalMoon : t.moonSignAt(birthMs);
    final natalNak = prefs.natalNak >= 0 ? prefs.natalNak : t.nakshatraAt(birthMs);
    final todayMoon = t.moonSignAt(sunset);
    final todayNak = t.nakshatraAt(sunset);
    final taraNum = (((todayNak - natalNak) + 27) % 27) + 1;
    const taraNames = ['Janma', 'Sampat', 'Vipat', 'Kshema', 'Pratyari', 'Sadhaka', 'Vadha', 'Mitra', 'Atimitra'];
    final tara = taraNames[(taraNum - 1) % 9];
    final taraGood = const {'Sampat', 'Kshema', 'Sadhaka', 'Mitra', 'Atimitra'}.contains(tara);
    final relation = ((todayMoon - natalMoon) + 12) % 12;
    final String moonNote;
    switch (relation) {
      case 0:
        moonNote = 'Janma rasi - your own sign';
      case 3:
      case 6:
      case 10:
        moonNote = 'favourable from your Chandra';
      case 7:
        moonNote = 'Ashtama - 8th from your Chandra';
      default:
        moonNote = 'neutral from your Chandra';
    }
    const lords = ['Suryan', 'Chandran', 'Sevvai', 'Budhan', 'Guru', 'Sukran', 'Sani'];
    const directions = ['East', 'North-West', 'South', 'North', 'North-East', 'South-East', 'West'];
    const numbers = ['1', '2', '9', '5', '3', '6', '8'];
    const colours = ['red / copper', 'white / cream', 'red / coral', 'green', 'yellow / gold', 'white / silver', 'black / deep blue'];
    final dow = c.now.weekday % 7; // Sunday = 0
    final isStarDay = todayNak == natalNak;

    final children = <Widget>[
      _bullet(p, 'Moon today', '${Tithi.signs[todayMoon]} - $moonNote', relation == 7 ? p.vermilion : p.ink),
      _bullet(p, 'Tara bala', '$tara${taraGood ? ' - favourable' : ' - take care'}', taraGood ? p.patina : p.vermilion),
      _bullet(p, 'Nakshatra', Tithi.nakshatras[todayNak], p.ink),
      _bullet(p, 'Janma star', '${Tithi.nakshatras[natalNak]}${isStarDay ? ' - today is your star day' : ''}', isStarDay ? p.patina : p.ink),
      _bullet(p, 'Direction', '${directions[dow]} (${lords[dow]})', p.ink),
      _bullet(p, 'Number', numbers[dow], p.ink),
      _bullet(p, 'Colour', '${colours[dow]} (${lords[dow]})', p.ink),
    ];

    if (natalMoon >= 0) {
      final g = guidanceNarrative(
        natal: natalMoon,
        natalNak: natalNak,
        birthMs: birthMs,
        nowMs: now,
        lat: lat,
        lon: lon,
        basisMomentMs: c.basisMoment(now),
      );
      if (g.today.isNotEmpty || g.period.isNotEmpty || g.transits.isNotEmpty) {
        children.add(DividerLine(p));
        final house = (((todayMoon - natalMoon) + 12) % 12) + 1;
        final word = RasiPalan.instance.publishedWord(Tithi.dayStartOf(now), natalMoon) ??
            RasiPalan.instance.paliWord(house, t.at(sunset)[0]);
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(0, 2, 0, 8),
          child: Text(
            'RASI PHALA  -  ${Tithi.signs[natalMoon].toUpperCase()}  -  ${word.toUpperCase()}',
            style: monoStyle(9.5, weight: FontWeight.bold, em: 0.1, color: p.patina),
          ),
        ));
        children.add(_block(p, 'TODAY', p.patina, p.patinaPale, g.today));
        children.add(_block(p, 'PERIOD', p.goldDeep, p.goldPale, g.period));
        for (final tr in g.transits) {
          children.add(Padding(
            padding: const EdgeInsets.fromLTRB(0, 2, 0, 7),
            child: Text(tr, style: sansStyle(13.5, color: p.ink, height: 1.3)),
          ));
        }
      }
    }
    children.add(Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        'Transits are read from the ephemeris against your Chandra; direction, number and colour are the classical associations of the weekday lord.',
        style: sansStyle(11, color: p.inkSoft, height: 1.3),
      ),
    ));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [title, CardBox(border: p.patina, palette: p, children: children)],
    );
  }

  Widget _bullet(Palette p, String label, String value, Color colour) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.only(top: 1, right: 8),
                child: Text(label.toUpperCase(), style: monoStyle(9.5, em: 0.1, color: p.inkSoft, height: 1.2)),
              ),
            ),
            Expanded(
              flex: 6,
              child: Text(value, style: sansStyle(13.5, color: colour, height: 1.25)),
            ),
          ],
        ),
      );

  Widget _block(Palette p, String label, Color labelColor, Color fill, List<String> list) {
    if (list.isEmpty) return const SizedBox.shrink();
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 6),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: Text(label, style: monoStyle(9, weight: FontWeight.bold, em: 0.12, color: labelColor)),
          ),
          for (final s in list)
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 1, 0, 5),
              child: Text(s, style: sansStyle(13.5, color: p.ink, height: 1.3)),
            ),
        ],
      ),
    );
  }
}
