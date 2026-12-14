import 'package:flutter/material.dart';

class IllustratedCharacter extends StatelessWidget {
  final int characterId;
  final int level;
  final double size;

  const IllustratedCharacter({
    super.key,
    required this.characterId,
    this.level = 1,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IllustratedCharacterPainter(
          characterId: characterId.clamp(0, 3),
          level: level.clamp(1, 5),
        ),
      ),
    );
  }
}

class _IllustratedCharacterPainter extends CustomPainter {
  final int characterId;
  final int level;

  _IllustratedCharacterPainter({
    required this.characterId,
    required this.level,
  });

  Paint _radialPaint(Rect rect, Color highlight, Color mid, Color shadow) {
    return Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.45),
        radius: 0.95,
        colors: [highlight, mid, shadow],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
  }

  void _drawSpecularHighlight(Canvas canvas, double cx, double cy, double rx, double ry) {
    canvas.drawOval(
      Rect.fromCenter(center: Offset(cx, cy), width: rx, height: ry),
      Paint()..color = Colors.white.withValues(alpha: 0.32),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 3D soft ground shadow
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.92),
        width: w * 0.62,
        height: h * 0.12,
      ),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    switch (characterId) {
      case 0:
        _drawDino3D(canvas, w, h);
      case 1:
        _drawFox3D(canvas, w, h);
      case 2:
        _drawOwl3D(canvas, w, h);
      case 3:
      default:
        _drawCat3D(canvas, w, h);
    }

    if (level >= 3) {
      _drawCrown3D(canvas, w, h, isGold: level == 5);
    }
  }

  void _drawDino3D(Canvas canvas, double w, double h) {
    final bodyRect = Rect.fromLTWH(w * 0.25, h * 0.43, w * 0.48, h * 0.41);
    final headRect = Rect.fromLTWH(w * 0.24, h * 0.17, w * 0.54, h * 0.37);

    final bodyPaint = _radialPaint(
      bodyRect,
      const Color(0xFFFB923C),
      const Color(0xFFF97316),
      const Color(0xFFC2410C),
    );
    final headPaint = _radialPaint(
      headRect,
      const Color(0xFFFDBA74),
      const Color(0xFFF97316),
      const Color(0xFFC2410C),
    );
    final bellyPaint = _radialPaint(
      Rect.fromLTWH(w * 0.37, h * 0.51, w * 0.27, h * 0.29),
      const Color(0xFFFFF7ED),
      const Color(0xFFFED7AA),
      const Color(0xFFFDBA74),
    );
    final ridgePaint = Paint()..color = const Color(0xFF9A3412);

    // Tail
    final tail = Path()
      ..moveTo(w * 0.26, h * 0.72)
      ..quadraticBezierTo(w * 0.05, h * 0.70, w * 0.11, h * 0.55)
      ..quadraticBezierTo(w * 0.18, h * 0.61, w * 0.30, h * 0.64)
      ..close();
    canvas.drawPath(tail, bodyPaint);

    // Back spikes
    for (final yFactor in [0.46, 0.56, 0.66]) {
      final spike = Path()
        ..moveTo(w * 0.28, h * yFactor)
        ..lineTo(w * 0.19, h * (yFactor + 0.03))
        ..lineTo(w * 0.28, h * (yFactor + 0.06))
        ..close();
      canvas.drawPath(spike, ridgePaint);
    }

    // Feet
    for (final fx in [0.31, 0.53]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * fx, h * 0.79, w * 0.15, h * 0.11),
          Radius.circular(w * 0.06),
        ),
        bodyPaint,
      );
    }

    // Body + Belly
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.22)),
      bodyPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.38, h * 0.52, w * 0.26, h * 0.28),
      bellyPaint,
    );

    // Head
    canvas.drawRRect(
      RRect.fromRectAndRadius(headRect, Radius.circular(w * 0.18)),
      headPaint,
    );
    _drawSpecularHighlight(canvas, w * 0.39, h * 0.24, w * 0.16, h * 0.06);

    // 3D horns/spots
    final hornPaint = _radialPaint(
      Rect.fromLTWH(w * 0.28, h * 0.14, w * 0.44, h * 0.12),
      const Color(0xFFFDE047),
      const Color(0xFFEA580C),
      const Color(0xFF9A3412),
    );
    canvas.drawCircle(Offset(w * 0.34, h * 0.19), w * 0.058, hornPaint);
    canvas.drawCircle(Offset(w * 0.51, h * 0.16), w * 0.062, hornPaint);
    canvas.drawCircle(Offset(w * 0.68, h * 0.19), w * 0.058, hornPaint);

    _drawEyes3D(canvas, w * 0.43, w * 0.62, h * 0.33, w * 0.062);
    _drawSmile(canvas, w * 0.53, h * 0.42, w * 0.11);
  }

  void _drawFox3D(Canvas canvas, double w, double h) {
    final bodyRect = Rect.fromLTWH(w * 0.27, h * 0.45, w * 0.46, h * 0.39);
    final headRect = Rect.fromLTWH(w * 0.23, h * 0.19, w * 0.54, h * 0.35);

    final furPaint = _radialPaint(
      headRect,
      const Color(0xFFFB923C),
      const Color(0xFFEA580C),
      const Color(0xFF9A3412),
    );
    final creamPaint = _radialPaint(
      bodyRect,
      Colors.white,
      const Color(0xFFFFF7ED),
      const Color(0xFFFED7AA),
    );

    // Fluffy tail
    final tail = Path()
      ..moveTo(w * 0.26, h * 0.74)
      ..quadraticBezierTo(w * 0.03, h * 0.64, w * 0.13, h * 0.47)
      ..quadraticBezierTo(w * 0.24, h * 0.55, w * 0.30, h * 0.68)
      ..close();
    canvas.drawPath(tail, furPaint);

    // Body + Belly
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.21)),
      furPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.38, h * 0.53, w * 0.24, h * 0.26),
      creamPaint,
    );

    // Ears
    final leftEar = Path()
      ..moveTo(w * 0.26, h * 0.28)
      ..lineTo(w * 0.23, h * 0.09)
      ..lineTo(w * 0.42, h * 0.20)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.74, h * 0.28)
      ..lineTo(w * 0.77, h * 0.09)
      ..lineTo(w * 0.58, h * 0.20)
      ..close();
    canvas.drawPath(leftEar, furPaint);
    canvas.drawPath(rightEar, furPaint);

    // Head
    canvas.drawRRect(
      RRect.fromRectAndRadius(headRect, Radius.circular(w * 0.17)),
      furPaint,
    );
    _drawSpecularHighlight(canvas, w * 0.42, h * 0.25, w * 0.16, h * 0.06);

    canvas.drawOval(
      Rect.fromLTWH(w * 0.24, h * 0.36, w * 0.23, h * 0.15),
      creamPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.53, h * 0.36, w * 0.23, h * 0.15),
      creamPaint,
    );

    _drawEyes3D(canvas, w * 0.40, w * 0.60, h * 0.33, w * 0.056);
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.41),
      w * 0.038,
      Paint()..color = const Color(0xFF0F172A),
    );
  }

  void _drawOwl3D(Canvas canvas, double w, double h) {
    final bodyRect = Rect.fromLTWH(w * 0.22, h * 0.17, w * 0.56, h * 0.68);
    final mainPaint = _radialPaint(
      bodyRect,
      const Color(0xFF34D399),
      const Color(0xFF10B981),
      const Color(0xFF047857),
    );
    final darkPaint = Paint()..color = const Color(0xFF065F46);
    final bellyPaint = _radialPaint(
      Rect.fromLTWH(w * 0.32, h * 0.48, w * 0.36, h * 0.30),
      Colors.white,
      const Color(0xFFD1FAE5),
      const Color(0xFF6EE7B7),
    );

    // Tufts
    final leftTuft = Path()
      ..moveTo(w * 0.25, h * 0.26)
      ..lineTo(w * 0.19, h * 0.11)
      ..lineTo(w * 0.36, h * 0.20)
      ..close();
    final rightTuft = Path()
      ..moveTo(w * 0.75, h * 0.26)
      ..lineTo(w * 0.81, h * 0.11)
      ..lineTo(w * 0.64, h * 0.20)
      ..close();
    canvas.drawPath(leftTuft, darkPaint);
    canvas.drawPath(rightTuft, darkPaint);

    // Wings
    canvas.drawOval(
      Rect.fromLTWH(w * 0.16, h * 0.46, w * 0.15, h * 0.27),
      darkPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.69, h * 0.46, w * 0.15, h * 0.27),
      darkPaint,
    );

    // Body
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.27)),
      mainPaint,
    );
    _drawSpecularHighlight(canvas, w * 0.43, h * 0.23, w * 0.18, h * 0.06);

    // Belly
    canvas.drawOval(
      Rect.fromLTWH(w * 0.33, h * 0.50, w * 0.34, h * 0.28),
      bellyPaint,
    );

    // Eye patches + 3D eyes
    canvas.drawCircle(
      Offset(w * 0.39, h * 0.35),
      w * 0.115,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(w * 0.61, h * 0.35),
      w * 0.115,
      Paint()..color = Colors.white,
    );
    _drawEyes3D(canvas, w * 0.39, w * 0.61, h * 0.35, w * 0.058);

    final beak = Path()
      ..moveTo(w * 0.45, h * 0.40)
      ..lineTo(w * 0.55, h * 0.40)
      ..lineTo(w * 0.50, h * 0.48)
      ..close();
    canvas.drawPath(beak, Paint()..color = const Color(0xFFF59E0B));
  }

  void _drawCat3D(Canvas canvas, double w, double h) {
    final bodyRect = Rect.fromLTWH(w * 0.27, h * 0.45, w * 0.46, h * 0.39);
    final headRect = Rect.fromLTWH(w * 0.23, h * 0.19, w * 0.54, h * 0.35);

    final furPaint = _radialPaint(
      headRect,
      const Color(0xFF818CF8),
      const Color(0xFF6366F1),
      const Color(0xFF3730A3),
    );
    final softPaint = _radialPaint(
      bodyRect,
      Colors.white,
      const Color(0xFFE0E7FF),
      const Color(0xFFC7D2FE),
    );

    // Tail
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.28, h * 0.74)
        ..quadraticBezierTo(w * 0.07, h * 0.68, w * 0.14, h * 0.52),
      Paint()
        ..color = const Color(0xFF4338CA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.085
        ..strokeCap = StrokeCap.round,
    );

    // Body + Belly
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.21)),
      furPaint,
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.38, h * 0.54, w * 0.24, h * 0.24),
      softPaint,
    );

    // Ears
    final leftEar = Path()
      ..moveTo(w * 0.25, h * 0.28)
      ..lineTo(w * 0.24, h * 0.10)
      ..lineTo(w * 0.41, h * 0.20)
      ..close();
    final rightEar = Path()
      ..moveTo(w * 0.75, h * 0.28)
      ..lineTo(w * 0.76, h * 0.10)
      ..lineTo(w * 0.59, h * 0.20)
      ..close();
    canvas.drawPath(leftEar, furPaint);
    canvas.drawPath(rightEar, furPaint);

    // Head
    canvas.drawRRect(
      RRect.fromRectAndRadius(headRect, Radius.circular(w * 0.17)),
      furPaint,
    );
    _drawSpecularHighlight(canvas, w * 0.42, h * 0.25, w * 0.16, h * 0.06);

    // Rosy cheeks
    final cheekPaint = Paint()..color = const Color(0xFFFDA4AF);
    canvas.drawCircle(Offset(w * 0.31, h * 0.40), w * 0.048, cheekPaint);
    canvas.drawCircle(Offset(w * 0.69, h * 0.40), w * 0.048, cheekPaint);

    _drawEyes3D(canvas, w * 0.40, w * 0.60, h * 0.34, w * 0.056);
    _drawSmile(canvas, w * 0.50, h * 0.41, w * 0.10);
  }

  void _drawEyes3D(
    Canvas canvas,
    double leftX,
    double rightX,
    double y,
    double r,
  ) {
    final eyePaint = Paint()..color = const Color(0xFF0F172A);
    final shineBig = Paint()..color = Colors.white;
    final shineSmall = Paint()..color = Colors.white.withValues(alpha: 0.7);
    for (final x in [leftX, rightX]) {
      canvas.drawCircle(Offset(x, y), r, eyePaint);
      canvas.drawCircle(
        Offset(x - r * 0.32, y - r * 0.32),
        r * 0.36,
        shineBig,
      );
      canvas.drawCircle(
        Offset(x + r * 0.28, y + r * 0.28),
        r * 0.16,
        shineSmall,
      );
    }
  }

  void _drawSmile(Canvas canvas, double cx, double y, double width) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(cx - width / 2, y)
      ..quadraticBezierTo(cx, y + width * 0.55, cx + width / 2, y);
    canvas.drawPath(path, paint);
  }

  void _drawCrown3D(
    Canvas canvas,
    double w,
    double h, {
    required bool isGold,
  }) {
    final crownRect = Rect.fromLTWH(w * 0.34, h * 0.02, w * 0.32, h * 0.15);
    final crownPaint = _radialPaint(
      crownRect,
      isGold ? const Color(0xFFFEF08A) : const Color(0xFFC7D2FE),
      isGold ? const Color(0xFFF59E0B) : const Color(0xFF6366F1),
      isGold ? const Color(0xFFB45309) : const Color(0xFF3730A3),
    );
    final path = Path()
      ..moveTo(w * 0.35, h * 0.16)
      ..lineTo(w * 0.37, h * 0.04)
      ..lineTo(w * 0.45, h * 0.10)
      ..lineTo(w * 0.50, h * 0.02)
      ..lineTo(w * 0.55, h * 0.10)
      ..lineTo(w * 0.63, h * 0.04)
      ..lineTo(w * 0.65, h * 0.16)
      ..close();
    canvas.drawPath(path, crownPaint);
  }

  @override
  bool shouldRepaint(covariant _IllustratedCharacterPainter oldDelegate) {
    return oldDelegate.characterId != characterId || oldDelegate.level != level;
  }
}
