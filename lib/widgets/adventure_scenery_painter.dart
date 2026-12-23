import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../models/user_profile.dart';

/// Paints a single seamless vertical level band in the exact clean, crisp,
/// joyful 2D flat-vector storybook style of the Questify loading screen
/// (smooth rounded hills, layered silhouettes, grass tufts, twinkling stars,
/// soft white halos, cozy castles, and theme-matched props).
///
/// Each career has 1 cohesive world theme, and each Level (0..4) renders a
/// distinctly different landscape so scrolling upward feels like a true adventure.
class AdventureSceneryPainter extends CustomPainter {
  final CareerProfession profession;
  final int levelIndex; // 0 (bottom Level 1) .. 4 (top Level 5)
  final Color topBgColor;
  final Color bottomBgColor;
  final Color hillLight;
  final Color hillMid;
  final Color hillDark;
  final Color accentPrimary;
  final Color accentSecondary;
  final Color waterColor;

  const AdventureSceneryPainter({
    required this.profession,
    required this.levelIndex,
    required this.topBgColor,
    required this.bottomBgColor,
    required this.hillLight,
    required this.hillMid,
    required this.hillDark,
    required this.accentPrimary,
    required this.accentSecondary,
    required this.waterColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rng = math.Random((profession.index + 1) * 1009 + levelIndex * 97);

    // 1. Smooth base gradient (seamless vertical flow)
    final bgRect = Rect.fromLTWH(0, 0, w, h);
    canvas.drawRect(
      bgRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [topBgColor, bottomBgColor],
        ).createShader(bgRect),
    );

    // 2. Soft concentric white glow halos (signature loading-screen motif)
    final haloPaint = Paint()..color = Colors.white.withValues(alpha: 0.14);
    final haloInner = Paint()..color = Colors.white.withValues(alpha: 0.10);
    final haloCenter = Offset(
      levelIndex.isEven ? w * 0.24 : w * 0.78,
      h * (0.28 + (levelIndex % 3) * 0.16),
    );
    canvas.drawCircle(haloCenter, w * 0.36, haloPaint);
    canvas.drawCircle(haloCenter, w * 0.24, haloInner);

    // 3. Layered smooth rolling hills matching splash/meadow.png stripes & tufts
    _drawLayeredHills(canvas, w, h);

    // 4. Distinct scenery per Level (0..4) while keeping the career's world theme!
    switch (levelIndex) {
      case 0:
        _drawLevel1Scenery(canvas, w, h, rng);
        break;
      case 1:
        _drawLevel2Scenery(canvas, w, h, rng);
        break;
      case 2:
        _drawLevel3Scenery(canvas, w, h, rng);
        break;
      case 3:
        _drawLevel4Scenery(canvas, w, h, rng);
        break;
      default:
        _drawLevel5Scenery(canvas, w, h, rng);
        break;
    }

    // 5. Crisp little grass tufts / sparkle dots across side margins
    _drawSideTuftsAndSparkles(canvas, w, h, rng);
  }

  void _drawLayeredHills(Canvas canvas, double w, double h) {
    final lightPaint = Paint()..color = hillLight;
    final midPaint = Paint()..color = hillMid;
    final darkPaint = Paint()..color = hillDark;

    // Alternating organic left/right curved hill mounds so the band feels lush
    final mounds = [
      (cx: -0.06, cy: 0.16, rx: 0.48, ry: 0.22, p: midPaint),
      (cx: 1.06, cy: 0.28, rx: 0.50, ry: 0.25, p: lightPaint),
      (cx: -0.08, cy: 0.52, rx: 0.52, ry: 0.24, p: darkPaint),
      (cx: 1.05, cy: 0.66, rx: 0.48, ry: 0.22, p: midPaint),
      (cx: -0.05, cy: 0.86, rx: 0.46, ry: 0.20, p: lightPaint),
      (cx: 1.04, cy: 0.90, rx: 0.46, ry: 0.18, p: darkPaint),
    ];

    for (final m in mounds) {
      final shift = (levelIndex.isOdd ? (1.0 - m.cx) : m.cx) * w;
      final rect = Rect.fromCenter(
        center: Offset(shift, m.cy * h),
        width: m.rx * w * 1.45,
        height: m.ry * h * 1.25,
      );
      canvas.drawOval(rect, m.p);

      // Clean thin top highlight arc (exact splash meadow.png feel!)
      canvas.drawArc(
        rect,
        math.pi * 1.12,
        math.pi * 0.76,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.20)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  /// LEVEL 1 — Opening Meadow / Shore / Garden: welcoming props & clouds
  void _drawLevel1Scenery(Canvas canvas, double w, double h, math.Random rng) {
    _drawFluffyCloud(canvas, Offset(w * 0.18, h * 0.12), w * 0.18);
    _drawFluffyCloud(canvas, Offset(w * 0.84, h * 0.44), w * 0.15);

    if (profession == CareerProfession.cybersecurity) {
      _drawWaterRibbon(canvas, w, h, yFrac: 0.60, flip: false);
      _drawPalmTree(canvas, Offset(w * 0.14, h * 0.34), 38);
      _drawPalmTree(canvas, Offset(w * 0.88, h * 0.74), 42);
      _drawUmbrella(canvas, Offset(w * 0.84, h * 0.24), accentPrimary);
      _drawSailboat(canvas, Offset(w * 0.24, h * 0.62));
    } else if (profession == CareerProfession.programmer) {
      _drawWaterRibbon(canvas, w, h, yFrac: 0.42, flip: true);
      _drawCottage(canvas, Offset(w * 0.15, h * 0.66), 44);
      _drawRoundTree(canvas, Offset(w * 0.86, h * 0.28), 32);
      _drawRoundTree(canvas, Offset(w * 0.84, h * 0.76), 28);
      _drawBalloon(canvas, Offset(w * 0.18, h * 0.20), accentPrimary);
    } else if (profession == CareerProfession.dataAnalyst) {
      _drawRoundedBush(canvas, Offset(w * 0.14, h * 0.36), 34, accentSecondary);
      _drawRoundedBush(canvas, Offset(w * 0.86, h * 0.62), 36, accentPrimary);
      _drawLantern(canvas, Offset(w * 0.18, h * 0.72));
      _drawLantern(canvas, Offset(w * 0.82, h * 0.26));
      _drawStarCluster(canvas, w, h, rng, count: 14);
    } else if (profession == CareerProfession.uiux) {
      _drawSakuraTree(canvas, Offset(w * 0.15, h * 0.30), 38);
      _drawSakuraTree(canvas, Offset(w * 0.86, h * 0.68), 40);
      _drawFloatingPetals(canvas, w, h, rng, count: 14);
    } else {
      // Game Dev — closest sibling to the Questify loading screen!
      _drawRoundedBush(canvas, Offset(w * 0.12, h * 0.28), 36, hillDark);
      _drawRoundedBush(canvas, Offset(w * 0.88, h * 0.72), 38, hillDark);
      _drawSignpost(canvas, Offset(w * 0.82, h * 0.32));
      _drawRoundTree(canvas, Offset(w * 0.15, h * 0.68), 34);
    }
  }

  /// LEVEL 2 — Grove / Windmill / Docks / Cottages
  void _drawLevel2Scenery(Canvas canvas, double w, double h, math.Random rng) {
    _drawFluffyCloud(canvas, Offset(w * 0.80, h * 0.14), w * 0.17);

    if (profession == CareerProfession.programmer) {
      _drawWindmill(canvas, Offset(w * 0.17, h * 0.26), 54);
      _drawWindmill(canvas, Offset(w * 0.84, h * 0.68), 48);
      _drawCottage(canvas, Offset(w * 0.82, h * 0.30), 40);
      _drawBalloon(canvas, Offset(w * 0.20, h * 0.78), accentSecondary);
    } else if (profession == CareerProfession.cybersecurity) {
      _drawWaterRibbon(canvas, w, h, yFrac: 0.32, flip: true);
      _drawWoodenPier(canvas, Offset(w * 0.18, h * 0.36));
      _drawSailboat(canvas, Offset(w * 0.76, h * 0.30));
      _drawPalmTree(canvas, Offset(w * 0.86, h * 0.72), 40);
      _drawCottage(canvas, Offset(w * 0.16, h * 0.74), 40);
    } else if (profession == CareerProfession.dataAnalyst) {
      _drawObservatoryDome(canvas, Offset(w * 0.17, h * 0.32), 46);
      _drawObservatoryDome(canvas, Offset(w * 0.83, h * 0.72), 42);
      _drawStarCluster(canvas, w, h, rng, count: 18);
      _drawLantern(canvas, Offset(w * 0.82, h * 0.28));
    } else if (profession == CareerProfession.uiux) {
      _drawCottage(canvas, Offset(w * 0.16, h * 0.30), 44);
      _drawCottage(canvas, Offset(w * 0.84, h * 0.66), 42);
      _drawSakuraTree(canvas, Offset(w * 0.86, h * 0.24), 34);
      _drawFloatingPetals(canvas, w, h, rng, count: 16);
    } else {
      // Game Dev — Lantern Forest
      for (final pos in [
        Offset(w * 0.12, h * 0.18),
        Offset(w * 0.86, h * 0.26),
        Offset(w * 0.14, h * 0.48),
        Offset(w * 0.88, h * 0.56),
        Offset(w * 0.14, h * 0.78),
        Offset(w * 0.85, h * 0.84),
      ]) {
        _drawPineTree(canvas, pos, 40);
      }
      _drawLantern(canvas, Offset(w * 0.26, h * 0.36));
      _drawLantern(canvas, Offset(w * 0.74, h * 0.68));
    }
  }

  /// LEVEL 3 — Bridges / Rivers / Floating Terraces
  void _drawLevel3Scenery(Canvas canvas, double w, double h, math.Random rng) {
    _drawWaterRibbon(canvas, w, h, yFrac: 0.28, flip: false);
    _drawWaterRibbon(canvas, w, h, yFrac: 0.70, flip: true);
    _drawArchBridge(canvas, Offset(w * 0.28, h * 0.28));
    _drawArchBridge(canvas, Offset(w * 0.72, h * 0.70));

    if (profession == CareerProfession.programmer) {
      _drawBalloon(canvas, Offset(w * 0.82, h * 0.16), accentPrimary);
      _drawBalloon(canvas, Offset(w * 0.16, h * 0.54), accentSecondary);
      _drawFluffyCloud(canvas, Offset(w * 0.50, h * 0.48), w * 0.16);
    } else if (profession == CareerProfession.cybersecurity) {
      _drawSailboat(canvas, Offset(w * 0.72, h * 0.27));
      _drawPalmTree(canvas, Offset(w * 0.14, h * 0.52), 40);
      _drawUmbrella(canvas, Offset(w * 0.86, h * 0.52), accentSecondary);
    } else if (profession == CareerProfession.dataAnalyst) {
      _drawObservatoryDome(canvas, Offset(w * 0.84, h * 0.46), 44);
      _drawStarCluster(canvas, w, h, rng, count: 22);
      _drawConstellation(canvas, w, h);
    } else if (profession == CareerProfession.uiux) {
      _drawSakuraTree(canvas, Offset(w * 0.14, h * 0.48), 38);
      _drawSakuraTree(canvas, Offset(w * 0.86, h * 0.50), 36);
      _drawFloatingPetals(canvas, w, h, rng, count: 18);
    } else {
      _drawPineTree(canvas, Offset(w * 0.14, h * 0.52), 38);
      _drawRoundTree(canvas, Offset(w * 0.86, h * 0.48), 32);
      _drawLantern(canvas, Offset(w * 0.22, h * 0.84));
      _drawLantern(canvas, Offset(w * 0.78, h * 0.16));
    }
  }

  /// LEVEL 4 — High Altitudes: Twilight / Crystals / Lighthouse / Rainbow
  void _drawLevel4Scenery(Canvas canvas, double w, double h, math.Random rng) {
    _drawStarCluster(canvas, w, h, rng, count: 24);
    _drawFluffyCloud(canvas, Offset(w * 0.16, h * 0.18), w * 0.20);
    _drawFluffyCloud(canvas, Offset(w * 0.86, h * 0.62), w * 0.19);

    if (profession == CareerProfession.cybersecurity) {
      _drawLighthouse(canvas, Offset(w * 0.16, h * 0.34), 66);
      _drawWaterRibbon(canvas, w, h, yFrac: 0.78, flip: false);
      _drawSailboat(canvas, Offset(w * 0.78, h * 0.77));
    } else if (profession == CareerProfession.programmer) {
      _drawTowerSpire(canvas, Offset(w * 0.16, h * 0.32), 66);
      _drawTowerSpire(canvas, Offset(w * 0.84, h * 0.58), 60);
      _drawBalloon(canvas, Offset(w * 0.82, h * 0.20), accentSecondary);
    } else if (profession == CareerProfession.dataAnalyst) {
      _drawConstellation(canvas, w, h);
      _drawObservatoryDome(canvas, Offset(w * 0.18, h * 0.48), 48);
      _drawGemCrystal(canvas, Offset(w * 0.86, h * 0.34), 24, accentPrimary);
      _drawGemCrystal(canvas, Offset(w * 0.84, h * 0.82), 20, accentSecondary);
    } else if (profession == CareerProfession.uiux) {
      _drawPastelRainbow(canvas, Offset(w * 0.50, h * 0.38), w * 0.48);
      _drawSakuraTree(canvas, Offset(w * 0.15, h * 0.72), 38);
      _drawSakuraTree(canvas, Offset(w * 0.85, h * 0.78), 34);
      _drawFloatingPetals(canvas, w, h, rng, count: 16);
    } else {
      _drawGemCrystal(canvas, Offset(w * 0.15, h * 0.34), 28, const Color(0xFF04D6D3));
      _drawGemCrystal(canvas, Offset(w * 0.86, h * 0.42), 26, const Color(0xFF9F7AEA));
      _drawGemCrystal(canvas, Offset(w * 0.18, h * 0.76), 24, const Color(0xFF67E8F9));
      _drawPineTree(canvas, Offset(w * 0.84, h * 0.82), 42);
    }
  }

  /// LEVEL 5 — Grand Finale Castle Peak matching splash/castle.png!
  void _drawLevel5Scenery(Canvas canvas, double w, double h, math.Random rng) {
    _drawStarCluster(canvas, w, h, rng, count: 32);
    _drawFluffyCloud(canvas, Offset(w * 0.16, h * 0.24), w * 0.24);
    _drawFluffyCloud(canvas, Offset(w * 0.86, h * 0.20), w * 0.22);
    _drawFluffyCloud(canvas, Offset(w * 0.20, h * 0.68), w * 0.20);
    _drawFluffyCloud(canvas, Offset(w * 0.84, h * 0.78), w * 0.18);

    // Big iconic flat-vector castle silhouette on the upper peak
    _drawCastleSilhouette(canvas, Offset(w * 0.50, h * 0.16), w * 0.72);

    // Side celebration towers / trees
    _drawTowerSpire(canvas, Offset(w * 0.14, h * 0.44), 56);
    _drawTowerSpire(canvas, Offset(w * 0.86, h * 0.50), 54);
    _drawGemCrystal(canvas, Offset(w * 0.15, h * 0.82), 24, accentSecondary);
    _drawGemCrystal(canvas, Offset(w * 0.85, h * 0.84), 24, accentPrimary);
  }

  // ===================== CLEAN VECTOR PROP HELPERS =====================

  void _drawFluffyCloud(Canvas canvas, Offset center, double width) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.78);
    final shadow = Paint()..color = const Color(0xFF93C5FD).withValues(alpha: 0.22);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, width * 0.14),
        width: width * 1.1,
        height: width * 0.42,
      ),
      shadow,
    );
    canvas.drawCircle(center.translate(-width * 0.26, 2), width * 0.22, p);
    canvas.drawCircle(center.translate(width * 0.26, 4), width * 0.20, p);
    canvas.drawCircle(center.translate(0, -width * 0.10), width * 0.28, p);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, width * 0.08),
          width: width * 0.85,
          height: width * 0.30,
        ),
        Radius.circular(width * 0.2),
      ),
      p,
    );
  }

  void _drawWaterRibbon(
    Canvas canvas,
    double w,
    double h, {
    required double yFrac,
    required bool flip,
  }) {
    final y = h * yFrac;
    final path = Path()..moveTo(-20, flip ? y - 28 : y + 28);
    path.cubicTo(
      w * 0.30,
      flip ? y + 36 : y - 36,
      w * 0.70,
      flip ? y - 36 : y + 36,
      w + 20,
      flip ? y + 22 : y - 22,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 34
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = waterColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 24
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawArchBridge(Canvas canvas, Offset center) {
    final wood = Paint()..color = const Color(0xFFB7794B);
    final trim = Paint()..color = const Color(0xFFF3D5B5);
    final r = Rect.fromCenter(center: center, width: 52, height: 22);
    canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(8)), wood);
    canvas.drawRRect(
      RRect.fromRectAndRadius(r.deflate(3), const Radius.circular(6)),
      trim,
    );
  }

  void _drawWoodenPier(Canvas canvas, Offset pos) {
    final wood = Paint()..color = const Color(0xFFA46B3E);
    for (var i = 0; i < 4; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(pos.dx - 18 + i * 10, pos.dy - 14, 8, 28),
          const Radius.circular(2),
        ),
        wood,
      );
    }
  }

  void _drawRoundTree(Canvas canvas, Offset base, double size) {
    canvas.drawOval(
      Rect.fromCenter(center: base.translate(0, 6), width: size * 0.9, height: 10),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: base.translate(0, -size * 0.25), width: size * 0.22, height: size * 0.6),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF8B5E3C),
    );
    canvas.drawCircle(base.translate(0, -size * 0.72), size * 0.56, Paint()..color = hillDark);
    canvas.drawCircle(base.translate(-size * 0.08, -size * 0.80), size * 0.44, Paint()..color = hillLight);
  }

  void _drawSakuraTree(Canvas canvas, Offset base, double size) {
    canvas.drawOval(
      Rect.fromCenter(center: base.translate(0, 6), width: size * 0.95, height: 10),
      Paint()..color = const Color(0xFF9D174D).withValues(alpha: 0.14),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: base.translate(0, -size * 0.22), width: size * 0.20, height: size * 0.55),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF7C4A3A),
    );
    canvas.drawCircle(base.translate(-size * 0.22, -size * 0.62), size * 0.36, Paint()..color = const Color(0xFFF472B6));
    canvas.drawCircle(base.translate(size * 0.22, -size * 0.60), size * 0.34, Paint()..color = const Color(0xFFF9A8D4));
    canvas.drawCircle(base.translate(0, -size * 0.80), size * 0.42, Paint()..color = const Color(0xFFFBCFE8));
  }

  void _drawPineTree(Canvas canvas, Offset base, double size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: base.translate(0, -size * 0.12), width: size * 0.18, height: size * 0.36),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF6B4226),
    );
    final tiers = [
      (y: -size * 0.26, halfW: size * 0.48, h: size * 0.46, c: hillDark),
      (y: -size * 0.54, halfW: size * 0.38, h: size * 0.44, c: hillMid),
      (y: -size * 0.80, halfW: size * 0.28, h: size * 0.40, c: hillLight),
    ];
    for (final t in tiers) {
      final path = Path()
        ..moveTo(base.dx, base.dy + t.y - t.h)
        ..lineTo(base.dx + t.halfW, base.dy + t.y)
        ..lineTo(base.dx - t.halfW, base.dy + t.y)
        ..close();
      canvas.drawPath(path, Paint()..color = t.c);
    }
  }

  void _drawPalmTree(Canvas canvas, Offset base, double size) {
    final trunk = Path()
      ..moveTo(base.dx - 4, base.dy)
      ..quadraticBezierTo(base.dx + 10, base.dy - size * 0.5, base.dx + 2, base.dy - size * 0.92);
    canvas.drawPath(
      trunk,
      Paint()
        ..color = const Color(0xFFA47148)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..strokeCap = StrokeCap.round,
    );
    final top = Offset(base.dx + 2, base.dy - size * 0.92);
    final leafPaint = Paint()..color = const Color(0xFF22C55E);
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi + (i * math.pi / 4);
      final tip = Offset(top.dx + math.cos(angle) * size * 0.56, top.dy + math.sin(angle) * size * 0.34);
      canvas.drawLine(
        top,
        tip,
        leafPaint
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  void _drawRoundedBush(Canvas canvas, Offset center, double size, Color color) {
    final p = Paint()..color = color;
    canvas.drawCircle(center.translate(-size * 0.45, 4), size * 0.42, p);
    canvas.drawCircle(center.translate(size * 0.45, 4), size * 0.40, p);
    canvas.drawCircle(center.translate(0, -size * 0.14), size * 0.52, p);
    canvas.drawCircle(
      center.translate(-size * 0.12, -size * 0.24),
      size * 0.22,
      Paint()..color = Colors.white.withValues(alpha: 0.20),
    );
  }

  void _drawCottage(Canvas canvas, Offset center, double size) {
    final body = Rect.fromCenter(center: center, width: size * 0.84, height: size * 0.62);
    canvas.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(6)), Paint()..color = const Color(0xFFFFF8EE));
    final roof = Path()
      ..moveTo(center.dx - size * 0.54, body.top + 4)
      ..lineTo(center.dx, body.top - size * 0.36)
      ..lineTo(center.dx + size * 0.54, body.top + 4)
      ..close();
    canvas.drawPath(roof, Paint()..color = accentPrimary);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(center.dx, body.bottom - size * 0.16), width: size * 0.22, height: size * 0.30),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF7C4A2D),
    );
  }

  void _drawWindmill(Canvas canvas, Offset base, double size) {
    final body = Path()
      ..moveTo(base.dx - size * 0.28, base.dy)
      ..lineTo(base.dx - size * 0.16, base.dy - size * 0.82)
      ..lineTo(base.dx + size * 0.16, base.dy - size * 0.82)
      ..lineTo(base.dx + size * 0.28, base.dy)
      ..close();
    canvas.drawPath(body, Paint()..color = const Color(0xFFFFFBEB));
    final hub = Offset(base.dx, base.dy - size * 0.72);
    final blade = Paint()
      ..color = const Color(0xFF92400E)
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final a = (math.pi / 4) + i * (math.pi / 2);
      canvas.drawLine(hub, hub + Offset(math.cos(a) * size * 0.44, math.sin(a) * size * 0.44), blade);
    }
    canvas.drawCircle(hub, 5, Paint()..color = accentPrimary);
  }

  void _drawObservatoryDome(Canvas canvas, Offset base, double size) {
    final body = Rect.fromCenter(center: base.translate(0, -size * 0.22), width: size * 0.78, height: size * 0.46);
    canvas.drawRRect(RRect.fromRectAndRadius(body, const Radius.circular(6)), Paint()..color = const Color(0xFFFFFBEB));
    canvas.drawArc(
      Rect.fromCenter(center: Offset(base.dx, body.top + 4), width: size * 0.80, height: size * 0.72),
      math.pi,
      math.pi,
      true,
      Paint()..color = accentPrimary,
    );
    canvas.drawCircle(body.center, 6, Paint()..color = const Color(0xFFFDE047));
  }

  void _drawLighthouse(Canvas canvas, Offset base, double size) {
    final body = Path()
      ..moveTo(base.dx - size * 0.22, base.dy)
      ..lineTo(base.dx - size * 0.14, base.dy - size * 0.85)
      ..lineTo(base.dx + size * 0.14, base.dy - size * 0.85)
      ..lineTo(base.dx + size * 0.22, base.dy)
      ..close();
    canvas.drawPath(body, Paint()..color = Colors.white);
    canvas.drawRect(
      Rect.fromCenter(center: base.translate(0, -size * 0.44), width: size * 0.34, height: size * 0.18),
      Paint()..color = const Color(0xFFF43F5E),
    );
    canvas.drawCircle(base.translate(0, -size * 0.90), size * 0.16, Paint()..color = const Color(0xFFFDE047));
  }

  void _drawTowerSpire(Canvas canvas, Offset base, double size) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: base.translate(0, -size * 0.36), width: size * 0.42, height: size * 0.72),
        const Radius.circular(6),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.86),
    );
    final roof = Path()
      ..moveTo(base.dx - size * 0.30, base.dy - size * 0.68)
      ..lineTo(base.dx, base.dy - size * 1.12)
      ..lineTo(base.dx + size * 0.30, base.dy - size * 0.68)
      ..close();
    canvas.drawPath(roof, Paint()..color = accentPrimary);
  }

  void _drawCastleSilhouette(Canvas canvas, Offset center, double width) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.30);
    final baseRect = Rect.fromCenter(center: center.translate(0, 26), width: width, height: 64);
    canvas.drawRRect(RRect.fromRectAndRadius(baseRect, const Radius.circular(14)), p);
    for (final dx in [-width * 0.34, 0.0, width * 0.34]) {
      final isMid = dx == 0.0;
      final tw = isMid ? 46.0 : 34.0;
      final th = isMid ? 84.0 : 62.0;
      final rect = Rect.fromCenter(center: Offset(center.dx + dx, center.dy - th * 0.18), width: tw, height: th);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(6)), p);
      final roof = Path()
        ..moveTo(rect.left - 6, rect.top + 4)
        ..lineTo(rect.center.dx, rect.top - (isMid ? 34 : 26))
        ..lineTo(rect.right + 6, rect.top + 4)
        ..close();
      canvas.drawPath(roof, p);
    }
  }

  void _drawBalloon(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(center, 18, Paint()..color = color);
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 16, height: 34),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.drawRect(
      Rect.fromCenter(center: center.translate(0, 24), width: 10, height: 7),
      Paint()..color = const Color(0xFF92400E),
    );
  }

  void _drawSailboat(Canvas canvas, Offset center) {
    canvas.drawArc(
      Rect.fromCenter(center: center, width: 28, height: 14),
      0,
      math.pi,
      true,
      Paint()..color = const Color(0xFFB45309),
    );
    final sail = Path()
      ..moveTo(center.dx, center.dy - 20)
      ..lineTo(center.dx + 12, center.dy - 2)
      ..lineTo(center.dx, center.dy - 2)
      ..close();
    canvas.drawPath(sail, Paint()..color = Colors.white);
  }

  void _drawUmbrella(Canvas canvas, Offset center, Color color) {
    canvas.drawCircle(center, 14, Paint()..color = color);
    canvas.drawCircle(center, 6, Paint()..color = Colors.white);
  }

  void _drawSignpost(Canvas canvas, Offset base) {
    canvas.drawRect(Rect.fromLTWH(base.dx - 3, base.dy - 30, 6, 30), Paint()..color = const Color(0xFF7C4A2D));
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(base.dx - 18, base.dy - 28, 36, 14), const Radius.circular(4)),
      Paint()..color = const Color(0xFFD99A4E),
    );
  }

  void _drawLantern(Canvas canvas, Offset pos) {
    canvas.drawCircle(pos, 14, Paint()..color = const Color(0xFFFDE047).withValues(alpha: 0.28));
    canvas.drawCircle(pos, 6, Paint()..color = const Color(0xFFFFF59D));
  }

  void _drawGemCrystal(Canvas canvas, Offset center, double size, Color color) {
    final path = Path()
      ..moveTo(center.dx, center.dy - size)
      ..lineTo(center.dx + size * 0.62, center.dy)
      ..lineTo(center.dx, center.dy + size * 0.72)
      ..lineTo(center.dx - size * 0.62, center.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      Path()
        ..moveTo(center.dx, center.dy - size)
        ..lineTo(center.dx - size * 0.25, center.dy - size * 0.1)
        ..lineTo(center.dx, center.dy + size * 0.4)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.38),
    );
  }

  void _drawPastelRainbow(Canvas canvas, Offset center, double radius) {
    final colors = [
      const Color(0xFFF9A8D4).withValues(alpha: 0.45),
      const Color(0xFFFDE68A).withValues(alpha: 0.45),
      const Color(0xFF99F6E4).withValues(alpha: 0.45),
      const Color(0xFFC4B5FD).withValues(alpha: 0.45),
    ];
    for (var i = 0; i < colors.length; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - i * 10),
        math.pi,
        math.pi,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9,
      );
    }
  }

  void _drawConstellation(Canvas canvas, double w, double h) {
    final pts = [
      Offset(w * 0.10, h * 0.18),
      Offset(w * 0.22, h * 0.28),
      Offset(w * 0.16, h * 0.42),
      Offset(w * 0.80, h * 0.22),
      Offset(w * 0.90, h * 0.34),
      Offset(w * 0.82, h * 0.48),
    ];
    final lineP = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..strokeWidth = 1.6;
    canvas.drawLine(pts[0], pts[1], lineP);
    canvas.drawLine(pts[1], pts[2], lineP);
    canvas.drawLine(pts[3], pts[4], lineP);
    canvas.drawLine(pts[4], pts[5], lineP);
    for (final pt in pts) {
      canvas.drawCircle(pt, 3.2, Paint()..color = const Color(0xFFFFF59D));
    }
  }

  void _drawStarCluster(Canvas canvas, double w, double h, math.Random rng, {required int count}) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.65);
    for (var i = 0; i < count; i++) {
      final isLeft = i.isEven;
      final x = isLeft ? rng.nextDouble() * w * 0.34 : w * 0.66 + rng.nextDouble() * w * 0.34;
      final y = rng.nextDouble() * h;
      canvas.drawCircle(Offset(x, y), 1.6 + rng.nextDouble() * 2.2, p);
    }
  }

  void _drawFloatingPetals(Canvas canvas, double w, double h, math.Random rng, {required int count}) {
    final p = Paint()..color = const Color(0xFFFBCFE8).withValues(alpha: 0.85);
    for (var i = 0; i < count; i++) {
      final x = rng.nextDouble() * w;
      final y = rng.nextDouble() * h;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rng.nextDouble() * math.pi);
      canvas.drawOval(const Rect.fromLTWH(-5, -3, 10, 6), p);
      canvas.restore();
    }
  }

  void _drawSideTuftsAndSparkles(Canvas canvas, double w, double h, math.Random rng) {
    final tuftPaint = Paint()
      ..color = hillDark.withValues(alpha: 0.55)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 12; i++) {
      final onLeft = i.isEven;
      final x = onLeft ? 16 + rng.nextDouble() * w * 0.16 : w - 16 - rng.nextDouble() * w * 0.16;
      final y = 30 + rng.nextDouble() * (h - 60);
      canvas.drawLine(Offset(x, y), Offset(x - 5, y - 8), tuftPaint);
      canvas.drawLine(Offset(x, y), Offset(x, y - 10), tuftPaint);
      canvas.drawLine(Offset(x, y), Offset(x + 5, y - 8), tuftPaint);
    }
  }

  @override
  bool shouldRepaint(covariant AdventureSceneryPainter oldDelegate) {
    return oldDelegate.profession != profession ||
        oldDelegate.levelIndex != levelIndex ||
        oldDelegate.topBgColor != topBgColor;
  }
}
