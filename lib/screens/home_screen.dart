import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/achievement_banner.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/playful_bottom_nav.dart';
import 'achievements_tab.dart';
import 'case_studies_tab.dart';
import 'leaderboard_tab.dart';
import 'mission_detail_sheet.dart';
import 'missions_tab.dart';
import 'profile_edit_sheet.dart';
import 'store_tab.dart';

class HomeScreen extends StatefulWidget {
  final UserProfile initialProfile;

  const HomeScreen({super.key, required this.initialProfile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();

  int _currentIndex = 1; // Default tab: Misi (hero center tile)
  bool _isLoading = true;
  late UserProfile _profile;
  List<Mission> _missions = [];

  @override
  void initState() {
    super.initState();
    _profile = widget.initialProfile;
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final missions = await _storage.loadMissions(
      profession: _profile.profession,
    );
    if (!mounted) return;
    setState(() {
      _missions = missions;
      _isLoading = false;
    });
  }

  Future<void> _openEditProfile() async {
    final updated = await showModalBottomSheet<UserProfile>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ProfileEditSheet(currentProfile: _profile),
    );

    if (updated == null) return;
    final professionChanged = updated.profession != _profile.profession;

    await _storage.saveProfile(updated);
    final missions = professionChanged
        ? await _storage.loadMissions(profession: updated.profession)
        : _missions;

    if (!mounted) return;
    setState(() {
      _profile = updated;
      _missions = missions;
    });
  }

  Future<void> _handleCompleteLearningMission(Mission mission) async {
    final updated = List<Mission>.from(_missions);
    final idx = updated.indexWhere((m) => m.id == mission.id);
    if (idx == -1) return;

    updated[idx] = updated[idx].copyWith(status: MissionStatus.completed);

    if (idx + 1 < updated.length &&
        updated[idx + 1].status == MissionStatus.locked) {
      updated[idx + 1] = updated[idx + 1].copyWith(
        status: MissionStatus.active,
      );
    }

    final coinsEarned = mission.xpReward;
    final updatedProfile = _profile.copyWith(
      coins: _profile.coins + coinsEarned,
      leaderboardPoints: _profile.leaderboardPoints + mission.xpReward,
    );

    await _storage.saveMissions(updated, profession: _profile.profession);
    await _storage.saveProfile(updatedProfile);
    if (!mounted) return;

    final completedCount = updated
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final newLevel = InitialData.getLevelInfo(completedCount).level;

    final previousProfile = _profile;
    final previousMissions = List<Mission>.from(_missions);

    setState(() {
      _missions = updated;
      _profile = updatedProfile;
    });

    _notifyNewlyUnlockedAchievements(
      oldProfile: previousProfile,
      oldMissions: previousMissions,
      newProfile: updatedProfile,
      newMissions: updated,
    );

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LevelUpDialog(
        newLevel: newLevel,
        characterId: _profile.characterId,
        xpEarned: mission.xpReward,
        completedCount: completedCount,
      ),
    );
  }

  Future<void> _handleBuyCharacter(CharacterOption option) async {
    if (_profile.isCharacterUnlocked(option.id)) {
      await _handleEquipCharacter(option.id);
      return;
    }

    if (_profile.coins < option.price) {
      final shortage = option.price - _profile.coins;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Koin kurang $shortage lagi! Selesaikan misi di peta untuk kumpulkan koin.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final updatedUnlocked = [
      ..._profile.unlockedCharacterIds,
      option.id,
    ];
    final updatedProfile = _profile.copyWith(
      coins: _profile.coins - option.price,
      unlockedCharacterIds: updatedUnlocked,
      characterId: option.id,
    );

    await _storage.saveProfile(updatedProfile);
    if (!mounted) return;

    final previousProfile = _profile;
    setState(() => _profile = updatedProfile);
    _notifyNewlyUnlockedAchievements(
      oldProfile: previousProfile,
      oldMissions: _missions,
      newProfile: updatedProfile,
      newMissions: _missions,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${option.name} berhasil dibeli & langsung dipakai!'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleEquipCharacter(int characterId) async {
    if (!_profile.isCharacterUnlocked(characterId)) return;
    final updatedProfile = _profile.copyWith(characterId: characterId);
    await _storage.saveProfile(updatedProfile);
    if (!mounted) return;
    final previousProfile = _profile;
    setState(() => _profile = updatedProfile);
    _notifyNewlyUnlockedAchievements(
      oldProfile: previousProfile,
      oldMissions: _missions,
      newProfile: updatedProfile,
      newMissions: _missions,
    );
  }

  Future<void> _handleSubmitCaseStudy(
    Mission mission,
    MissionSubmissionResult result,
  ) async {
    final updated = List<Mission>.from(_missions);
    final idx = updated.indexWhere((m) => m.id == mission.id);
    if (idx == -1) return;

    final alreadySubmitted = updated[idx].isCaseStudySubmitted;
    updated[idx] = updated[idx].copyWith(
      checkedRequirements: result.checkedRequirements,
      submissionUrl: result.submissionUrl,
      processNotes: result.processNotes,
      completedAt: DateTime.now(),
    );

    final bonusCoins = alreadySubmitted ? 0 : 50;
    final bonusPoints = alreadySubmitted ? 0 : 100;
    final updatedProfile = bonusCoins > 0
        ? _profile.copyWith(
            coins: _profile.coins + bonusCoins,
            leaderboardPoints: _profile.leaderboardPoints + bonusPoints,
          )
        : _profile;

    await _storage.saveMissions(updated, profession: _profile.profession);
    if (bonusCoins > 0) {
      await _storage.saveProfile(updatedProfile);
    }
    if (!mounted) return;

    final previousProfile = _profile;
    final previousMissions = List<Mission>.from(_missions);

    setState(() {
      _missions = updated;
      _profile = updatedProfile;
    });

    _notifyNewlyUnlockedAchievements(
      oldProfile: previousProfile,
      oldMissions: previousMissions,
      newProfile: updatedProfile,
      newMissions: updated,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          bonusCoins > 0
              ? 'Studi Kasus "${mission.title}" dikumpulkan! +$bonusCoins koin & +$bonusPoints poin leaderboard.'
              : 'Studi Kasus "${mission.title}" berhasil diperbarui di Portofolio!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _notifyNewlyUnlockedAchievements({
    required UserProfile oldProfile,
    required List<Mission> oldMissions,
    required UserProfile newProfile,
    required List<Mission> newMissions,
  }) {
    final oldCompleted = oldMissions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final newCompleted = newMissions
        .where((m) => m.status == MissionStatus.completed)
        .length;

    final oldChallenges = oldMissions
        .where((m) => m.partOrder == 1 && m.isCaseStudySubmitted)
        .length;
    final newChallenges = newMissions
        .where((m) => m.partOrder == 1 && m.isCaseStudySubmitted)
        .length;

    final oldHeroes = oldProfile.unlockedCharacterIds.length;
    final newHeroes = newProfile.unlockedCharacterIds.length;
    final totalMissions = newMissions.isEmpty ? 15 : newMissions.length;

    final checks = [
      (
        title: 'Langkah Pertama',
        description: 'Selesaikan 1 misi pertama',
        icon: Icons.flag_rounded,
        wasUnlocked: oldCompleted >= 1,
        isUnlocked: newCompleted >= 1,
      ),
      (
        title: 'Penjelajah Muda',
        description: 'Selesaikan 3 misi di peta',
        icon: Icons.explore_rounded,
        wasUnlocked: oldCompleted >= 3,
        isUnlocked: newCompleted >= 3,
      ),
      (
        title: 'Penakluk Arena',
        description: 'Selesaikan 8 misi di peta',
        icon: Icons.shield_rounded,
        wasUnlocked: oldCompleted >= 8,
        isUnlocked: newCompleted >= 8,
      ),
      (
        title: 'Master Questify',
        description: 'Tamatkan semua $totalMissions misi',
        icon: Icons.workspace_premium_rounded,
        wasUnlocked: oldCompleted >= totalMissions,
        isUnlocked: newCompleted >= totalMissions,
      ),
      (
        title: 'Problem Solver',
        description: 'Kumpulkan 1 challenge',
        icon: Icons.emoji_events_rounded,
        wasUnlocked: oldChallenges >= 1,
        isUnlocked: newChallenges >= 1,
      ),
      (
        title: 'Kolektor Hero',
        description: 'Buka minimal 2 karakter',
        icon: Icons.groups_rounded,
        wasUnlocked: oldHeroes >= 2,
        isUnlocked: newHeroes >= 2,
      ),
    ];

    for (final item in checks) {
      if (!item.wasUnlocked && item.isUnlocked) {
        showAchievementBanner(
          context,
          title: item.title,
          description: item.description,
          icon: item.icon,
        );
      }
    }
  }

  Future<void> _handleResetProgress() async {
    final reset = await _storage.resetMissions(profession: _profile.profession);
    if (!mounted) return;
    setState(() {
      _missions = reset;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Progres misi berhasil direset ke Lv. 1.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.indigo)),
      );
    }

    final tabs = [
      CaseStudiesTab(
        profile: _profile,
        missions: _missions,
        onCompleteMission: _handleSubmitCaseStudy,
      ),
      MissionsTab(
        profile: _profile,
        missions: _missions,
        onCompleteLearningMission: _handleCompleteLearningMission,
        onResetProgress: _handleResetProgress,
        onEditProfile: _openEditProfile,
        onOpenStore: () => setState(() => _currentIndex = 4),
      ),
      AchievementsTab(
        profile: _profile,
        missions: _missions,
      ),
      LeaderboardTab(profile: _profile),
      StoreTab(
        profile: _profile,
        onBuyCharacter: _handleBuyCharacter,
        onEquipCharacter: _handleEquipCharacter,
      ),
    ];

    final pendingCaseStudies = _missions
        .where(
          (m) =>
              m.partOrder == 1 &&
              m.status != MissionStatus.locked &&
              !m.isCaseStudySubmitted,
        )
        .length;

    final affordableNewHeroes = InitialData.characterOptions
        .where(
          (c) =>
              !_profile.isCharacterUnlocked(c.id) && _profile.coins >= c.price,
        )
        .length;

    return Scaffold(
      extendBody: true,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0.0, 0.025),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: offsetAnimation,
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_currentIndex),
          child: tabs[_currentIndex],
        ),
      ),
      bottomNavigationBar: PlayfulBottomNav(
        currentIndex: _currentIndex,
        onTap: (idx) => setState(() => _currentIndex = idx),
        items: [
          PlayfulNavItem(
            icon: Icons.emoji_events_outlined,
            activeIcon: Icons.emoji_events_rounded,
            label: 'Challenges',
            activeColor: AppColors.gold,
            imageAsset: 'assets/images/nav/nav_challenges.png',
            badgeCount: pendingCaseStudies,
          ),
          const PlayfulNavItem(
            icon: Icons.map_outlined,
            activeIcon: Icons.map_rounded,
            label: 'Misi',
            activeColor: AppColors.gold,
            imageAsset: 'assets/images/nav/nav_misi.png',
          ),
          const PlayfulNavItem(
            icon: Icons.military_tech_outlined,
            activeIcon: Icons.military_tech_rounded,
            label: 'Achieve',
            activeColor: AppColors.gold,
            imageAsset: 'assets/images/nav/nav_achievement.png',
          ),
          const PlayfulNavItem(
            icon: Icons.leaderboard_outlined,
            activeIcon: Icons.leaderboard_rounded,
            label: 'Rank',
            activeColor: AppColors.gold,
          ),
          PlayfulNavItem(
            icon: Icons.storefront_outlined,
            activeIcon: Icons.storefront_rounded,
            label: 'Shop',
            activeColor: AppColors.gold,
            imageAsset: 'assets/images/nav/nav_shop.png',
            badgeCount: affordableNewHeroes,
          ),
        ],
      ),
    );
  }
}
