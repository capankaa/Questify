import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/mission.dart';
import 'game_ui.dart';
import 'illustrated_character.dart';

/// Single-theme continuous vertical 3D adventure map (no Level 1..5 dividers!)
/// with 45 mission stones aligned directly along the illustrated footpath and
/// an animated hero that walks realistically along the curved path when advancing.
class SingleThemeAdventureMap extends StatefulWidget {
  final String mapAsset;
  final String? repeatMapAsset;
  final double? repeatSrcHeightRatio;
  final double? repeatSrcTopFrac;
  final double? repeatJoinBottomFrac;
  final double? repeatOverlapFrac;
  final List<Offset>? roadCurve;
  final List<Mission> missions;
  final int currentLevel;
  final int characterId;
  final ValueChanged<Mission> onTapMission;
  final ValueChanged<Map<int, double>>? onLevelOffsetsReady;
  final ValueChanged<double>? onActiveNodeOffsetReady;

  const SingleThemeAdventureMap({
    super.key,
    required this.mapAsset,
    this.repeatMapAsset,
    this.repeatSrcHeightRatio,
    this.repeatSrcTopFrac,
    this.repeatJoinBottomFrac,
    this.repeatOverlapFrac,
    this.roadCurve,
    required this.missions,
    required this.currentLevel,
    required this.characterId,
    required this.onTapMission,
    this.onLevelOffsetsReady,
    this.onActiveNodeOffsetReady,
  });

  @override
  State<SingleThemeAdventureMap> createState() =>
      _SingleThemeAdventureMapState();
}

class _SingleThemeAdventureMapState extends State<SingleThemeAdventureMap>
    with TickerProviderStateMixin {
  late final AnimationController _walkController;
  late final Animation<double> _walkCurve;

  int? _lastActiveOrder;
  int? _walkFromOrder;
  int? _walkToOrder;

  // Pixel-accurate sandy footpath centerline (x_frac, y_frac) measured directly
  // from `assets/images/map_gamedev_3d.jpg` from top (0.0) to bottom (1.0).
  static const List<Offset> _roadCurve = [
    Offset(0.46, 0.00),
    Offset(0.50, 0.05),
    Offset(0.495, 0.10),
    Offset(0.356, 0.15),
    Offset(0.335, 0.20),
    Offset(0.453, 0.25),
    Offset(0.653, 0.30),
    Offset(0.715, 0.35),
    Offset(0.60, 0.40), // upper wooden bridge
    Offset(0.437, 0.45),
    Offset(0.308, 0.50),
    Offset(0.341, 0.55),
    Offset(0.530, 0.60),
    Offset(0.695, 0.65),
    Offset(0.735, 0.70),
    Offset(0.62, 0.75), // lower wooden bridge
    Offset(0.496, 0.80),
    Offset(0.392, 0.85),
    Offset(0.393, 0.90),
    Offset(0.465, 0.95),
    Offset(0.505, 1.00),
  ];

  static const double _topSummitSpace = 225.0;
  static const double _bottomNavSpace = 145.0;
  static const double _nodeStepY = 112.0;
  static const double _nodeSize = 46.0;
  static const double _tileOverlap = 72.0;

  @override
  void initState() {
    super.initState();
    _walkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );
    _walkCurve = CurvedAnimation(
      parent: _walkController,
      curve: Curves.easeInOutCubic,
    );

    _lastActiveOrder = _findActiveOrder(widget.missions);
  }

  @override
  void didUpdateWidget(covariant SingleThemeAdventureMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newActive = _findActiveOrder(widget.missions);
    if (_lastActiveOrder != null &&
        newActive != null &&
        newActive != _lastActiveOrder) {
      _walkFromOrder = _lastActiveOrder;
      _walkToOrder = newActive;
      _lastActiveOrder = newActive;
      _walkController.forward(from: 0.0);
    } else if (_lastActiveOrder == null && newActive != null) {
      _lastActiveOrder = newActive;
    }
  }

  @override
  void dispose() {
    _walkController.dispose();
    super.dispose();
  }

  int? _findActiveOrder(List<Mission> missions) {
    for (final m in missions) {
      if (m.status == MissionStatus.active) return m.order;
    }
    if (missions.isNotEmpty &&
        missions.last.status == MissionStatus.completed) {
      return missions.last.order;
    }
    return missions.isNotEmpty ? missions.first.order : null;
  }

  /// Evaluates normalized X along the illustrated road at `yFrac` (0..1).
  double _sampleRoadX(double yFrac) {
    final curve = widget.roadCurve ?? _roadCurve;
    final t = yFrac.clamp(0.0, 1.0);
    for (var i = 0; i < curve.length - 1; i++) {
      final a = curve[i];
      final b = curve[i + 1];
      if (t >= a.dy && t <= b.dy) {
        final local = ((t - a.dy) / (b.dy - a.dy)).clamp(0.0, 1.0);
        // Smoothstep interpolation for natural gentle bends
        final s = local * local * (3 - 2 * local);
        return a.dx + (b.dx - a.dx) * s;
      }
    }
    return curve.last.dx;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.missions.isEmpty) return const SizedBox.shrink();

    final sorted = List<Mission>.from(widget.missions)
      ..sort((a, b) => a.order.compareTo(b.order));
    final count = sorted.length;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final tileHeight = (width * (16 / 9)).clamp(680.0, 960.0);
        final useCustomRepeat = widget.repeatMapAsset != null &&
            widget.repeatSrcHeightRatio != null &&
            widget.repeatSrcTopFrac != null &&
            widget.repeatJoinBottomFrac != null &&
            widget.repeatOverlapFrac != null;
        final repeatTileHeight = useCustomRepeat
            ? width * widget.repeatSrcHeightRatio!
            : tileHeight;
        final repeatOverlap = useCustomRepeat
            ? width * widget.repeatOverlapFrac!
            : _tileOverlap;
        final tile0JoinY = useCustomRepeat
            ? tileHeight * widget.repeatJoinBottomFrac! - repeatOverlap
            : tileHeight - _tileOverlap;
        final repeatStep = repeatTileHeight - repeatOverlap;
        final effectiveTileStep = tileHeight - _tileOverlap;
        final roadHeight = (count - 1) * _nodeStepY + 120.0;
        final totalHeight = _topSummitSpace + roadHeight + _bottomNavSpace;
        final tileCount = useCustomRepeat
            ? ((totalHeight - tile0JoinY) / repeatStep).ceil().clamp(0, 40) + 1
            : (totalHeight / effectiveTileStep).ceil() + 1;

        // Compute every mission node's position (Misi 1 at bottom → Misi 45 at top)
        final nodeByOrder = <int, Offset>{};
        final positioned = <_MapNode>[];
        double? activeNodeY;
        final activeOrder = _findActiveOrder(sorted);

        for (var i = 0; i < count; i++) {
          final mission = sorted[i];
          // Reverse vertical index so Mission 1 sits at the bottom
          final revIdx = (count - 1) - i;
          final y = _topSummitSpace + 60.0 + revIdx * _nodeStepY;
          double tileLocalY;
          if (useCustomRepeat) {
            if (y < tile0JoinY + repeatOverlap * 0.5) {
              tileLocalY = (y / tileHeight).clamp(0.0, 1.0);
            } else {
              final rIdx = ((y - tile0JoinY) / repeatStep)
                  .floor()
                  .clamp(0, tileCount - 2);
              final rTop = tile0JoinY + rIdx * repeatStep;
              final localRepeat = ((y - rTop) / repeatTileHeight).clamp(0.0, 1.0);
              final srcSpan =
                  widget.repeatJoinBottomFrac! - widget.repeatSrcTopFrac!;
              tileLocalY = (widget.repeatSrcTopFrac! + localRepeat * srcSpan)
                  .clamp(0.0, 1.0);
            }
          } else {
            // Match exact rendered tile covering y (top-most overlapping tile)
            final tileIdx =
                (y / effectiveTileStep).floor().clamp(0, tileCount - 1);
            tileLocalY = ((y - tileIdx * effectiveTileStep) / tileHeight)
                .clamp(0.0, 1.0);
          }
          final xFrac = _sampleRoadX(tileLocalY);
          final x = (xFrac * width).clamp(
            _nodeSize * 0.72,
            width - _nodeSize * 0.72,
          );
          final pt = Offset(x, y);
          nodeByOrder[mission.order] = pt;
          positioned.add(_MapNode(mission: mission, point: pt));
          if (mission.order == activeOrder) activeNodeY = y;
        }

        // Report milestone jump offsets (so MAP quick-jump sheet still works!)
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (activeNodeY != null) {
            widget.onActiveNodeOffsetReady?.call(activeNodeY);
          }
          final offsets = <int, double>{};
          for (var lvl = 0; lvl < 5; lvl++) {
            final idx = (lvl * (count ~/ 5)).clamp(0, count - 1);
            offsets[lvl] = positioned[idx].point.dy;
          }
          widget.onLevelOffsetsReady?.call(offsets);
        });

        // Build smooth bottom->top path for walking animation & subtle stepping line
        final walkPath = Path();
        if (positioned.isNotEmpty) {
          walkPath.moveTo(positioned.first.point.dx, positioned.first.point.dy);
          for (var i = 0; i < positioned.length - 1; i++) {
            final p0 = positioned[i].point;
            final p1 = positioned[i + 1].point;
            final midY = (p0.dy + p1.dy) / 2;
            walkPath.cubicTo(p0.dx, midY, p1.dx, midY, p1.dx, p1.dy);
          }
        }

        // Determine hero walking segment if transitioning
        Offset heroBase = nodeByOrder[activeOrder] ?? positioned.first.point;
        Path? activeWalkSegment;
        if (_walkFromOrder != null &&
            _walkToOrder != null &&
            nodeByOrder.containsKey(_walkFromOrder) &&
            nodeByOrder.containsKey(_walkToOrder) &&
            _walkFromOrder != _walkToOrder) {
          final a = nodeByOrder[_walkFromOrder]!;
          final b = nodeByOrder[_walkToOrder]!;
          final midY = (a.dy + b.dy) / 2;
          activeWalkSegment = Path()
            ..moveTo(a.dx, a.dy)
            ..cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
        }

        return SizedBox(
          width: width,
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 1. Continuous 1-theme 3D illustrated adventure tiles
              for (var t = 0; t < tileCount; t++)
                Positioned(
                  left: 0,
                  right: 0,
                  top: useCustomRepeat
                      ? (t == 0 ? 0.0 : tile0JoinY + (t - 1) * repeatStep)
                      : t * effectiveTileStep,
                  height: useCustomRepeat
                      ? (t == 0 ? tileHeight : repeatTileHeight)
                      : tileHeight,
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (rect) {
                      final fadeStop = useCustomRepeat
                          ? (t == 0
                              ? 0.0
                              : (repeatOverlap / repeatTileHeight)
                                  .clamp(0.02, 0.25))
                          : (t == 0 ? 0.0 : 0.08);
                      return LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          t == 0 ? Colors.white : Colors.transparent,
                          Colors.white,
                          Colors.white,
                        ],
                        stops: [0.0, fadeStop, 1.0],
                      ).createShader(rect);
                    },
                    child: Image.asset(
                      (useCustomRepeat && t > 0)
                          ? widget.repeatMapAsset!
                          : widget.mapAsset,
                      fit: BoxFit.cover,
                      filterQuality: FilterQuality.medium,
                    ),
                  ),
                ),

              // 2. Subtle dotted trail guide linking the 45 mission stones
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _SubtleGuideTrailPainter(path: walkPath),
                  ),
                ),
              ),

              // 3. Summit finish banner right above Mission 45 (clears top HUD bar)
              Positioned(
                top: 132,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFED59), Color(0xFFFFC019)],
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 2.2),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF995900),
                          offset: Offset(0, 3.5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: const GameStrokeText(
                      '★ PUNCAK • MISI 45 ★',
                      fontSize: 12,
                      fillColor: Colors.white,
                      strokeColor: Color(0xFF6B3600),
                      strokeWidth: 3.0,
                    ),
                  ),
                ),
              ),

              // 4. All 45 glossy 3D mission stones + 3 stars underneath
              for (final item in positioned)
                _buildNode(item),

              // 5. Larger, highlighted companion hero (static when idle, walks on advance!)
              AnimatedBuilder(
                animation: _walkController,
                builder: (context, child) {
                  Offset pos = heroBase;
                  bool faceLeft = false;
                  double hopY = 0.0;
                  double tilt = 0.0;
                  double shadowScale = 1.0;

                  if (activeWalkSegment != null && _walkController.isAnimating) {
                    final metrics = activeWalkSegment.computeMetrics().toList();
                    if (metrics.isNotEmpty) {
                      final metric = metrics.first;
                      final p = _walkCurve.value;
                      final tangent = metric.getTangentForOffset(
                        metric.length * p,
                      );
                      if (tangent != null) {
                        pos = tangent.position;
                        faceLeft = tangent.vector.dx < -0.05;
                        // Realistic multi-step hopping gait only while walking
                        final stride = math.sin(p * math.pi * 6);
                        hopY = -stride.abs() * 13.0;
                        tilt = stride * 0.08;
                        shadowScale = 1.0 - (stride.abs() * 0.25);
                      }
                    }
                  } else {
                    // Place hero standing directly on top of the active stone
                    final activeNodePt =
                        nodeByOrder[activeOrder] ?? positioned.first.point;
                    pos = Offset(activeNodePt.dx, activeNodePt.dy - 14);
                    faceLeft = false;
                  }

                  return Positioned(
                    left: pos.dx - 38,
                    top: pos.dy - 62 + hopY,
                    width: 76,
                    child: IgnorePointer(
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          // Clean soft borderless contact shadow right under feet
                          Positioned(
                            bottom: 2,
                            child: Transform.scale(
                              scale: shadowScale.clamp(0.65, 1.0),
                              child: Container(
                                width: 32,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.26),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                            ),
                          ),
                          // Soft radiant highlight glow behind hero so it pops
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  Colors.white.withValues(alpha: 0.48),
                                  GamePalette.goldBright
                                      .withValues(alpha: 0.22),
                                  Colors.transparent,
                                ],
                                stops: const [0.0, 0.55, 1.0],
                              ),
                            ),
                          ),
                          Transform.rotate(
                            angle: tilt,
                            child: Transform.flip(
                              flipX: faceLeft,
                              child: child,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: IllustratedCharacter(
                  characterId: widget.characterId,
                  level: widget.currentLevel,
                  size: 64,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNode(_MapNode item) {
    final m = item.mission;
    final pt = item.point;
    final isLocked = m.status == MissionStatus.locked;
    final isActive = m.status == MissionStatus.active;
    final isCompleted = m.status == MissionStatus.completed;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: pt.dx - _nodeSize / 2,
          top: pt.dy - _nodeSize / 2,
          child: _StoneMissionNode(
            size: _nodeSize,
            number: m.missionNumber,
            isLocked: isLocked,
            isActive: isActive,
            onTap: isLocked ? null : () => widget.onTapMission(m),
          ),
        ),
        Positioned(
          left: pt.dx - 28,
          top: pt.dy + _nodeSize / 2 - 4,
          width: 56,
          child: Center(
            child: GameNodeStars(
              stars: isCompleted ? m.stars.clamp(1, 3) : 0,
              starSize: 12.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _MapNode {
  final Mission mission;
  final Offset point;

  const _MapNode({required this.mission, required this.point});
}

class _StoneMissionNode extends StatefulWidget {
  final double size;
  final int number;
  final bool isLocked;
  final bool isActive;
  final VoidCallback? onTap;

  const _StoneMissionNode({
    required this.size,
    required this.number,
    required this.isLocked,
    required this.isActive,
    this.onTap,
  });

  @override
  State<_StoneMissionNode> createState() => _StoneMissionNodeState();
}

class _StoneMissionNodeState extends State<_StoneMissionNode> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final colors = widget.isLocked
        ? const [Color(0xFFB6C2D1), Color(0xFF7B8BA0)]
        : widget.isActive
        ? const [Color(0xFFFFED59), Color(0xFFFFC019)]
        : const [Color(0xFF6CD4FF), Color(0xFF1A96D8)];
    final lip = widget.isLocked
        ? const Color(0xFF475569)
        : widget.isActive
        ? const Color(0xFF995900)
        : const Color(0xFF0C5682);
    final strokeColor = widget.isLocked
        ? const Color(0xFF334155)
        : widget.isActive
        ? const Color(0xFF6B3600)
        : const Color(0xFF073A59);

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled
          ? (_) {
              setState(() => _pressed = false);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      child: AnimatedScale(
        scale: _pressed ? 0.88 : (widget.isActive ? 1.08 : 1.0),
        duration: const Duration(milliseconds: 100),
        child: SizedBox(
          width: widget.size,
          height: widget.size * 0.84 + 8,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // 3D cylindrical bottom lip
              Positioned(
                top: 7,
                child: Container(
                  width: widget.size,
                  height: widget.size * 0.78,
                  decoration: BoxDecoration(
                    color: lip,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: const Color(0xFF0A1426).withValues(alpha: 0.7),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        offset: const Offset(0, 4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              // Top glossy face
              Container(
                width: widget.size,
                height: widget.size * 0.78,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: colors,
                  ),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white, width: 2.4),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      top: 3,
                      child: Container(
                        width: widget.size * 0.65,
                        height: widget.size * 0.22,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: Colors.white.withValues(alpha: 0.36),
                        ),
                      ),
                    ),
                    GameStrokeText(
                      '${widget.number}',
                      fontSize: 16,
                      fillColor: Colors.white,
                      strokeColor: strokeColor,
                      strokeWidth: 3.0,
                    ),
                    if (widget.isLocked)
                      Positioned(
                        top: -2,
                        right: -2,
                        child: Container(
                          width: 17,
                          height: 17,
                          decoration: BoxDecoration(
                            color: const Color(0xFF334155),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.4),
                          ),
                          child: const Icon(
                            Icons.lock_rounded,
                            size: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SubtleGuideTrailPainter extends CustomPainter {
  final Path path;

  _SubtleGuideTrailPainter({required this.path});

  @override
  void paint(Canvas canvas, Size size) {
    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..style = PaintingStyle.fill;
    for (final metric in path.computeMetrics()) {
      double d = 16;
      while (d < metric.length - 16) {
        final t = metric.getTangentForOffset(d);
        if (t != null) {
          canvas.drawCircle(t.position, 2.5, dotPaint);
        }
        d += 18;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SubtleGuideTrailPainter oldDelegate) => false;
}
