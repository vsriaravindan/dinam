import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import 'glyphs.dart';
import 'palette.dart';
import 'widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.controller});
  final DinamController controller;

  static const List<(String, String)> paras = [
    ('Built by', 'Designed, developed and built by Visakan'),
    (
      'How it computes',
      'Swiss Ephemeris, using the ephemeris files that ship with Jagannatha Hora, with the Lahiri ayanamsa for the sidereal positions. Tithi needs no ayanamsa at all - it is the gap between Chandra and Suryan.',
    ),
    (
      'Your data',
      'Everything stays on this device. No account, no upload, no analytics. The app has no internet permission at all.',
    ),
    (
      'Coverage',
      '1950 to 2100 for tithi, nakshatra, yoga, Moon sign and graha transits.',
    ),
    (
      'Type and licence',
      'Display type is Instrument Serif, Copyright 2022 The Instrument Serif Project Authors, used under the SIL Open Font License 1.1. Ephemeris data is Swiss Ephemeris.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Row(
            children: [
              GestureDetector(
                key: const ValueKey('about_back'),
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
              Text('ABOUT', style: monoStyle(10, weight: FontWeight.bold, em: 0.12, color: p.ink)),
            ],
          ),
        ),
        SectionTitle('ABOUT', accent: p.gold, palette: p),
        CardBox(
          border: p.goldEdge,
          palette: p,
          children: [
            Text('Dinam', style: displayStyle(30, color: p.ink)),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 2, 0, 14),
              child: Text(
                'tithi - panchangam - vratham - shraddha',
                style: monoStyle(9.5, em: 0.08, color: p.inkSoft),
              ),
            ),
            for (final para in paras) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 0, 4),
                child: Text(
                  para.$1.toUpperCase(),
                  style: monoStyle(9.5, weight: FontWeight.bold, em: 0.1, color: p.gold),
                ),
              ),
              Text(para.$2, style: sansStyle(13.5, color: p.ink, height: 1.35)),
            ],
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'UNOFFICIAL BUILD - the author credit or signing key was altered. This copy is not the original app.',
                style: sansStyle(11.5, color: p.vermilion, height: 1.3),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: SmallButton(
                'Clear all my data',
                palette: p,
                color: p.vermilion,
                onTap: () => showNoticeDialog(
                  context,
                  title: 'Clear all data?',
                  message:
                      'This removes your birth details, shraddha records and observances from this phone. It cannot be undone.',
                  action: 'Clear',
                  onAction: c.wipeAll,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
