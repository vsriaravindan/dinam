import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'glyphs.dart';
import 'palette.dart';

/// The in-app splash: crescent mark, bindu, arc, wordmark and credit.
class SplashOverlay extends StatefulWidget {
  const SplashOverlay({super.key, required this.palette, required this.onDone});
  final Palette palette;
  final VoidCallback onDone;

  @override
  State<SplashOverlay> createState() => _SplashOverlayState();
}

class _SplashOverlayState extends State<SplashOverlay> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1140));
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  void _start() {
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = 1.0;
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) _finish();
      });
      return;
    }
    _c.forward(from: 0).whenComplete(() {
      if (mounted) _finish();
    });
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    const bg = Color(0xFF10152B);
    return Positioned.fill(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value * 1140.0; // ms
          final bindu = _seg(t, 60, 320, const Cubic(0.22, 1.0, 0.36, 1.0));
          final arc = _seg(t, 120, 320, const Cubic(0.4, 0.0, 0.2, 1.0));
          final wordAlpha = _seg(t, 280, 200, const Cubic(0.0, 0.0, 0.2, 1.0));
          final wordSlide = _seg(t, 280, 240, const Cubic(0.22, 1.0, 0.36, 1.0));
          final creditAlpha = _seg(t, 440, 240, const Cubic(0.0, 0.0, 0.2, 1.0));
          final creditLs = _seg(t, 440, 360, const Cubic(0.22, 1.0, 0.36, 1.0));
          final fade = _seg(t, 900, 220, const Cubic(0.4, 0.0, 1.0, 1.0));
          return Opacity(
            opacity: 1.0 - fade,
            child: Container(
              color: bg,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final w = constraints.maxWidth;
                  final h = constraints.maxHeight;
                  final markSize = 172.8;
                  final cx = w / 2;
                  final cy = h / 2;
                  return Stack(
                    children: [
                      Positioned(
                        left: cx - markSize / 2,
                        top: cy - markSize / 2,
                        width: markSize,
                        height: markSize,
                        child: CustomPaint(
                          painter: _MarkPainter(
                            dark: true,
                            ink: p.onNight,
                            gold: p.saffron,
                            goldDeep: p.gold,
                            binduScale: bindu,
                            arcFraction: arc,
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: cy + 92,
                        child: Opacity(
                          opacity: wordAlpha,
                          child: Transform.translate(
                            offset: Offset(0, 6 * (1 - wordSlide)),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Dinam',
                                  textAlign: TextAlign.center,
                                  style: displayStyle(50, color: p.onNight, height: 1.0),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'தினம் · 2.0',
                                  textAlign: TextAlign.center,
                                  style: tamilStyle(14, color: p.saffron, weight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 44,
                        child: Opacity(
                          opacity: creditAlpha,
                          child: Text(
                            'ORIGINAL DINAM BY VISAKAN · REBUILT OFFLINE',
                            textAlign: TextAlign.center,
                            style: sansStyle(
                              10,
                              weight: FontWeight.w600,
                              em: 0.16 - 0.06 * creditLs,
                              color: p.nightSoft,
                              height: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  /// 0..1 progress of a segment starting at [delayMs] with [durMs].
  static double _seg(double t, double delayMs, double durMs, Curve curve) {
    final x = ((t - delayMs) / durMs).clamp(0.0, 1.0);
    return curve.transform(x);
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({
    required this.dark,
    required this.ink,
    required this.gold,
    required this.goldDeep,
    required this.binduScale,
    required this.arcFraction,
  });

  final bool dark;
  final Color ink;
  final Color gold;
  final Color goldDeep;
  final double binduScale;
  final double arcFraction;

  static final Path _crescent = parseSvgPath(
    'M69.4 30.54 C66.14 28.37 62.32 27.2 58.4 27.2 C47.47 27.2 38.6 36.07 38.6 47 C38.6 57.93 47.47 66.8 58.4 66.8 C62.32 66.8 66.14 65.63 69.4 63.46 C59.87 64.09 51.8 56.55 51.8 47 C51.8 37.45 59.87 29.91 69.4 30.54 Z',
  );

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 108.0;
    canvas.save();
    canvas.scale(s, s);
    final fill = Paint()..style = PaintingStyle.fill;
    fill.color = dark ? gold : ink;
    canvas.drawPath(_crescent, fill);
    fill.color = dark ? const Color(0xFFF3F1EA) : gold;
    canvas.drawCircle(const Offset(65, 47), binduScale * 4.2, fill);
    if (arcFraction > 0.01) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..color = dark ? gold : goldDeep;
      const box = Rect.fromLTRB(-6.0, -37.8, 114.0, 82.2);
      final start = 71.5 * math.pi / 180;
      final sweep = arcFraction * 37.0 * math.pi / 180;
      canvas.drawArc(box, start, sweep, false, ring);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.binduScale != binduScale ||
      old.arcFraction != arcFraction ||
      old.dark != dark ||
      old.ink != ink ||
      old.gold != gold;
}
