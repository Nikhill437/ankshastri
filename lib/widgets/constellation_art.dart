import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/cosmic_theme.dart';

class ConstellationArt extends StatelessWidget {
  const ConstellationArt({
    super.key,
    this.size = 120,
    this.seed = 3,
    this.color,
    this.opacity = 0.9,
  });

  final double size;
  final int seed;

  final Color? color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final base = color ?? CosmicTheme.of(context).lineArt;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ConstellationPainter(seed, base.withValues(alpha: opacity)),
      ),
    );
  }
}

class _ConstellationPainter extends CustomPainter {
  _ConstellationPainter(this.seed, this.color);

  final int seed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final rnd = math.Random(seed);
    final points = List.generate(7, (_) {
      return Offset(
        rnd.nextDouble() * size.width * 0.9 + size.width * 0.05,
        rnd.nextDouble() * size.height * 0.9 + size.height * 0.05,
      );
    });

    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = color.withValues(alpha: color.a * 0.55);
    for (int i = 0; i < points.length - 1; i++) {
      canvas.drawLine(points[i], points[i + 1], line);
    }
    canvas.drawLine(points[1], points[4], line);

    final dot = Paint()..color = color;
    final glow = Paint()
      ..color = color.withValues(alpha: color.a * 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    for (final p in points) {
      canvas.drawCircle(p, 3.2, glow);
      canvas.drawCircle(p, 1.7, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _ConstellationPainter old) => false;
}
