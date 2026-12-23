import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Adds rich, progressive environmental details on top of a career's cohesive
/// illustrated map so Level 1 -> Level 5 never feel like a repeated loop:
/// - Level 1: Morning dew, airy sunlit clouds & floating leaves/petals
/// - Level 2: Bright midday sunbeam shafts & drifting clouds
/// - Level 3: Golden-hour diagonal rays & warm floating pollen motes
/// - Level 4: Dusk glow & drifting warm fireflies/lantern sparks
/// - Level 5: Starlight twilight sparkles, soft radiant peak halo & confetti stars
class LevelAtmosphereOverlay extends StatelessWidget {
  final int levelIndex; // 0..4
  final Color accentColor;
  final int seed;

  const LevelAtmosphereOverlay({
    super.key,
    required this.levelIndex,
    required this.accentColor,
    required this.seed,
  });

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _AtmospherePainter(
            levelIndex: levelIndex,
            accentColor: accentColor,
            seed: seed,
          ),
        ),
      ),
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  final int levelIndex;
  final Color accentColor;
  final int seed;

  _AtmospherePainter({
    required this.levelIndex,
    required this.accentColor,
    required this.seed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rng = math.Random(seed * 73 + levelIndex * 31);

    switch (levelIndex) {
      case 0:
        // Level 1: Fresh Morning Mist + Soft Sunlit Clouds + Floating Petals
        _drawMistBands(canvas, w, h, Colors.white.withValues(alpha: 0.24));
        _drawSoftClouds(canvas, w, h, rng, count: 4, alpha: 0.42);
        _drawFloatingLeaves(canvas, w, h, rng, count: 14, color: const Color(0xFFFFF8DC));
        break;
      case 1:
        // Level 2: Crisp Midday Diagonal Sunbeams + High Clouds
        _drawSunbeams(canvas, w, h, Colors.white.withValues(alpha: 0.16));
        _drawSoftClouds(canvas, w, h, rng, count: 3, alpha: 0.34);
        _drawSparkles(canvas, w, h, rng, count: 12, color: Colors.white);
        break;
      case 2:
        // Level 3: Golden Hour Warm Rays + Floating Amber Pollen
        _drawSunbeams(canvas, w, h, const Color(0xFFFDE68A).withValues(alpha: 0.22));
        _drawFloatingOrbs(canvas, w, h, rng, count: 22, color: const Color(0xFFFFF59D));
        break;
      case 3:
        // Level 4: Dreamy Dusk Clouds + Glowing Fireflies / Lantern Sparks
        _drawSoftClouds(canvas, w, h, rng, count: 4, alpha: 0.22, tint: const Color(0xFFFBCFE8));
        _drawFireflies(canvas, w, h, rng, count: 24);
        break;
      default:
        // Level 5: Radiant Summit Halo + Twinkling Starlight & Sparkle Shower
        canvas.drawCircle(
          Offset(w * 0.5, h * 0.14),
          w * 0.52,
          Paint()
            ..shader = RadialGradient(
              colors: [
                const Color(0xFFFFF59D).withValues(alpha: 0.30),
                accentColor.withValues(alpha: 0.14),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(w * 0.5, h * 0.14), radius: w * 0.52),
            ),
        );
        _drawFireflies(canvas, w, h, rng, count: 20);
        _drawSparkles(canvas, w, h, rng, count: 30, color: const Color(0xFFFFF59D));
        break;
    }
  }

  void _drawMistBands(Canvas canvas, double w, double h, Color color) {
    final rect = Rect.fromLTWH(0, h * 0.65, w, h * 0.35);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.transparent, color],
        ).createShader(rect),
    );
  }

  void _drawSunbeams(Canvas canvas, double w, double h, Color color) {
    final p = Paint()..color = color;
    for (var i = 0; i < 3; i++) {
      final startX = -w * 0.1 + i * w * 0.36;
      final path = Path()
        ..moveTo(startX, 0)
        ..lineTo(startX + w * 0.16, 0)
        ..lineTo(startX + w * 0.54, h)
        ..lineTo(startX + w * 0.34, h)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  void _drawSoftClouds(
    Canvas canvas,
    double w,
    double h,
    math.Random rng, {
    required int count,
    required double alpha,
    Color tint = Colors.white,
  }) {
    final p = Paint()
      ..color = tint.withValues(alpha: alpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    for (var i = 0; i < count; i++) {
      final onLeft = i.isEven;
      final cx = onLeft ? w * (0.08 + rng.nextDouble() * 0.16) : w * (0.76 + rng.nextDouble() * 0.16);
      final cy = h * (0.14 + i * (0.72 / count));
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, cy), width: 118, height: 42), p);
      canvas.drawOval(Rect.fromCenter(center: Offset(cx + 22, cy - 12), width: 64, height: 32), p);
    }
  }

  void _drawFloatingLeaves(
    Canvas canvas,
    double w,
    double h,
    math.Random rng, {
    required int count,
    required Color color,
  }) {
    final p = Paint()..color = color.withValues(alpha: 0.80);
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * w;
      final y = rng.nextDouble() * h;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rng.nextDouble() * math.pi);
      canvas.drawOval(const Rect.fromLTWH(-4, -2, 8, 4), p);
      canvas.restore();
    }
  }

  void _drawFloatingOrbs(
    Canvas canvas,
    double w,
    double h,
    math.Random rng, {
    required int count,
    required Color color,
  }) {
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * w;
      final y = rng.nextDouble() * h;
      final r = 1.8 + rng.nextDouble() * 3.2;
      canvas.drawCircle(Offset(x, y), r * 2.2, Paint()..color = color.withValues(alpha: 0.22));
      canvas.drawCircle(Offset(x, y), r, Paint()..color = color.withValues(alpha: 0.78));
    }
  }

  void _drawFireflies(Canvas canvas, double w, double h, math.Random rng, {required int count}) {
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * w;
      final y = rng.nextDouble() * h;
      final r = 2.0 + rng.nextDouble() * 2.8;
      canvas.drawCircle(
        Offset(x, y),
        r * 3.4,
        Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.26),
      );
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: 0.92),
      );
    }
  }

  void _drawSparkles(
    Canvas canvas,
    double w,
    double h,
    math.Random rng, {
    required int count,
    required Color color,
  }) {
    final p = Paint()
      ..color = color.withValues(alpha: 0.88)
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * w;
      final y = rng.nextDouble() * h;
      final s = 4.0 + rng.nextDouble() * 5.0;
      canvas.drawLine(Offset(x - s, y), Offset(x + s, y), p);
      canvas.drawLine(Offset(x, y - s), Offset(x, y + s), p);
    }
  }

  @override
  bool shouldRepaint(covariant _AtmospherePainter oldDelegate) {
    return oldDelegate.levelIndex != levelIndex || oldDelegate.seed != seed;
  }
}
