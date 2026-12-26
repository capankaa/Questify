import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/arena_themes.dart';
import '../data/mission_expansion.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import 'game_ui.dart';
import 'illustrated_character.dart';
import 'level_atmosphere_overlay.dart';

/// Full-bleed winding Adventure Map displaying 1 Arena with 5 distinct themed
/// Levels climbing from Level 1 (5 misi) at the bottom up to Level 5 (13 misi)
/// at the top sky castle (total 45 circular glossy nodes with 3 stars under),
/// rendered in the exact clean 2D flat-vector style of the loading screen.
class SkillMapPath extends StatefulWidget {
  final CareerProfession profession;
  final List<Mission> missions;
  final int currentLevel;
  final int characterId;
  final ValueChanged<Mission> onTapMission;
  final ValueChanged<Map<int, double>>? onLevelOffsetsReady;
  final ValueChanged<double>? onActiveNodeOffsetReady;

  const SkillMapPath({
    super.key,
    this.profession = CareerProfession.webDev,
    required this.missions,
    required this.currentLevel,
    required this.characterId,
    required this.onTapMission,
    this.onLevelOffsetsReady,
    this.onActiveNodeOffsetReady,
  });

  @override
  State<SkillMapPath> createState() => _SkillMapPathState();
}

class _SkillMapPathState extends State<SkillMapPath>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _bounceAnim;

  static const double _nodeStepY = 104.0;
  static const double _levelHeaderSpace = 112.0;
  static const double _levelBottomPadding = 76.0;
  static const double _summitHeaderHeight = 220.0;
  static const double _blendOverlap = 210.0;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
    _bounceAnim = Tween<double>(begin: 0, end: -7).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  double _heightForLevel(int missionCount) {
    return _levelHeaderSpace + (missionCount * _nodeStepY) + _levelBottomPadding;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.missions.isEmpty) return const SizedBox.shrink();

    // Group missions by level (arenaIndex 0..4)
    final missionsByLevel = <int, List<Mission>>{};
    for (final m in widget.missions) {
      missionsByLevel.putIfAbsent(m.arenaIndex.clamp(0, 4), () => []).add(m);
    }
    for (final list in missionsByLevel.values) {
      list.sort((a, b) => a.order.compareTo(b.order));
    }

    // Compute vertical band tops from top (Level 5, arenaIndex 4) to bottom (Level 1, arenaIndex 0)
    // Reserve generous Summit Peak area at the very top above Mission 45!
    final bandTops = <int, double>{};
    final bandHeights = <int, double>{};
    double cursorY = _summitHeaderHeight;

    for (var lvl = 4; lvl >= 0; lvl--) {
      final count = (missionsByLevel[lvl]?.length ??
          MissionExpansion.missionsPerLevel[lvl]);
      final h = _heightForLevel(count);
      bandTops[lvl] = cursorY;
      bandHeights[lvl] = h;
      cursorY += h;
    }
    final totalHeight = cursorY + 130.0; // space for floating bottom navbar

    // Report level offsets for MAP quick-jump sheet
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onLevelOffsetsReady?.call(Map<int, double>.from(bandTops));
    });

    final mapStyle = CareerMapStyle.forProfession(widget.profession);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final centerX = width / 2;
        final maxSwing = (width * mapStyle.pathSwingRatio).clamp(48.0, 102.0);
        const nodeDiameter = 60.0;

        // Calculate every mission node's position in top-to-bottom order
        final allNodes = <_PositionedNode>[];
        double? activeNodeY;
        for (var lvl = 4; lvl >= 0; lvl--) {
          final list = missionsByLevel[lvl] ?? const <Mission>[];
          final reversed = list.reversed.toList();
          final top = bandTops[lvl]!;
          for (var i = 0; i < reversed.length; i++) {
            final mission = reversed[i];
            final wave = math.sin(
              (mission.order * mapStyle.pathFrequency) +
                  (lvl * 0.8) +
                  (widget.profession.index * 1.1),
            );
            final x = centerX + (wave * maxSwing);
            final y = top + _levelHeaderSpace + (i * _nodeStepY) + 30.0;
            allNodes.add(_PositionedNode(mission: mission, point: Offset(x, y)));
            if (mission.status == MissionStatus.active) {
              activeNodeY = y;
            }
          }
        }

        if (activeNodeY != null) {
          final targetY = activeNodeY;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onActiveNodeOffsetReady?.call(targetY);
          });
        }

        return SizedBox(
          width: width,
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Career-specific fallback gradient behind top/bottom edges
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        mapStyle.fallbackTopColor,
                        mapStyle.fallbackBottomColor,
                      ],
                    ),
                  ),
                ),
              ),

              // 5 Stacked crisp illustrated level bands with smooth double-feathered overlaps (zero hard seams!)
              for (var lvl = 0; lvl <= 4; lvl++)
                _buildBiomeBackground(
                  arena: ArenaThemes.forProfession(widget.profession, lvl),
                  mapStyle: mapStyle,
                  top: lvl == 4 ? 0.0 : bandTops[lvl]! - (_blendOverlap * 0.45),
                  height: (lvl == 4
                          ? bandHeights[lvl]! + bandTops[lvl]!
                          : bandHeights[lvl]!) +
                      (lvl == 0
                          ? (_blendOverlap * 0.45) + 140.0
                          : _blendOverlap * 0.90),
                  width: width,
                  fadeTop: lvl != 4,
                  fadeBottom: lvl != 0,
                  levelIdx: lvl,
                ),

              // ONE continuous, seamless Time-of-Day atmosphere gradient across the entire map
              // (eliminates any horizontal color seam between levels!)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: const [0.0, 0.22, 0.48, 0.74, 1.0],
                        colors: [
                          const Color(0xFF1E1B4B).withValues(alpha: 0.36), // Summit Starlight
                          const Color(0xFF6366F1).withValues(alpha: 0.16), // Dusk
                          const Color(0xFFF59E0B).withValues(alpha: 0.10), // Golden Hour
                          const Color(0xFF38BDF8).withValues(alpha: 0.04), // Crisp Midday
                          const Color(0xFFFFFFFF).withValues(alpha: 0.08), // Morning Dew
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // Grand Summit Peak landmark right above Mission 45!
              _buildSummitPeak(
                width: width,
                arena: ArenaThemes.forProfession(widget.profession, 4),
              ),

              // Career-styled winding path connecting all 45 nodes
              Positioned.fill(
                child: CustomPaint(
                  painter: _AdventureTrailPainter(
                    nodes: allNodes,
                    mapStyle: mapStyle,
                  ),
                ),
              ),

              // Floating Level Theme Gate Banners (Level 1..5)
              for (var lvl = 4; lvl >= 0; lvl--)
                _buildLevelBanner(
                  arena: ArenaThemes.forProfession(widget.profession, lvl),
                  levelNumber: lvl + 1,
                  missionCount: missionsByLevel[lvl]?.length ??
                      MissionExpansion.missionsPerLevel[lvl],
                  completedCount: (missionsByLevel[lvl] ?? const [])
                      .where((m) => m.status == MissionStatus.completed)
                      .length,
                  top: bandTops[lvl]! + 16,
                ),

              // 45 Glossy 3D Mission Nodes (unique color & shape per career!) + 3 Stars
              for (final item in allNodes)
                _buildMissionNode(
                  item: item,
                  mapStyle: mapStyle,
                  maxWidth: width,
                  nodeSize: nodeDiameter,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummitPeak({
    required double width,
    required ArenaTheme arena,
  }) {
    final peakCompleted = widget.missions.isNotEmpty &&
        widget.missions.last.status == MissionStatus.completed;

    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      height: _summitHeaderHeight + 40,
      child: IgnorePointer(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // Soft golden-violet summit sky glow behind the final peak
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.2),
                    radius: 0.9,
                    colors: [
                      const Color(0xFFFFF59D).withValues(alpha: 0.42),
                      arena.accentColor.withValues(alpha: 0.20),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Crisp castle silhouette crowning the summit (matches splash screen!)
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              height: 132,
              child: Opacity(
                opacity: 0.34,
                child: Image.asset(
                  'assets/images/splash/castle.png',
                  fit: BoxFit.cover,
                  alignment: Alignment.bottomCenter,
                  filterQuality: FilterQuality.high,
                ),
              ),
            ),
            // Floating Summit Trophy / Crown Banner right above Mission 45
            Positioned(
              top: 76,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(
                        center: Alignment(-0.3, -0.3),
                        colors: [
                          Color(0xFFFFFBEB),
                          GamePalette.goldBright,
                          GamePalette.goldFace,
                        ],
                      ),
                      border: Border.all(color: Colors.white, width: 3.2),
                      boxShadow: [
                        BoxShadow(
                          color: GamePalette.goldBright.withValues(alpha: 0.65),
                          blurRadius: 22,
                          spreadRadius: 4,
                        ),
                        const BoxShadow(
                          color: GamePalette.goldLip,
                          offset: Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Icon(
                      peakCompleted
                          ? Icons.workspace_premium_rounded
                          : Icons.flag_rounded,
                      color: const Color(0xFF6B3100),
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                      ),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: GamePalette.goldBright,
                        width: 2.2,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: GamePalette.navyOutline,
                          offset: Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: const GameStrokeText(
                      '★ PUNCAK JUARA • MISI 45 ★',
                      fontSize: 12.5,
                      fillColor: GamePalette.goldBright,
                      strokeColor: Color(0xFF0F172A),
                      strokeWidth: 2.6,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBiomeBackground({
    required ArenaTheme arena,
    required CareerMapStyle mapStyle,
    required double top,
    required double height,
    required double width,
    required bool fadeTop,
    required bool fadeBottom,
    required int levelIdx,
  }) {
    final safeIdx = levelIdx.clamp(0, mapStyle.levelAssets.length - 1);
    final assetPath = mapStyle.levelAssets[safeIdx];
    final tileHeight = (width * (16 / 9)).clamp(620.0, 900.0);
    final segmentCount = (height / (tileHeight * 0.78)).ceil().clamp(1, 5);

    // Build seamless vertical overlapping segments (NEVER repeatY hard tiling!)
    Widget stackedArt = Stack(
      fit: StackFit.expand,
      children: [
        for (var s = 0; s < segmentCount; s++)
          Positioned(
            left: 0,
            right: 0,
            top: s * (tileHeight * 0.78),
            height: tileHeight,
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback: (rect) {
                return LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    s == 0 ? Colors.white : Colors.transparent,
                    Colors.white,
                    Colors.white,
                    s == segmentCount - 1 ? Colors.white : Colors.transparent,
                  ],
                  stops: [
                    0.0,
                    s == 0 ? 0.0 : 0.22,
                    s == segmentCount - 1 ? 1.0 : 0.78,
                    1.0,
                  ],
                ).createShader(rect);
              },
              child: Transform.flip(
                flipX: (levelIdx + s).isOdd,
                child: Image.asset(
                  assetPath,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, _, _) =>
                      Container(color: arena.groundColor),
                ),
              ),
            ),
          ),
      ],
    );

    final Widget featheredBand = (fadeTop || fadeBottom)
        ? ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) {
              return LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  fadeTop ? Colors.transparent : Colors.white,
                  Colors.white,
                  Colors.white,
                  fadeBottom ? Colors.transparent : Colors.white,
                ],
                stops: [
                  0.0,
                  fadeTop ? 0.14 : 0.0,
                  fadeBottom ? 0.86 : 1.0,
                  1.0,
                ],
              ).createShader(rect);
            },
            child: stackedArt,
          )
        : stackedArt;

    return Positioned(
      left: 0,
      top: top,
      width: width,
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          featheredBand,
          LevelAtmosphereOverlay(
            levelIndex: safeIdx,
            accentColor: arena.accentColor,
            seed: widget.profession.index + 1,
          ),
        ],
      ),
    );
  }

  Widget _buildLevelBanner({
    required ArenaTheme arena,
    required int levelNumber,
    required int missionCount,
    required int completedCount,
    required double top,
  }) {
    final isDone = completedCount >= missionCount && missionCount > 0;
    return Positioned(
      left: 62,
      right: 62,
      top: top,
      child: Center(
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                arena.hillColor,
                arena.accentColor,
                arena.hillDarkColor,
              ],
            ),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isDone ? GamePalette.goldBright : Colors.white,
              width: 2.6,
            ),
            boxShadow: [
              BoxShadow(
                color: GamePalette.navyOutline.withValues(alpha: 0.65),
                offset: const Offset(0, 4),
                blurRadius: 0,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    center: Alignment(-0.3, -0.3),
                    colors: [
                      Color(0xFFFFF59D),
                      GamePalette.goldFace,
                      GamePalette.goldLip,
                    ],
                  ),
                  border: Border.all(color: Colors.white, width: 1.8),
                ),
                child: Icon(arena.icon, size: 17, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LEVEL $levelNumber • ${_zoneTagFor(levelNumber)} • $completedCount/$missionCount MISI',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 9.0,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.35,
                        color: const Color(0xFFFFF59D),
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      arena.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        shadows: const [
                          Shadow(
                            color: Colors.black54,
                            offset: Offset(0, 1.5),
                            blurRadius: 1,
                          ),
                        ],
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

  String _zoneTagFor(int levelNumber) {
    return switch (levelNumber) {
      1 => 'PAGI CERAH',
      2 => 'SIANG SEGAR',
      3 => 'SORE EMAS',
      4 => 'SENJA AJAIB',
      _ => 'PUNCAK BINTANG',
    };
  }

  Widget _buildMissionNode({
    required _PositionedNode item,
    required CareerMapStyle mapStyle,
    required double maxWidth,
    required double nodeSize,
  }) {
    final mission = item.mission;
    final point = item.point;
    final isLocked = mission.status == MissionStatus.locked;
    final isActive = mission.status == MissionStatus.active;
    final isCompleted = mission.status == MissionStatus.completed;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Bouncing Chibi Hero + playful "PLAY" sign on active node (just like reference image!)
        if (isActive)
          AnimatedBuilder(
            animation: _bounceAnim,
            builder: (context, child) {
              final placeRight = point.dx < maxWidth * 0.52;
              return Positioned(
                left: placeRight
                    ? point.dx + nodeSize * 0.46
                    : (point.dx - nodeSize * 0.46 - 58).clamp(8.0, maxWidth - 68),
                top: point.dy - 40 + _bounceAnim.value,
                child: child!,
              );
            },
            child: IgnorePointer(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IllustratedCharacter(
                    characterId: widget.characterId,
                    level: mission.level,
                    size: 52,
                  ),
                  Transform.rotate(
                    angle: -0.08,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF66B2), Color(0xFF9333EA)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: GamePalette.goldBright,
                          width: 1.8,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: GamePalette.navyOutline,
                            offset: Offset(0, 2.5),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: const GameStrokeText(
                        'PLAY!',
                        fontSize: 9.5,
                        fillColor: Color(0xFFFFF566),
                        strokeColor: Color(0xFF3B0764),
                        strokeWidth: 2.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Glossy 3D Mission Button styled uniquely per career
        Positioned(
          left: point.dx - nodeSize / 2,
          top: point.dy - nodeSize / 2,
          child: _GlossyCircularNode(
            size: nodeSize,
            number: mission.missionNumber,
            mapStyle: mapStyle,
            isLocked: isLocked,
            isActive: isActive,
            isCompleted: isCompleted,
            onTap: isLocked ? null : () => widget.onTapMission(mission),
          ),
        ),

        // 3 Golden/Empty Glossy Stars tucked neatly UNDERNEATH each circular node
        Positioned(
          left: point.dx - 32,
          top: point.dy + nodeSize / 2 - 4,
          width: 64,
          child: Center(
            child: GameNodeStars(
              stars: isCompleted ? mission.stars.clamp(1, 3) : 0,
              starSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

class _PositionedNode {
  final Mission mission;
  final Offset point;

  const _PositionedNode({required this.mission, required this.point});
}

class _GlossyCircularNode extends StatefulWidget {
  final double size;
  final int number;
  final CareerMapStyle mapStyle;
  final bool isLocked;
  final bool isActive;
  final bool isCompleted;
  final VoidCallback? onTap;

  const _GlossyCircularNode({
    required this.size,
    required this.number,
    required this.mapStyle,
    required this.isLocked,
    required this.isActive,
    required this.isCompleted,
    this.onTap,
  });

  @override
  State<_GlossyCircularNode> createState() => _GlossyCircularNodeState();
}

class _GlossyCircularNodeState extends State<_GlossyCircularNode> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final style = widget.mapStyle;
    final topColor = widget.isLocked
        ? const Color(0xFF94A3B8)
        : widget.isActive
        ? Color.lerp(style.nodeTopColor, Colors.white, 0.22)!
        : style.nodeTopColor;
    final midColor = widget.isLocked
        ? const Color(0xFF64748B)
        : style.nodeMidColor;
    final lipColor = widget.isLocked
        ? const Color(0xFF334155)
        : style.nodeLipColor;
    final borderRadius = BorderRadius.circular(
      style.nodeRadiusFactor >= 0.99
          ? 999
          : (widget.size * 0.42 * style.nodeRadiusFactor + 6),
    );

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
        scale: _pressed ? 0.90 : 1.0,
        duration: const Duration(milliseconds: 95),
        child: SizedBox(
          width: widget.size,
          height: widget.size * 0.84 + 8,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              // Active golden glowing aura
              if (widget.isActive)
                Positioned(
                  top: -2,
                  child: Container(
                    width: widget.size + 4,
                    height: widget.size * 0.84 + 8,
                    decoration: BoxDecoration(
                      borderRadius: borderRadius,
                      boxShadow: [
                        BoxShadow(
                          color: GamePalette.goldBright.withValues(alpha: 0.72),
                          blurRadius: 16,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),

              // 3D cylindrical/chip bottom lip
              Positioned(
                top: 7,
                child: Container(
                  width: widget.size,
                  height: widget.size * 0.78,
                  decoration: BoxDecoration(
                    color: lipColor,
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: GamePalette.navyOutline,
                      width: 2.2,
                    ),
                  ),
                ),
              ),

              // Top glossy node face
              Container(
                width: widget.size,
                height: widget.size * 0.78,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [topColor, midColor],
                  ),
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: widget.isActive
                        ? GamePalette.goldBright
                        : Colors.white,
                    width: widget.isActive ? 2.8 : 2.1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Specular gloss oval on top half
                    Positioned(
                      top: 3,
                      child: Container(
                        width: widget.size * 0.68,
                        height: widget.size * 0.22,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(999),
                          color: Colors.white.withValues(alpha: 0.34),
                        ),
                      ),
                    ),
                    widget.isLocked
                        ? const Icon(
                            Icons.lock_rounded,
                            size: 20,
                            color: Colors.white,
                          )
                        : GameStrokeText(
                            '${widget.number}',
                            fontSize: 19,
                            fillColor: Colors.white,
                            strokeColor: style.nodeStrokeColor,
                            strokeWidth: 3.4,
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

class _AdventureTrailPainter extends CustomPainter {
  final List<_PositionedNode> nodes;
  final CareerMapStyle mapStyle;

  _AdventureTrailPainter({required this.nodes, required this.mapStyle});

  @override
  void paint(Canvas canvas, Size size) {
    if (nodes.length < 2) return;

    final shadowPaint = Paint()
      ..color = mapStyle.roadShadowColor.withValues(alpha: 0.28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final roadPaint = Paint()
      ..color = mapStyle.roadBaseColor.withValues(alpha: 0.72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dotPaint = Paint()
      ..color = mapStyle.roadDashColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    final fullPath = Path()..moveTo(nodes.first.point.dx, nodes.first.point.dy);
    for (var i = 0; i < nodes.length - 1; i++) {
      final p0 = nodes[i].point;
      final p1 = nodes[i + 1].point;
      final midY = (p0.dy + p1.dy) / 2;
      fullPath.cubicTo(p0.dx, midY, p1.dx, midY, p1.dx, p1.dy);
    }

    canvas.drawPath(fullPath, shadowPaint);
    canvas.drawPath(fullPath, roadPaint);

    // Subtle soft stepping pebbles along the winding adventure trail
    for (final metric in fullPath.computeMetrics()) {
      double dist = 14;
      while (dist < metric.length - 10) {
        final tangent = metric.getTangentForOffset(dist);
        if (tangent != null) {
          canvas.drawCircle(tangent.position, 2.8, dotPaint);
        }
        dist += 18;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _AdventureTrailPainter oldDelegate) {
    return oldDelegate.nodes.length != nodes.length ||
        oldDelegate.mapStyle.roadBaseColor != mapStyle.roadBaseColor;
  }
}
