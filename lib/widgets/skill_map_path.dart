import 'package:flutter/material.dart';

import '../data/arena_themes.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';

enum _NodeShape { hexagon, diamond, shield, circle }

class _ProfessionMapConfig {
  final List<double> xOffsets;
  final List<int> biomeOrder; // 5 indices from bottom Arena 1 -> top Arena 5
  final _NodeShape nodeShape;
  final bool angularTrail;

  const _ProfessionMapConfig({
    required this.xOffsets,
    required this.biomeOrder,
    required this.nodeShape,
    this.angularTrail = false,
  });

  static _ProfessionMapConfig forProfession(CareerProfession profession) {
    switch (profession) {
      case CareerProfession.uiux:
        return const _ProfessionMapConfig(
          xOffsets: [0.42, -0.45, 0.08, -0.42, 0.44],
          biomeOrder: [0, 1, 2, 3, 4],
          nodeShape: _NodeShape.hexagon,
        );
      case CareerProfession.programmer:
        return const _ProfessionMapConfig(
          xOffsets: [-0.54, 0.54, -0.54, 0.54, 0.0],
          biomeOrder: [1, 3, 2, 0, 4],
          nodeShape: _NodeShape.diamond,
          angularTrail: true,
        );
      case CareerProfession.dataAnalyst:
        return const _ProfessionMapConfig(
          xOffsets: [0.0, 0.56, 0.0, -0.56, 0.0],
          biomeOrder: [2, 0, 1, 3, 4],
          nodeShape: _NodeShape.shield,
        );
      case CareerProfession.cybersecurity:
        return const _ProfessionMapConfig(
          xOffsets: [-0.50, -0.14, 0.48, 0.14, 0.0],
          biomeOrder: [3, 2, 1, 0, 4],
          nodeShape: _NodeShape.shield,
        );
      case CareerProfession.qaEngineer:
        return const _ProfessionMapConfig(
          xOffsets: [0.46, -0.34, 0.36, -0.44, 0.0],
          biomeOrder: [2, 3, 0, 1, 4],
          nodeShape: _NodeShape.circle,
        );
    }
  }
}

class SkillMapPath extends StatefulWidget {
  final CareerProfession profession;
  final List<Mission> missions;
  final int currentLevel;
  final int characterId;
  final ValueChanged<Mission> onTapMission;

  const SkillMapPath({
    super.key,
    this.profession = CareerProfession.uiux,
    required this.missions,
    required this.currentLevel,
    required this.characterId,
    required this.onTapMission,
  });

  @override
  State<SkillMapPath> createState() => _SkillMapPathState();
}

class _SkillMapPathState extends State<SkillMapPath>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _bounceAnim;

  // Generous arena height so banner & 3 nodes never overlap
  static const double _arenaHeight = 472.0;
  static const double _blendOverlap = 128.0; // Smooth vertical crossfade between arenas

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _bounceAnim = Tween<double>(begin: 0, end: -6).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.missions.isEmpty) return const SizedBox.shrink();

    final config = _ProfessionMapConfig.forProfession(widget.profession);
    final topToBottom = widget.missions.reversed.toList();
    final totalHeight = 5 * _arenaHeight;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final nodeSize = (width * 0.135).clamp(42.0, 56.0);
        final centerX = width / 2;
        final maxSwing = (width * 0.28).clamp(32.0, 96.0);

        final points = <Offset>[];
        for (var i = 0; i < topToBottom.length; i++) {
          final mission = topToBottom[i];
          final missionIndex = widget.missions.length - 1 - i;
          final offsetFactor =
              config.xOffsets[missionIndex % config.xOffsets.length];
          final x = centerX + offsetFactor * maxSwing;

          // Position each node inside its Arena band with clear margin below the Arena Banner
          final arenaBandIndex = 4 - mission.arenaIndex; // 0 = top (Arena 5)
          final arenaTop = arenaBandIndex * _arenaHeight;
          final localIndex = 3 - mission.partOrder; // 0 = top (.3), 1 = mid (.2), 2 = bot (.1)
          final y = arenaTop + 122.0 + (localIndex * 130.0);
          points.add(Offset(x, y));
        }

        return ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: totalHeight,
            width: width,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // 5 Stacked 3D Stylized Game Arena Backgrounds (unique world design per profession!)
                for (var b = 4; b >= 0; b--)
                  _buildArenaBackground(
                    arena: ArenaThemes.forProfession(widget.profession, 4 - b),
                    top: b * _arenaHeight,
                    width: width,
                    isFirst: b == 0,
                    isLast: b == 4,
                    flipVertically:
                        widget.profession != CareerProfession.uiux && b.isOdd,
                  ),

                // Soft atmospheric mist/cloud veil smoothing the biome transitions
                for (var seam = 1; seam < 5; seam++)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: seam * _arenaHeight - 56,
                    height: 112,
                    child: IgnorePointer(
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.white.withValues(alpha: 0.0),
                              Colors.white.withValues(alpha: 0.30),
                              Colors.white.withValues(alpha: 0.0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // Glowing dashed/circuit trail connector joining the 15 mission nodes
                Positioned.fill(
                  child: CustomPaint(
                    painter: _GlowingTrailPainter(
                      points: points,
                      missionsTopToBottom: topToBottom,
                      angularTrail: config.angularTrail,
                    ),
                  ),
                ),

                // Sleek translucent Arena Title Banners
                for (var b = 0; b < 5; b++)
                  _buildArenaHeaderBanner(
                    arena: ArenaThemes.forProfession(widget.profession, 4 - b),
                    top: b * _arenaHeight + 14,
                  ),

                // 3D Mission Nodes (shape adapts per profession!)
                for (var i = 0; i < topToBottom.length; i++)
                  _buildNodeItem(
                    mission: topToBottom[i],
                    arena: ArenaThemes.forProfession(
                      widget.profession,
                      topToBottom[i].arenaIndex,
                    ),
                    nodeShape: config.nodeShape,
                    point: points[i],
                    maxWidth: width,
                    nodeSize: nodeSize,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildArenaBackground({
    required ArenaTheme arena,
    required double top,
    required double width,
    required bool isFirst,
    required bool isLast,
    bool flipVertically = false,
  }) {
    final extraBottom = isLast ? 0.0 : _blendOverlap;
    final totalH = _arenaHeight + extraBottom;
    final fadeFraction = isLast ? 0.0 : (extraBottom / totalH);

    Widget imageWidget = Image.asset(
      arena.imageAsset,
      fit: BoxFit.cover,
      alignment: isFirst ? Alignment.topCenter : Alignment.center,
      errorBuilder: (_, _, _) => Container(color: arena.groundColor),
    );

    if (flipVertically) {
      imageWidget = Transform.flip(flipY: true, child: imageWidget);
    }

    final maskedImage = isLast
        ? imageWidget
        : ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) {
              return LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: const [
                  Colors.white,
                  Colors.white,
                  Colors.transparent,
                ],
                stops: [0.0, (1.0 - fadeFraction).clamp(0.4, 0.9), 1.0],
              ).createShader(rect);
            },
            child: imageWidget,
          );

    return Positioned(
      left: 0,
      top: top,
      width: width,
      height: totalH,
      child: Stack(
        fit: StackFit.expand,
        children: [
          maskedImage,
          if (isFirst || isLast)
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: isFirst ? 0.16 : 0.0),
                    Colors.transparent,
                    Colors.black.withValues(alpha: isLast ? 0.18 : 0.0),
                  ],
                  stops: const [0.0, 0.25, 1.0],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildArenaHeaderBanner({
    required ArenaTheme arena,
    required double top,
  }) {
    return Positioned(
      left: 16,
      right: 16,
      top: top,
      child: Center(
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 16, 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                arena.accentColor,
                arena.hillDarkColor,
                const Color(0xFF0F172A).withValues(alpha: 0.92),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: const Color(0xFFFDE047),
              width: 2.0,
            ),
            boxShadow: [
              BoxShadow(
                color: arena.hillDarkColor,
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.32),
                blurRadius: 14,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 3D Gold-trimmed Emblem Badge
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-0.3, -0.35),
                    colors: [
                      Color(0xFFFEF08A),
                      Color(0xFFF59E0B),
                      Color(0xFFB45309),
                    ],
                  ),
                  border: Border.all(color: Colors.white, width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(arena.icon, size: 17, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      arena.subtitle.toUpperCase(),
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.spaceGrotesk(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFFEF08A),
                      ),
                    ),
                    Text(
                      arena.name,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.displayHeading(
                        fontSize: 15,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.auto_awesome_rounded,
                size: 14,
                color: const Color(0xFFFDE047).withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNodeItem({
    required Mission mission,
    required ArenaTheme arena,
    required _NodeShape nodeShape,
    required Offset point,
    required double maxWidth,
    required double nodeSize,
  }) {
    final isLocked = mission.status == MissionStatus.locked;
    final isActive = mission.status == MissionStatus.active;
    final isCompleted = mission.status == MissionStatus.completed;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Active Bouncing Callout Pill with Mascot Avatar Icon
        if (isActive)
          AnimatedBuilder(
            animation: _bounceAnim,
            builder: (context, child) {
              return Positioned(
                left: (point.dx - 46).clamp(6.0, maxWidth - 98),
                top: point.dy - nodeSize / 2 - 38 + _bounceAnim.value,
                child: child!,
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 9,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [arena.accentColor, arena.hillDarkColor],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 1.8),
                    boxShadow: [
                      BoxShadow(
                        color: arena.accentColor.withValues(alpha: 0.55),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ClipOval(
                        child: Image.asset(
                          'assets/images/mascot_icon.png',
                          width: 15,
                          height: 15,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.bolt_rounded,
                            size: 13,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'MULAI!',
                        style: AppTheme.spaceGrotesk(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                CustomPaint(
                  size: const Size(10, 5),
                  painter: _BubblePointerPainter(color: Colors.white),
                ),
              ],
            ),
          )
        else
          // Tiny 3 Stars above completed / locked hex gems
          Positioned(
            left: (point.dx - 26).clamp(4.0, maxWidth - 56),
            top: point.dy - nodeSize / 2 - 15,
            child: SizedBox(
              width: 52,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (starIdx) {
                  return Icon(
                    Icons.star_rounded,
                    size: starIdx == 1 ? 14 : 11,
                    color: isCompleted
                        ? const Color(0xFFFDE047)
                        : Colors.white.withValues(alpha: 0.5),
                  );
                }),
              ),
            ),
          ),

        // Sleek 3D Mission Node (shape adapts per profession!)
        Positioned(
          left: point.dx - nodeSize / 2,
          top: point.dy - nodeSize / 2,
          child: _HexGemNode(
            size: nodeSize,
            mission: mission,
            arena: arena,
            nodeShape: nodeShape,
            onTap: isLocked ? null : () => widget.onTapMission(mission),
          ),
        ),

        // Minimal stage number chip tucked neatly under each gem (e.g. 1.1, 1.2)
        Positioned(
          left: (point.dx - 20).clamp(4.0, maxWidth - 44),
          top: point.dy + nodeSize / 2 + 5,
          child: Container(
            width: 40,
            padding: const EdgeInsets.symmetric(vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A).withValues(alpha: 0.68),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isActive
                    ? arena.accentColor
                    : isCompleted
                    ? const Color(0xFFFDE047)
                    : Colors.white.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Text(
              '${mission.groupOrder}.${mission.partOrder}',
              textAlign: TextAlign.center,
              style: AppTheme.spaceGrotesk(
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BubblePointerPainter extends CustomPainter {
  final Color color;

  _BubblePointerPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _BubblePointerPainter oldDelegate) => false;
}

class _HexGemNode extends StatelessWidget {
  final double size;
  final Mission mission;
  final ArenaTheme arena;
  final _NodeShape nodeShape;
  final VoidCallback? onTap;

  const _HexGemNode({
    required this.size,
    required this.mission,
    required this.arena,
    required this.nodeShape,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLocked = mission.status == MissionStatus.locked;
    final isActive = mission.status == MissionStatus.active;
    final isCompleted = mission.status == MissionStatus.completed;

    final topColor = isCompleted
        ? const Color(0xFFF59E0B)
        : isActive
        ? arena.accentColor
        : const Color(0xFF64748B);

    final lightColor = isCompleted
        ? const Color(0xFFFEF08A)
        : isActive
        ? arena.hillColor
        : const Color(0xFF94A3B8);

    final lipColor = isCompleted
        ? const Color(0xFF92400E)
        : isActive
        ? arena.hillDarkColor
        : const Color(0xFF1E293B);

    final iconData = isCompleted
        ? Icons.check_rounded
        : isActive
        ? Icons.play_arrow_rounded
        : Icons.lock_rounded;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size + 5,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Soft outer glow on active gem
            if (isActive)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: arena.accentColor.withValues(alpha: 0.65),
                        blurRadius: 16,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            // 3D Bottom Extrusion Lip
            Positioned(
              top: 5,
              child: CustomPaint(
                size: Size(size, size),
                painter: _HexagonPainter(
                  nodeShape: nodeShape,
                  fillColor: lipColor,
                  borderColor: Colors.transparent,
                ),
              ),
            ),
            // Main 3D Glossy Node Face
            CustomPaint(
              size: Size(size, size),
              painter: _HexagonPainter(
                nodeShape: nodeShape,
                fillColor: topColor,
                highlightColor: lightColor,
                borderColor: isCompleted
                    ? const Color(0xFFFEF08A)
                    : isActive
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.5),
              ),
            ),
            Positioned.fill(
              bottom: 5,
              child: Center(
                child: Icon(
                  iconData,
                  size: isActive ? 24 : 20,
                  color: isLocked
                      ? Colors.white.withValues(alpha: 0.85)
                      : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HexagonPainter extends CustomPainter {
  final _NodeShape nodeShape;
  final Color fillColor;
  final Color? highlightColor;
  final Color borderColor;

  _HexagonPainter({
    required this.nodeShape,
    required this.fillColor,
    this.highlightColor,
    required this.borderColor,
  });

  Path _buildShapePath(double w, double h) {
    final cx = w / 2;
    final cy = h / 2;
    final r = (w / 2) - 1.5;

    switch (nodeShape) {
      case _NodeShape.hexagon:
        return Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r * 0.88, cy - r * 0.48)
          ..lineTo(cx + r * 0.88, cy + r * 0.48)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r * 0.88, cy + r * 0.48)
          ..lineTo(cx - r * 0.88, cy - r * 0.48)
          ..close();
      case _NodeShape.diamond:
        return Path()
          ..moveTo(cx, cy - r)
          ..lineTo(cx + r * 0.96, cy)
          ..lineTo(cx, cy + r)
          ..lineTo(cx - r * 0.96, cy)
          ..close();
      case _NodeShape.shield:
        return Path()
          ..moveTo(w * 0.16, h * 0.12)
          ..lineTo(w * 0.34, h * 0.22)
          ..lineTo(w * 0.50, h * 0.08)
          ..lineTo(w * 0.66, h * 0.22)
          ..lineTo(w * 0.84, h * 0.12)
          ..quadraticBezierTo(w * 0.94, h * 0.50, w * 0.80, h * 0.76)
          ..quadraticBezierTo(w * 0.64, h * 0.94, w * 0.50, h * 0.96)
          ..quadraticBezierTo(w * 0.36, h * 0.94, w * 0.20, h * 0.76)
          ..quadraticBezierTo(w * 0.06, h * 0.50, w * 0.16, h * 0.12)
          ..close();
      case _NodeShape.circle:
        return Path()..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = _buildShapePath(w, h);

    final rect = Rect.fromLTWH(0, 0, w, h);
    final fillPaint = highlightColor != null
        ? (Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [highlightColor!, fillColor],
            ).createShader(rect))
        : (Paint()..color = fillColor);

    canvas.drawPath(path, fillPaint);

    // Subtle upper facet shine
    if (highlightColor != null) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w / 2, h * 0.28),
          width: w * 0.48,
          height: h * 0.18,
        ),
        Paint()..color = Colors.white.withValues(alpha: 0.25),
      );
    }

    if (borderColor != Colors.transparent) {
      canvas.drawPath(
        path,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _HexagonPainter oldDelegate) {
    return oldDelegate.fillColor != fillColor ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.nodeShape != nodeShape;
  }
}

class _GlowingTrailPainter extends CustomPainter {
  final List<Offset> points;
  final List<Mission> missionsTopToBottom;
  final bool angularTrail;

  _GlowingTrailPainter({
    required this.points,
    required this.missionsTopToBottom,
    this.angularTrail = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;

    for (var i = 0; i < points.length - 1; i++) {
      final upper = points[i];
      final lower = points[i + 1];
      final lowerMission = missionsTopToBottom[i + 1];
      final isUnlocked = lowerMission.status == MissionStatus.completed;

      final midY = (upper.dy + lower.dy) / 2;
      final path = Path()..moveTo(lower.dx, lower.dy);
      if (angularTrail) {
        // Tech circuit-board angled path for Programmer
        path
          ..lineTo(lower.dx, midY)
          ..lineTo(upper.dx, midY)
          ..lineTo(upper.dx, upper.dy);
      } else {
        path.cubicTo(lower.dx, midY, upper.dx, midY, upper.dx, upper.dy);
      }

      final dashPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isUnlocked ? 5 : 4
        ..strokeCap = angularTrail ? StrokeCap.square : StrokeCap.round
        ..color = isUnlocked
            ? const Color(0xFFFDE047)
            : Colors.white.withValues(alpha: 0.65);

      for (final metric in path.computeMetrics()) {
        double distance = 0;
        while (distance < metric.length) {
          final next = (distance + 9).clamp(0.0, metric.length);
          canvas.drawPath(metric.extractPath(distance, next), dashPaint);
          distance += 19;
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GlowingTrailPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.missionsTopToBottom != missionsTopToBottom ||
        oldDelegate.angularTrail != angularTrail;
  }
}
