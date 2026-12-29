import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data.dart';

/// The soft pebble shape that guides the breath. [turn] slowly rotates it so
/// it never looks frozen.
class Pebble extends StatelessWidget {
  const Pebble({
    super.key,
    required this.family,
    this.size = 220,
    this.turn = 0,
    this.rings = false,
    this.ring1 = 1,
    this.ring2 = 1,
  });

  final Family family;
  final double size;
  final double turn;
  final bool rings;
  final double ring1;
  final double ring2;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _PebblePainter(family, turn, rings, ring1, ring2),
    );
  }
}

class _PebblePainter extends CustomPainter {
  _PebblePainter(this.family, this.turn, this.rings, this.ring1, this.ring2);

  final Family family;
  final double turn;
  final bool rings;
  final double ring1;
  final double ring2;

  Path _blob(Offset c, double r, double phase) {
    const n = 72;
    final path = Path();
    for (var i = 0; i <= n; i++) {
      final a = i / n * 2 * math.pi;
      final k =
          1 +
          0.045 * math.sin(2 * a + phase) +
          0.03 * math.sin(3 * a - phase * 1.7 + 1.2);
      final p = c + Offset(math.cos(a), math.sin(a)) * (r * k);
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 * 0.9;

    if (rings) {
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      canvas.drawPath(
        _blob(c, r * 1.16 * ring1, turn + 0.6),
        ring..color = family.card.withValues(alpha: 0.28),
      );
      canvas.drawPath(
        _blob(c, r * 1.36 * ring2, turn + 1.4),
        ring..color = family.card.withValues(alpha: 0.14),
      );
    }

    final shape = _blob(c, r, turn);
    canvas.drawPath(
      shape.shift(Offset(0, r * 0.1)),
      Paint()
        ..color = family.deep.withValues(alpha: 0.35)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.22),
    );
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawPath(
      shape,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          radius: 1.05,
          colors: [family.high, family.card, family.mid],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );
    canvas.save();
    canvas.clipPath(shape);
    canvas.drawRect(
      rect.inflate(r * 0.1),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            family.deep.withValues(alpha: 0),
            family.deep.withValues(alpha: 0.28),
          ],
          stops: const [0.5, 1],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PebblePainter old) =>
      old.turn != turn ||
      old.family != family ||
      old.ring1 != ring1 ||
      old.ring2 != ring2 ||
      old.rings != rings;
}
