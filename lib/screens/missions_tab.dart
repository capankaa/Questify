import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/arena_themes.dart';
import '../data/initial_data.dart';
import '../data/mission_expansion.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/single_theme_adventure_map.dart';
import 'mission_arena_screen.dart';

class MissionsTab extends StatefulWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final int pendingChallengesCount;
  final int claimableRewardsCount;
  final Future<void> Function(Mission mission, int earnedStars, int score)
  onCompleteLearningMission;
  final Future<void> Function(Mission mission)? onMissionFailed;
  final Future<void> Function() onResetProgress;
  final VoidCallback onEditProfile;
  final VoidCallback onSwitchCareer;
  final VoidCallback onOpenStore;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onOpenChallenges;
  final VoidCallback onOpenRewards;
  final VoidCallback onOpenDailyLogin;

  const MissionsTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.pendingChallengesCount,
    required this.claimableRewardsCount,
    required this.onCompleteLearningMission,
    this.onMissionFailed,
    required this.onResetProgress,
    required this.onEditProfile,
    required this.onSwitchCareer,
    required this.onOpenStore,
    required this.onOpenLeaderboard,
    required this.onOpenChallenges,
    required this.onOpenRewards,
    required this.onOpenDailyLogin,
  });

  @override
  State<MissionsTab> createState() => _MissionsTabState();
}

class _MissionsTabState extends State<MissionsTab> {
  final ScrollController _scrollController = ScrollController();
  Map<int, double> _levelOffsets = {};

  void _showCareerLockedNotice() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        final cardHeight = (MediaQuery.sizeOf(ctx).height * 0.48 - 40).clamp(
          260.0,
          380.0,
        );

        return Dialog(
          backgroundColor: Colors.transparent,
          child: GameChunkyCard(
            color: const Color(0xFFFFFBEB),
            borderColor: GamePalette.goldFace,
            lipColor: GamePalette.goldLip,
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              height: cardHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IllustratedCharacter(
                    characterId: widget.profile.characterId,
                    size: 76,
                  ),
                  const GameStrokeText(
                    'PERINGATAN!',
                    fontSize: 18,
                    fillColor: GamePalette.goldFace,
                    strokeColor: Color(0xFF6B3100),
                    strokeWidth: 3.2,
                  ),
                  Text(
                    'Selesaikan 5 misi pertama terlebih dahulu untuk mampir ke karier lain!',
                    textAlign: TextAlign.left,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      height: 1.45,
                      color: const Color(0xFF334155),
                    ),
                  ),
                  GameGlossyButton(
                    label: 'Mengerti',
                    onPressed: () => Navigator.of(ctx).pop(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  double? _activeNodeY;
  bool _pendingScrollToActive = true;
  CareerProfession? _lastProfession;

  @override
  void initState() {
    super.initState();
    _lastProfession = widget.profile.profession;
  }

  @override
  void didUpdateWidget(covariant MissionsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.profile.profession != _lastProfession) {
      _lastProfession = widget.profile.profession;
      _activeNodeY = null;
      _pendingScrollToActive = true;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onLevelOffsetsReady(Map<int, double> offsets) {
    _levelOffsets = offsets;
  }

  void _onActiveNodeOffsetReady(double nodeY) {
    _activeNodeY = nodeY;
    if (!_pendingScrollToActive) return;
    _pendingScrollToActive = false;

    void applyScroll() {
      if (!mounted || !_scrollController.hasClients) return;
      final viewport = _scrollController.position.viewportDimension;
      final maxScroll = _scrollController.position.maxScrollExtent;
      final centered = (nodeY - viewport * 0.56).clamp(0.0, maxScroll);
      _scrollController.jumpTo(centered);
    }

    if (_scrollController.hasClients &&
        _scrollController.position.hasContentDimensions) {
      applyScroll();
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) => applyScroll());
    }
  }

  // ignore: unused_element
  void _scrollToMyPosition() {
    if (_activeNodeY == null || !_scrollController.hasClients) return;
    final viewport = _scrollController.position.viewportDimension;
    final maxScroll = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      (_activeNodeY! - viewport * 0.56).clamp(0.0, maxScroll),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  void _jumpToLevel(int arenaIndex) {
    final target = _levelOffsets[arenaIndex];
    if (target == null || !_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    _scrollController.animateTo(
      (target - 40).clamp(0.0, maxScroll),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openMissionDetail(Mission mission, int currentLevel) async {
    final result = await Navigator.of(context).push<MissionQuizResult>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => MissionArenaScreen(
          profession: widget.profile.profession,
          mission: mission,
          characterId: widget.profile.characterId,
          currentLevel: currentLevel,
        ),
      ),
    );

    if (result != null) {
      if (result.passed) {
        await widget.onCompleteLearningMission(
          mission,
          result.stars,
          result.correctCount,
        );
      } else {
        await widget.onMissionFailed?.call(mission);
      }
    }
  }

  void _showWorldMapSheet() {
    final completedCount = widget.missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final currentLevel = InitialData.getLevelInfo(completedCount).level;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Transform.translate(
        offset: const Offset(0, 56),
        child: SizedBox(
          key: const ValueKey('world_map_popup_size'),
          height: MediaQuery.sizeOf(ctx).height * 0.9,
          child: Stack(
            key: const ValueKey('world_map_popup_stack'),
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                key: const ValueKey('world_map_content_panel'),
                width: double.infinity,
                margin: const EdgeInsets.only(top: 30),
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xFFFFC527),
                      Color(0xFFF5AA1D),
                      Color(0xFFFFDD21),
                    ],
                  ),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border(
                    top: BorderSide(color: Color(0xFF26385D), width: 3),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 5,
                          decoration: BoxDecoration(
                            color: Color(0xFF26385D),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(5, (i) {
                          final lvl = i;
                          final isCurrentLevel = lvl + 1 == currentLevel;
                          final arena = ArenaThemes.forProfession(
                            widget.profile.profession,
                            lvl,
                          );
                          final lvlMissions = widget.missions
                              .where((m) => m.arenaIndex == lvl)
                              .toList();
                          final done = lvlMissions
                              .where((m) => m.status == MissionStatus.completed)
                              .length;
                          final total = MissionExpansion.missionsPerLevel[lvl];
                          final stars = lvlMissions.fold<int>(
                            0,
                            (s, m) => s + m.stars,
                          );

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: GestureDetector(
                              onTap: () {
                                Navigator.of(ctx).pop();
                                _jumpToLevel(lvl);
                              },
                              child: Container(
                                key: isCurrentLevel
                                    ? const ValueKey('current_world_map_level')
                                    : null,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: isCurrentLevel
                                        ? const [
                                            Color(0xFF6252D3),
                                            Color(0xFF5140C9),
                                          ]
                                        : const [
                                            Color(0xFFFFFDF7),
                                            Color(0xFFFFF4D6),
                                          ],
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: isCurrentLevel
                                        ? const Color(0xFFFFFBEB)
                                        : const Color(0xFF26385D),
                                    width: isCurrentLevel ? 2.5 : 2,
                                  ),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Color(0xFF30239A),
                                      offset: Offset(0, 3),
                                      blurRadius: 0,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.asset(
                                        CareerMapStyle.forProfession(
                                          widget.profile.profession,
                                        ).levelAssets[lvl],
                                        width: 48,
                                        height: 48,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Level ${lvl + 1} • ${arena.name}',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: isCurrentLevel
                                                  ? Colors.white
                                                  : const Color(0xFF26385D),
                                            ),
                                          ),
                                          Text(
                                            '$done/$total misi selesai • $stars/${total * 3} bintang',
                                            style: GoogleFonts.poppins(
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                              color: isCurrentLevel
                                                  ? Colors.white
                                                  : const Color(0xFF5140C9),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: isCurrentLevel
                                          ? Colors.white
                                          : Color(0xFF5140C9),
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(ctx).width - 120,
                  ),
                  child: Container(
                    key: const ValueKey('world_map_popup_title'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF7A67F7), Color(0xFF5140C9)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFFBEB),
                        width: 2.5,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0xFF30239A),
                          offset: Offset(0, 4),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: const GameStrokeText(
                        'PETA PERTUALANGAN',
                        fontSize: 22,
                        fillColor: Colors.white,
                        strokeColor: Color(0xFF30239A),
                        strokeWidth: 3.5,
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Semantics(
                  label: 'Tutup peta pertualangan',
                  button: true,
                  onTap: () => Navigator.of(ctx).pop(),
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => Navigator.of(ctx).pop(),
                    child: Container(
                      key: const ValueKey('world_map_close_button'),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFF6D82C7), Color(0xFF334A82)],
                        ),
                        border: Border.all(color: Colors.white, width: 2.6),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFF1F355E),
                            offset: Offset(0, 3.5),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _mapAssetForProfession(CareerProfession p) {
    switch (p) {
      case CareerProfession.webDev:
        return 'assets/images/map_web_dev.jpg';
      case CareerProfession.mobileDev:
        return 'assets/images/map_mobile_dev.jpg';
      case CareerProfession.gameDev:
        return 'assets/images/map_gamedev_3d.jpg';
      case CareerProfession.dataAnalyst:
        return 'assets/images/map_data.jpg';
      case CareerProfession.uiux:
        return 'assets/images/map_uiux.jpg';
    }
  }

  List<Offset>? _roadCurveForProfession(CareerProfession p) {
    switch (p) {
      case CareerProfession.dataAnalyst:
        // Exact golden-rimmed constellation stone bridge centerline on map_data.jpg
        return const [
          Offset(0.49, 0.00),
          Offset(0.49, 0.16), // top circular platform
          Offset(0.36, 0.22), // upper-left bend
          Offset(0.34, 0.27), // seam entry left
          Offset(0.41, 0.31), // heading down-right
          Offset(0.54, 0.35), // crosses center
          Offset(0.68, 0.40), // wide right curve
          Offset(0.54, 0.46), // heads left
          Offset(0.33, 0.52), // mid-left wide curve
          Offset(0.40, 0.58), // turns down-right
          Offset(0.58, 0.64), // diagonal right
          Offset(0.69, 0.70), // lower-right wide curve
          Offset(0.61, 0.77), // curves down-left
          Offset(0.48, 0.85), // sweeps lower-left
          Offset(0.39, 0.93), // lower-left
          Offset(0.35, 0.975), // seam exit left
          Offset(0.34, 1.00),
        ];
      case CareerProfession.uiux:
        // Dead-center cobblestone road coordinates measured visually on map_uiux.jpg
        return const [
          Offset(0.520, 0.00),
          Offset(0.480, 0.05),
          Offset(0.510, 0.10),
          Offset(0.540, 0.15),
          Offset(0.500, 0.20),
          Offset(0.430, 0.25),
          Offset(0.430, 0.30),
          Offset(0.500, 0.35),
          Offset(0.560, 0.40),
          Offset(0.580, 0.45),
          Offset(0.530, 0.50),
          Offset(0.470, 0.55),
          Offset(0.410, 0.60),
          Offset(0.420, 0.65),
          Offset(0.470, 0.70),
          Offset(0.520, 0.75),
          Offset(0.550, 0.80),
          Offset(0.560, 0.85),
          Offset(0.550, 0.90),
          Offset(0.490, 0.95),
          Offset(0.450, 1.00),
        ];
      case CareerProfession.webDev:
        // Dead-center sky island sandy/cobblestone road on map_web_dev.jpg
        return const [
          Offset(0.540, 0.00),
          Offset(0.500, 0.05),
          Offset(0.540, 0.10),
          Offset(0.530, 0.15),
          Offset(0.480, 0.20),
          Offset(0.500, 0.25),
          Offset(0.580, 0.30),
          Offset(0.550, 0.35),
          Offset(0.460, 0.40),
          Offset(0.435, 0.45),
          Offset(0.505, 0.50),
          Offset(0.570, 0.55),
          Offset(0.600, 0.60),
          Offset(0.550, 0.65),
          Offset(0.480, 0.70),
          Offset(0.495, 0.75),
          Offset(0.540, 0.80),
          Offset(0.570, 0.85),
          Offset(0.530, 0.90),
          Offset(0.480, 0.95),
          Offset(0.460, 1.00),
        ];
      case CareerProfession.mobileDev:
        // Dead-center tropical island sand & wooden boardwalk on map_mobile_dev.jpg
        return const [
          Offset(0.520, 0.00),
          Offset(0.480, 0.05),
          Offset(0.440, 0.10),
          Offset(0.450, 0.15),
          Offset(0.520, 0.20),
          Offset(0.570, 0.25),
          Offset(0.530, 0.30),
          Offset(0.430, 0.35),
          Offset(0.400, 0.40),
          Offset(0.410, 0.45),
          Offset(0.490, 0.50),
          Offset(0.580, 0.55),
          Offset(0.610, 0.60),
          Offset(0.550, 0.65),
          Offset(0.460, 0.70),
          Offset(0.415, 0.75),
          Offset(0.430, 0.80),
          Offset(0.490, 0.85),
          Offset(0.530, 0.90),
          Offset(0.520, 0.95),
          Offset(0.490, 1.00),
        ];
      case CareerProfession.gameDev:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = widget.missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final levelInfo = InitialData.getLevelInfo(completedCount);

    final mapStyle = CareerMapStyle.forProfession(widget.profile.profession);

    return Scaffold(
      backgroundColor: mapStyle.fallbackTopColor,
      body: Stack(
        children: [
          // 1. FULL-BLEED SCROLLABLE ADVENTURE MAP with smooth fade on career switch
          TweenAnimationBuilder<double>(
            key: ValueKey('fade_${widget.profile.profession.id}'),
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            builder: (context, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const ClampingScrollPhysics(),
              child: SingleThemeAdventureMap(
                key: ValueKey('singlemap_${widget.profile.profession.id}'),
                mapAsset: _mapAssetForProfession(widget.profile.profession),
                repeatMapAsset:
                    widget.profile.profession == CareerProfession.dataAnalyst
                    ? 'assets/images/map_data_mid.jpg'
                    : null,
                repeatSrcHeightRatio:
                    widget.profile.profession == CareerProfession.dataAnalyst
                    ? 945 / 756
                    : null,
                repeatSrcTopFrac:
                    widget.profile.profession == CareerProfession.dataAnalyst
                    ? 365 / 1344
                    : null,
                repeatJoinBottomFrac:
                    widget.profile.profession == CareerProfession.dataAnalyst
                    ? 1310 / 1344
                    : null,
                repeatOverlapFrac:
                    widget.profile.profession == CareerProfession.dataAnalyst
                    ? 80 / 756
                    : null,
                roadCurve: _roadCurveForProfession(widget.profile.profession),
                missions: widget.missions,
                currentLevel: levelInfo.level,
                characterId: widget.profile.characterId,
                onLevelOffsetsReady: _onLevelOffsetsReady,
                onActiveNodeOffsetReady: _onActiveNodeOffsetReady,
                onTapMission: (mission) =>
                    _openMissionDetail(mission, levelInfo.level),
              ),
            ),
          ),

          // 2. FLOATING TOP GAME HUD BAR (Heart, Coin, XP — Figma misi style)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: GameTopHudBar(
                energy: widget.profile.energy,
                maxEnergy: UserProfile.maxEnergy,
                gems: widget.profile.gems,
                coins: widget.profile.coins,
                xp: widget.profile.leaderboardPoints,
              ),
            ),
          ),

          // 3. FLOATING LEFT 3D GLASSMORPH ICONS (Peta, Ganti Profesi)
          Positioned(
            left: 6,
            top: MediaQuery.of(context).padding.top + 66,
            child: Column(
              children: [
                _FloatingGlassIcon(
                  asset: 'assets/images/misi/float_map.png',
                  size: 72,
                  semanticLabel: 'Buka peta dunia',
                  onTap: _showWorldMapSheet,
                ),
                const SizedBox(height: 10),
                _FloatingGlassIcon(
                  asset: 'assets/images/misi/float_switch.png',
                  size: 70,
                  semanticLabel: 'Ganti profesi',
                  onTap: () {
                    if (levelInfo.level < 2) {
                      _showCareerLockedNotice();
                      return;
                    }
                    widget.onSwitchCareer();
                  },
                ),
              ],
            ),
          ),

          // 4. FLOATING RIGHT 3D GLASSMORPH ICONS (Ranking, Shop, Login Harian)
          Positioned(
            right: 6,
            top: MediaQuery.of(context).padding.top + 66,
            child: Column(
              children: [
                _FloatingGlassIcon(
                  asset: 'assets/images/misi/float_rank.png',
                  size: 72,
                  semanticLabel: 'Buka papan peringkat',
                  onTap: widget.onOpenLeaderboard,
                ),
                const SizedBox(height: 10),
                _FloatingGlassIcon(
                  asset: 'assets/images/misi/float_shop.png',
                  size: 84,
                  semanticLabel: 'Buka toko hero',
                  onTap: widget.onOpenStore,
                ),
                const SizedBox(height: 10),
                _FloatingGlassIcon(
                  asset: 'assets/images/misi/float_daily.png',
                  size: 72,
                  semanticLabel: 'Buka login harian',
                  onTap: widget.onOpenDailyLogin,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FloatingGlassIcon extends StatefulWidget {
  final String asset;
  final double size;
  final String semanticLabel;
  final VoidCallback onTap;

  const _FloatingGlassIcon({
    required this.asset,
    required this.size,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  State<_FloatingGlassIcon> createState() => _FloatingGlassIconState();
}

class _FloatingGlassIconState extends State<_FloatingGlassIcon> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      onTap: widget.onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) {
            setState(() => _pressed = false);
            widget.onTap();
          },
          onTapCancel: () => setState(() => _pressed = false),
          child: AnimatedScale(
            scale: _pressed ? 0.88 : 1.0,
            duration: const Duration(milliseconds: 110),
            curve: Curves.easeOutCubic,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Subtle dark silhouette shadow for separation on bright maps
                Transform.translate(
                  offset: const Offset(0, 3),
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 4.5, sigmaY: 4.5),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.mode(
                        const Color(0xFF0A1426).withValues(alpha: 0.48),
                        BlendMode.srcIn,
                      ),
                      child: Image.asset(
                        widget.asset,
                        width: widget.size,
                        height: widget.size,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.low,
                      ),
                    ),
                  ),
                ),
                // Soft white outer glow following the icon's exact silhouette
                ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 7.5, sigmaY: 7.5),
                  child: ColorFiltered(
                    colorFilter: ColorFilter.mode(
                      Colors.white.withValues(alpha: 0.78),
                      BlendMode.srcIn,
                    ),
                    child: Image.asset(
                      widget.asset,
                      width: widget.size,
                      height: widget.size,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.low,
                    ),
                  ),
                ),
                // Crisp 3D icon on top
                Image.asset(
                  widget.asset,
                  width: widget.size,
                  height: widget.size,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
