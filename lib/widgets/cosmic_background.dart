import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/cosmic_theme.dart';

/// Full-screen animated cosmic backdrop.
///
/// * [Brightness.dark] — a warm dusk-rose → maroon → black night sky with a
///   faint rotating zodiac wheel and twinkling gold stars.
/// * [Brightness.light] — a soft ivory → rose-cream → lavender dawn sky with
///   the same zodiac wheel and dust rendered as delicate antique-gold ink.
///
/// It also installs a [CosmicTheme] so descendant widgets (GlassCard,
/// ReportCard, ConstellationArt) adapt their surfaces automatically.
class CosmicBackground extends StatefulWidget {
  const CosmicBackground({
    super.key,
    this.child,
    this.starCount = 110,
    this.brightness = Brightness.light,
  });

  final Widget? child;
  final int starCount;
  final Brightness brightness;

  @override
  State<CosmicBackground> createState() => _CosmicBackgroundState();
}

class _CosmicBackgroundState extends State<CosmicBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    final rnd = math.Random(7);
    _stars = List.generate(widget.starCount, (_) {
      return _Star(
        offset: Offset(rnd.nextDouble(), rnd.nextDouble()),
        radius: rnd.nextDouble() * 1.4 + 0.4,
        phase: rnd.nextDouble() * math.pi * 2,
        speed: rnd.nextDouble() * 0.8 + 0.4,
        gold: rnd.nextDouble() > 0.45,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final light = widget.brightness == Brightness.light;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: light
              ? const [
                  Color(0xFFE9D6FB),
                  Color(0xFFD5AEF2),
                  Color(0xFFC088EC),
                  Color(0xFFD3ADF1),
                ]
              : const [
                  AppColors.duskRose,
                  AppColors.maroon,
                  AppColors.nearBlack,
                  AppColors.spaceBlack,
                ],
          stops: const [0.0, 0.28, 0.6, 1.0],
        ),
      ),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _CosmicPainter(_stars, _controller.value, light),
            child: child,
          );
        },
        child: CosmicTheme(
          brightness: widget.brightness,
          child: widget.child ?? const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _Star {
  _Star({
    required this.offset,
    required this.radius,
    required this.phase,
    required this.speed,
    required this.gold,
  });

  final Offset offset;
  final double radius;
  final double phase;
  final double speed;
  final bool gold;
}

class _CosmicPainter extends CustomPainter {
  _CosmicPainter(this.stars, this.t, this.light);

  final List<_Star> stars;
  final double t;
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    // Guard against the first layout pass where the surface can be 0×0 —
    // building gradient shaders from an empty rect throws on some backends.
    if (size.width <= 0 || size.height <= 0) return;

    final drift = math.sin(t * math.pi * 2) * 30;

    if (light) {
      _blob(canvas, Offset(size.width * 0.5, size.height * -0.05), size.width,
          AppColors.primaryDark.withValues(alpha: 0.32));
      _blob(canvas, Offset(size.width * 0.9 + drift, size.height * 0.3), 220,
          AppColors.primary.withValues(alpha: 0.30));
      _blob(canvas, Offset(size.width * 0.05 - drift, size.height * 0.72), 240,
          AppColors.primaryDeep.withValues(alpha: 0.24));
    } else {
      _blob(canvas, Offset(size.width * 0.5, size.height * -0.05), size.width,
          AppColors.duskRose.withValues(alpha: 0.35));
      _blob(canvas, Offset(size.width * 0.9 + drift, size.height * 0.32), 200,
          AppColors.magenta.withValues(alpha: 0.18));
      _blob(canvas, Offset(size.width * 0.05 - drift, size.height * 0.72), 220,
          AppColors.violet.withValues(alpha: 0.10));
    }

    // Faint rotating zodiac wheel behind the header.
    _zodiacWheel(canvas, Offset(size.width * 0.86, size.height * 0.12),
        size.width * 0.42, t * math.pi * 2);

    // Twinkling star dust.
    final starPaint = Paint();
    final maxAlpha = light ? 0.55 : 0.80;
    for (final s in stars) {
      final twinkle = (math.sin(t * math.pi * 2 * s.speed + s.phase) + 1) / 2;
      final base = light
          ? (s.gold ? const Color(0xFFF3E9FF) : Colors.white)
          : (s.gold ? AppColors.gold : Colors.white);
      starPaint.color =
          base.withValues(alpha: (light ? 0.14 : 0.20) + twinkle * maxAlpha * 0.6);
      canvas.drawCircle(
        Offset(s.offset.dx * size.width, s.offset.dy * size.height),
        s.radius * (0.7 + twinkle * 0.6),
        starPaint,
      );
    }
  }

  void _zodiacWheel(Canvas canvas, Offset c, double r, double angle) {
    final ink = light
        ? Colors.white.withValues(alpha: 0.22)
        : AppColors.gold.withValues(alpha: 0.12);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = ink;
    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(angle);
    for (final rr in [r, r * 0.82, r * 0.5]) {
      canvas.drawCircle(Offset.zero, rr, stroke);
    }
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      canvas.drawLine(
        Offset(math.cos(a) * r * 0.5, math.sin(a) * r * 0.5),
        Offset(math.cos(a) * r, math.sin(a) * r),
        stroke,
      );
      canvas.drawCircle(
        Offset(math.cos(a + math.pi / 12) * r * 0.91,
            math.sin(a + math.pi / 12) * r * 0.91),
        1.6,
        Paint()..color = ink.withValues(alpha: ink.a * 1.5),
      );
    }
    canvas.restore();
  }

  void _blob(Canvas canvas, Offset center, double radius, Color color) {
    final paint = Paint()
      ..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)])
          .createShader(Rect.fromCircle(center: center, radius: radius))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 40);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _CosmicPainter old) =>
      old.t != t || old.light != light;
}
