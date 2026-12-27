import 'package:material_ui/material_ui.dart';

import '../core/dinam_controller.dart';
import 'kit.dart';
import 'logo.dart';
import 'palette.dart';
import 'widgets.dart';
import 'txt.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.controller});
  final DinamController controller;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final c = controller;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BackHeader(title: 'About Naal', subtitle: 'Version 2.3.0 · offline Tamil panchangam', onBack: c.closeOverlay),
        NightPanel(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const NaalMark(size: 62),
                  const SizedBox(width: 14),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Txt('Naal', style: displayStyle(48, color: p.onNight, height: 0.95)),
                        Txt('நாள்', style: tamilStyle(22, color: p.saffron, weight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Txt(
                'A daily Tamil panchangam, jathagam and transit guide that runs entirely on your phone. No account, no ads, no network permission.',
                style: sansStyle(13.5, color: p.onNight, height: 1.5),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Pill('Offline · no INTERNET permission', tone: 'night', filled: false, icon: Icons.lock_outline_rounded, fontSize: 11.5),
                  Pill('1900 – 2150', tone: 'night', filled: false, icon: Icons.date_range_rounded, fontSize: 11.5),
                ],
              ),
              const SizedBox(height: 10),
              Txt(
                'UNOFFICIAL BUILD · an independent rebuild of Dinam 1.1.1, built by Sri Aravindan. Not affiliated with or endorsed by the original app\'s publisher.',
                style: sansStyle(11.5, color: p.nightSoft, height: 1.45),
              ),
            ],
          ),
        ),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('What is new in Naal 2.3', style: displayStyle(22, color: p.ink, height: 1.05)),
              const SizedBox(height: 8),
              for (final line in const [
                'Porutham: marriage matching with the ten poruthams and Kuja dosha from two birth details.',
                'Muhurta finder: scan 30–90 days for a good day for a wedding, housewarming, vehicle purchase, naming ceremony, upanayanam, business opening or travel.',
                'Home-screen widget with today\'s tithi, nakshatra, sunrise/sunset, Rahu kalam and good time; optional morning panchangam and personal transit alerts (dasha, Sade Sati, peyarchi, janma nakshatra).',
                'Share jathagam and monthly panchangam cards as image or PDF; back up and restore all data as one JSON file.',
                'Elder-friendly mode with larger text, simpler Today layout and higher contrast; good-time-now banner; Today date picker; Namakaranam name letters.',
                'Full Tamil interface: switch English / தமிழ் in More → App language. Every label, reading, dialog, date and alert is translated, and the choice is remembered.',
                'A new name and mark: Naal (நாள், day), with a crescent cradling the sun, and a fresh interface in palm-leaf paper and midnight indigo with Tamil script alongside English labels.',
                'Every tithi, nakshatra, yoga, karana, lagna and planet position is computed live from Swiss Ephemeris sidereal longitudes — the engine Jagannatha Hora uses — instead of pre-baked lookup rows.',
                'Full Jathagam: Rasi and Navamsa charts, degree and nakshatra pada for all nine grahas, dignity, Kuja dosha, Vimshottari dasha in three levels and Ashtakavarga.',
                'Gochara for all twelve rasis on any day, computed from classical transit rules, plus Sade Sati and Chandra Ashtamam.',
                'Muhurta: good windows, Abhijit, Brahma muhurta and the full Gowri panchangam. The 6,500+ Indian place list searches districts too.',
                'Vratham wallpapers, Shraddham dates and chandra alerts carried forward; the ephemeris now covers 1900 – 2150.',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(Icons.check_circle_rounded, size: 15, color: p.good),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Txt(line, style: sansStyle(12.5, color: p.ink, height: 1.42))),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('Where the numbers come from', style: displayStyle(22, color: p.ink, height: 1.05)),
              const SizedBox(height: 6),
              LedgerRow(
                label: 'Ephemeris',
                value: 'Swiss Ephemeris · Lahiri ayanamsa',
                sub: 'True sidereal longitudes (Sun to Ketu) sampled every six hours from Swiss Ephemeris, the open-source astro library by Astrodienst (AGPL-3.0).',
                icon: Icons.public_rounded,
                dense: true,
              ),
              LedgerRow(
                label: 'Rules',
                value: 'P.V.R. Narasimha Rao · Jagannatha Hora',
                sub: 'Panchanga, divisional charts, Vimshottari dasha and Ashtakavarga follow his book "Vedic Astrology: An Integrated Approach" and the Jagannatha Hora software lineage.',
                icon: Icons.menu_book_rounded,
                dense: true,
              ),
              LedgerRow(
                label: 'Cross-check',
                value: 'PyJHora',
                sub: 'The open-source Python implementation of those rules was used at build time to verify 7 panchanga cases and 3 full birth charts (signs, degrees, lagna, Navamsa, dasha, BAV/SAV). Its 21 engine tests run in CI.',
                icon: Icons.fact_check_rounded,
                dense: true,
              ),
              LedgerRow(
                label: 'Places',
                value: 'GeoNames · CC BY 4.0',
                sub: 'Indian town and district list via PyJHora\'s GeoNames extract, plus the Tamil Nadu places from the original app.',
                icon: Icons.place_rounded,
                dense: true,
              ),
              LedgerRow(
                label: 'Type',
                value: 'Instrument Serif · SIL OFL 1.1',
                sub: 'Display typefaces and festival art are used under the SIL Open Font License; festival rules are rule-based.',
                icon: Icons.text_fields_rounded,
                dense: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Txt('Your data stays here', style: displayStyle(22, color: p.ink, height: 1.05)),
              const SizedBox(height: 6),
              Txt(
                'Location, birth details, observances, shraddha records and wallpaper state live only in the app\'s private storage. Nothing is uploaded, and the app does not ask for INTERNET. Clearing data removes all of it, including the saved wallpaper copy.',
                style: sansStyle(12.5, color: p.inkSoft, height: 1.45),
              ),
              const SizedBox(height: 12),
              GhostButton(
                'Clear all my data',
                key: const ValueKey('about_clear'),
                icon: Icons.delete_outline_rounded,
                tone: p.vermilion,
                onTap: () {
                  showNoticeDialog(
                    context,
                    title: 'Clear all my data?',
                    message: 'This removes your location, birth details, shraddha records and observances from this phone. It cannot be undone.',
                    action: 'Clear',
                    onAction: () async {
                      await c.wipeAll();
                    },
                  );
                },
              ),
            ],
          ),
        ),
        InfoNote(
          'Built by Sri Aravindan. Source code: github.com/vsriaravindan/dinam · AGPL-3.0-or-later. Ephemeris data and calculation tables derive from Swiss Ephemeris and PyJHora, both AGPL; the app source is public so the same terms can be honoured.',
          margin: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        ),
      ],
    );
  }
}
