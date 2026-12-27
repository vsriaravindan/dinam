import 'package:material_ui/material_ui.dart';

/// Naal's mark: a cream crescent cradling a golden sun, with a four-point
/// kolam star. Drawn from the same 1024-unit geometry as `design/logo.svg`
/// and the Android adaptive icon vectors.
class NaalMark extends StatelessWidget {
  const NaalMark({super.key, this.size = 96, this.dim = false});

  final double size;
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _NaalMarkPainter(dim: dim)),
    );
  }
}

class _NaalMarkPainter extends CustomPainter {
  _NaalMarkPainter({required this.dim});
  final bool dim;

  static final Path _crescent = Path()
    ..moveTo(373.0, 254.1)
    ..arcToPoint(const Offset(810.2, 552.7), radius: const Radius.circular(300), largeArc: true, clockwise: false)
    ..arcToPoint(const Offset(373.0, 254.1), radius: const Radius.circular(268), largeArc: true, clockwise: true)
    ..close();

  static final Path _star = Path()
    ..moveTo(752, 226)
    ..cubicTo(757, 252, 764, 259, 788, 262)
    ..cubicTo(764, 265, 757, 272, 752, 298)
    ..cubicTo(747, 272, 740, 265, 716, 262)
    ..cubicTo(740, 259, 747, 252, 752, 226)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 1024.0;
    canvas.save();
    canvas.scale(s, s);
    final a = dim ? 0.55 : 1.0;

    // Crescent moon.
    final moonRect = const Rect.fromLTWH(150, 120, 720, 760);
    canvas.drawPath(
      _crescent,
      Paint()
        ..shader = LinearGradient(
          begin: const Alignment(-0.35, -0.85),
          end: const Alignment(0.55, 0.9),
          colors: [
            const Color(0xFFFFF9EA).withValues(alpha: a),
            const Color(0xFFF7E8C8).withValues(alpha: a),
            const Color(0xFFE8CF9E).withValues(alpha: a),
          ],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(moonRect),
    );

    // Sun glow, then sun disc.
    final sunCenter = const Offset(500, 556);
    final glowRect = Rect.fromCircle(center: sunCenter, radius: 178);
    canvas.drawCircle(
      sunCenter,
      178,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFF6A93C).withValues(alpha: 0.42 * a),
            const Color(0xFFF6A93C).withValues(alpha: 0.12 * a),
            const Color(0xFFF6A93C).withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.6, 1.0],
        ).createShader(glowRect),
    );
    final sunRect = Rect.fromCircle(center: sunCenter, radius: 110);
    canvas.drawCircle(
      sunCenter,
      110,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.26, -0.24),
          radius: 0.95,
          colors: [
            const Color(0xFFFFF4D2).withValues(alpha: a),
            const Color(0xFFFFCB66).withValues(alpha: a),
            const Color(0xFFE58A2C).withValues(alpha: a),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(sunRect),
    );

    // Four-point kolam star and a quiet dot.
    canvas.drawPath(_star, Paint()..color = const Color(0xFFF0A63E).withValues(alpha: a));
    canvas.drawCircle(const Offset(286, 262), 11, Paint()..color = const Color(0xFFFBF3E3).withValues(alpha: 0.85 * a));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NaalMarkPainter old) => old.dim != dim;
}
