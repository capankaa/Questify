import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/arena_themes.dart';
import '../data/initial_data.dart';
import '../data/mission_expansion.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/skill_map_path.dart';
import 'mission_arena_screen.dart';

class MissionsTab extends StatefulWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final int pendingChallengesCount;
  final int claimableRewardsCount;
  final Future<void> Function(Mission mission, int earnedStars, int score)
  onCompleteLearningMission;
  final Future<void> Function() onResetProgress;
  final VoidCallback onEditProfile;
  final VoidCallback onSwitchCareer;
  final VoidCallback onOpenStore;
  final VoidCallback onOpenLeaderboard;
  final VoidCallback onOpenChallenges;
  final VoidCallback onOpenRewards;
  final VoidCallback onLogout;

  const MissionsTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.pendingChallengesCount,
    required this.claimableRewardsCount,
    required this.onCompleteLearningMission,
    required this.onResetProgress,
    required this.onEditProfile,
    required this.onSwitchCareer,
    required this.onOpenStore,
    required this.onOpenLeaderboard,
    required this.onOpenChallenges,
    required this.onOpenRewards,
    required this.onLogout,
  });

  @override
  State<MissionsTab> createState() => _MissionsTabState();
}

class _MissionsTabState extends State<MissionsTab> {
  final ScrollController _scrollController = ScrollController();
  Map<int, double> _levelOffsets = {};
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

    if (result != null && result.passed) {
      await widget.onCompleteLearningMission(
        mission,
        result.stars,
        result.correctCount,
      );
    }
  }

  void _showWorldMapSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.9,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF1F3B6E), Color(0xFF0E1D3B)],
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(color: GamePalette.navyRim, width: 3),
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
                      color: Colors.white30,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const GameStrokeText(
                    'PETA PETUALANGAN (5 LEVEL)',
                    fontSize: 18,
                    fillColor: Color(0xFFFFF59D),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '1 Arena • 45 Misi • 10 Soal/Misi',
                    style: GoogleFonts.poppins(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GameGlossyButton.purple(
                    label:
                        'GANTI / MAMPIR KARIER (${widget.profile.profession.badgeLabel})',
                    icon: Icons.swap_horiz_rounded,
                    fontSize: 13,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      if (widget.missions
                              .where((m) => m.status == MissionStatus.completed)
                              .length <
                          5) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Selesaikan Level 1 (5 misi) terlebih dahulu untuk mampir ke karier lain!',
                            ),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                        return;
                      }
                      widget.onSwitchCareer();
                    },
                  ),
                  const SizedBox(height: 10),
                  ...List.generate(5, (i) {
                    final lvl = i;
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
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [arena.hillColor, arena.hillDarkColor],
                            ),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [
                              BoxShadow(
                                color: GamePalette.navyOutline,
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
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Level ${lvl + 1} • ${arena.name}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      '$done/$total misi selesai • $stars/${total * 3} bintang',
                                      style: GoogleFonts.poppins(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFFFFF59D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.arrow_forward_ios_rounded,
                                color: Colors.white,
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
      ),
    );
  }

  void _showSettingsSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        decoration: const BoxDecoration(
          color: Color(0xFFF0F8FF),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          border: Border(top: BorderSide(color: GamePalette.navyRim, width: 3)),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GameStrokeText(
                'PENGATURAN',
                fontSize: 20,
                fillColor: GamePalette.skyPlusFace,
                strokeColor: Colors.white,
                strokeWidth: 4,
              ),
              const SizedBox(height: 16),
              GameGlossyButton.purple(
                label: 'Edit Profil & Ganti Profesi',
                icon: Icons.edit_rounded,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  widget.onEditProfile();
                },
              ),
              const SizedBox(height: 10),
              GameGlossyButton.gold(
                label: 'Reset Progres Misi (Demo)',
                icon: Icons.restart_alt_rounded,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  await widget.onResetProgress();
                },
              ),
              const SizedBox(height: 10),
              GameGlossyButton.coral(
                label: 'Keluar Akun',
                icon: Icons.logout_rounded,
                onPressed: () {
                  Navigator.of(ctx).pop();
                  widget.onLogout();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showTipsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: GameChunkyCard(
          color: const Color(0xFFFFFBEB),
          borderColor: GamePalette.goldFace,
          lipColor: GamePalette.goldLip,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IllustratedCharacter(
                characterId: widget.profile.characterId,
                size: 76,
              ),
              const SizedBox(height: 10),
              const GameStrokeText(
                'TIPS PETUALANGAN!',
                fontSize: 18,
                fillColor: GamePalette.goldFace,
                strokeColor: Color(0xFF6B3100),
                strokeWidth: 3.2,
              ),
              const SizedBox(height: 10),
              Text(
                '• Tiap misi berisi materi seru + 10 soal kuis!\n'
                '• Skor ≥90% dapat 3 bintang emas & bonus permata.\n'
                '• Selesaikan misi untuk buka tantangan Skenario & Temukan Kesalahan.\n'
                '• Klaim koin di tab REWARD untuk membuka semua karakter lucu!',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  height: 1.45,
                  color: const Color(0xFF334155),
                ),
              ),
              const SizedBox(height: 16),
              GameGlossyButton(
                label: 'Siap Berpetualang!',
                onPressed: () => Navigator.of(ctx).pop(),
              ),
            ],
          ),
        ),
      ),
    );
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
              physics: const BouncingScrollPhysics(),
              child: SkillMapPath(
                key: ValueKey('skillmap_${widget.profile.profession.id}'),
                profession: widget.profile.profession,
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

          // 2. FLOATING TOP GAME HUD BAR (Energy, Gems, Coins with + buttons)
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
                onTapEnergy: _showTipsDialog,
                onTapGems: widget.onOpenRewards,
                onTapCoins: widget.onOpenStore,
              ),
            ),
          ),

          // 3. FLOATING LEFT SIDE BUTTONS (MAP, Progress, Quick Challenge)
          Positioned(
            left: 8,
            top: MediaQuery.of(context).padding.top + 62,
            child: Column(
              children: [
                GameSideButton(
                  size: 52,
                  label: 'MAP',
                  semanticLabel: 'Buka peta dunia',
                  bgColors: const [Color(0xFF5EC2FF), Color(0xFF1D62B8)],
                  ringColor: const Color(0xFFE0F7FF),
                  icon: const Icon(
                    Icons.map_rounded,
                    color: GamePalette.navyDeep,
                    size: 26,
                  ),
                  onTap: _showWorldMapSheet,
                ),
                const SizedBox(height: 12),
                GameSideButton(
                  size: 48,
                  label: widget.profile.profession.badgeLabel,
                  semanticLabel: 'Ganti profesi',
                  shape: GameSideButtonShape.roundedSquare,
                  bgColors: levelInfo.level >= 2
                      ? const [Color(0xFFEC4899), Color(0xFF9D174D)]
                      : const [Color(0xFF94A3B8), Color(0xFF475569)],
                  ringColor: const Color(0xFFFFE4E6),
                  icon: Icon(
                    levelInfo.level >= 2
                        ? Icons.swap_horiz_rounded
                        : Icons.lock_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  onTap: () {
                    if (levelInfo.level < 2) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Selesaikan Level 1 (5 misi) terlebih dahulu untuk mampir ke karier lain!',
                          ),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }
                    widget.onSwitchCareer();
                  },
                ),
                const SizedBox(height: 12),
                GameSideButton(
                  size: 46,
                  label: 'LV.${levelInfo.level}',
                  semanticLabel:
                      'Kembali ke posisi misi, level ${levelInfo.level}',
                  bgColors: const [Color(0xFF7B5CFF), Color(0xFF4324A8)],
                  icon: Text(
                    '$completedCount',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  onTap: _scrollToMyPosition,
                ),
                const SizedBox(height: 12),
                GameSideButton(
                  size: 48,
                  label: 'RANK',
                  semanticLabel: 'Buka papan peringkat',
                  bgColors: const [
                    GamePalette.goldBright,
                    GamePalette.goldFace,
                  ],
                  ringColor: const Color(0xFFFFFBEB),
                  icon: const Icon(
                    Icons.leaderboard_rounded,
                    color: Color(0xFF4B2500),
                    size: 24,
                  ),
                  onTap: widget.onOpenLeaderboard,
                ),
                const SizedBox(height: 12),
                GameSideButton(
                  size: 48,
                  label: 'SHOP',
                  semanticLabel: 'Buka toko hero',
                  shape: GameSideButtonShape.roundedSquare,
                  bgColors: const [
                    GamePalette.eventPurpleTop,
                    GamePalette.eventPurpleBot,
                  ],
                  ringColor: const Color(0xFFE9D5FF),
                  icon: const Icon(
                    Icons.storefront_rounded,
                    color: Colors.white,
                    size: 24,
                  ),
                  onTap: widget.onOpenStore,
                ),
              ],
            ),
          ),

          // 4. FLOATING RIGHT SIDE BUTTONS (Settings, Megaphone, EVENT, REWARD)
          Positioned(
            right: 8,
            top: MediaQuery.of(context).padding.top + 62,
            child: Column(
              children: [
                GameSideButton(
                  size: 44,
                  label: 'SETELAN',
                  semanticLabel: 'Buka pengaturan',
                  shape: GameSideButtonShape.roundedSquare,
                  bgColors: const [Color(0xFF526685), Color(0xFF1E293B)],
                  ringColor: const Color(0xFFE2E8F0),
                  icon: const Icon(
                    Icons.settings_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  onTap: _showSettingsSheet,
                ),
                const SizedBox(height: 10),
                GameSideButton(
                  size: 44,
                  label: 'TIPS',
                  semanticLabel: 'Buka tips petualangan',
                  bgColors: const [GamePalette.coralTop, GamePalette.coralFace],
                  ringColor: const Color(0xFFFFE4E6),
                  icon: const Icon(
                    Icons.campaign_rounded,
                    color: GamePalette.navyDeep,
                    size: 23,
                  ),
                  onTap: _showTipsDialog,
                ),
                const SizedBox(height: 12),
                GameSideButton(
                  size: 50,
                  label: 'KASUS',
                  semanticLabel: 'Buka kasus dan tantangan',
                  shape: GameSideButtonShape.roundedSquare,
                  bgColors: const [Color(0xFF9F7AFF), Color(0xFF5A2BE0)],
                  badgeText: widget.pendingChallengesCount > 0
                      ? '${widget.pendingChallengesCount}'
                      : null,
                  icon: const Icon(
                    Icons.psychology_rounded,
                    color: Colors.white,
                    size: 25,
                  ),
                  onTap: widget.onOpenChallenges,
                ),
                const SizedBox(height: 12),
                GameSideButton(
                  size: 50,
                  label: 'REWARD',
                  semanticLabel: 'Buka hadiah',
                  shape: GameSideButtonShape.roundedSquare,
                  bgColors: const [Color(0xFFFFB74D), Color(0xFFEA580C)],
                  badgeText: widget.claimableRewardsCount > 0
                      ? '${widget.claimableRewardsCount}'
                      : null,
                  badgeColor: const Color(0xFF22C55E),
                  icon: const Icon(
                    Icons.card_giftcard_rounded,
                    color: GamePalette.navyDeep,
                    size: 24,
                  ),
                  onTap: widget.onOpenRewards,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
