import 'package:flutter/material.dart';

import '../data/challenge_data.dart';
import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../widgets/daily_login_dialog.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/playful_bottom_nav.dart';
import '../widgets/shop_popup_dialog.dart';
import 'achievements_tab.dart';
import 'auth_screen.dart';
import 'career_select_screen.dart';
import 'case_studies_tab.dart';
import 'leaderboard_tab.dart';
import 'mission_detail_sheet.dart';
import 'missions_tab.dart';
import 'profile_edit_sheet.dart';
import 'profile_tab.dart';

class HomeScreen extends StatefulWidget {
  final UserProfile initialProfile;

  const HomeScreen({super.key, required this.initialProfile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final StorageService _storage = StorageService();

  int _currentIndex = 0; // Default: Misi (Adventure Map)
  bool _isLoading = true;
  late UserProfile _profile;
  List<Mission> _missions = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _profile = widget.initialProfile;
    _loadInitialData();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _storage.saveProfile(_profile);
      if (_missions.isNotEmpty) {
        _storage.saveMissions(_missions, profession: _profile.profession);
      }
    }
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
    _checkDailyLoginReward();
  }

  Future<void> _checkDailyLoginReward() async {
    final state = await _storage.loadDailyLoginState();
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => DailyLoginDialog(
        currentDay: state.currentDay,
        canClaimToday: state.canClaimToday,
        onClaim: () async {
          final reward = DailyLoginDialog.rewards[state.currentDay - 1];
          final updatedProfile = _profile.copyWith(
            coins: _profile.coins + reward,
          );
          await _storage.claimDailyLoginReward(state.currentDay);
          await _storage.saveProfile(updatedProfile);
          if (!mounted) return;
          setState(() => _profile = updatedProfile);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Hadiah Login Hari ${state.currentDay} diklaim! +$reward koin.',
              ),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
      ),
    );
  }

  Future<void> _openCareerSwitcher() async {
    final updated = await Navigator.of(context).push<UserProfile>(
      PageRouteBuilder<UserProfile>(
        pageBuilder: (_, _, _) => CareerSelectScreen(
          profile: _profile,
          isSwitchingMode: true,
        ),
        transitionDuration: const Duration(milliseconds: 300),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.06),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
    if (updated == null) return;

    final missions = await _storage.loadMissions(
      profession: updated.profession,
    );
    if (!mounted) return;
    setState(() {
      _profile = updated;
      _missions = missions;
      _currentIndex = 0; // Jump smoothly straight to the map tab
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Sekarang kamu di arena ${updated.profession.title}! Progres karier lain tetap tersimpan.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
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

  Future<void> _handleCompleteLearningMission(
    Mission mission,
    int earnedStars,
    int score,
  ) async {
    final updated = List<Mission>.from(_missions);
    final idx = updated.indexWhere((m) => m.id == mission.id);
    if (idx == -1) return;

    final wasAlreadyCompleted =
        updated[idx].status == MissionStatus.completed;
    final bestStars = earnedStars > updated[idx].stars
        ? earnedStars
        : updated[idx].stars;

    updated[idx] = updated[idx].copyWith(
      status: MissionStatus.completed,
      stars: bestStars,
      completedAt: DateTime.now(),
    );

    if (idx + 1 < updated.length &&
        updated[idx + 1].status == MissionStatus.locked) {
      updated[idx + 1] = updated[idx + 1].copyWith(
        status: MissionStatus.active,
      );
    }

    final coinsEarned = wasAlreadyCompleted ? 25 : mission.xpReward;
    final gemsEarned = wasAlreadyCompleted ? 1 : earnedStars * 2;
    final updatedProfile = _profile.copyWith(
      coins: _profile.coins + coinsEarned,
      gems: _profile.gems + gemsEarned,
      leaderboardPoints: _profile.leaderboardPoints + mission.xpReward,
    );

    await _storage.saveMissions(updated, profession: _profile.profession);
    await _storage.saveProfile(updatedProfile);
    if (!mounted) return;

    final completedCount = updated
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final newLevel = InitialData.getLevelInfo(completedCount).level;

    setState(() {
      _missions = updated;
      _profile = updatedProfile;
    });

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => LevelUpDialog(
        newLevel: newLevel,
        characterId: _profile.characterId,
        xpEarned: coinsEarned,
        completedCount: completedCount,
      ),
    );
  }

  Future<void> _handleCompleteChallenge(
    String challengeId,
    int coins,
    int gems,
  ) async {
    if (_profile.isChallengeCompleted(challengeId)) return;
    final updatedProfile = _profile.copyWith(
      coins: _profile.coins + coins,
      gems: _profile.gems + gems,
      completedChallengeIds: [..._profile.completedChallengeIds, challengeId],
    );
    await _storage.saveProfile(updatedProfile);
    if (!mounted) return;
    setState(() => _profile = updatedProfile);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Mantap! Challenge selesai! +$coins koin & +$gems permata 🎉'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleClaimReward(String achievementId, int coins) async {
    if (_profile.isAchievementClaimed(achievementId)) return;
    final updatedProfile = _profile.copyWith(
      coins: _profile.coins + coins,
      claimedAchievementIds: [..._profile.claimedAchievementIds, achievementId],
    );
    await _storage.saveProfile(updatedProfile);
    if (!mounted) return;
    setState(() => _profile = updatedProfile);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Hore! +$coins koin berhasil diklaim! Gunakan untuk unlock karakter 🪙'),
        behavior: SnackBarBehavior.floating,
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
            'Koin kurang $shortage lagi! Klaim hadiah di tab REWARD atau selesaikan misi!',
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

    setState(() => _profile = updatedProfile);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${option.name} berhasil dibuka & langsung dipakai! 🎉'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleEquipCharacter(int characterId) async {
    if (!_profile.isCharacterUnlocked(characterId)) return;
    final updatedProfile = _profile.copyWith(characterId: characterId);
    await _storage.saveProfile(updatedProfile);
    if (!mounted) return;
    setState(() => _profile = updatedProfile);
  }

  // ignore: unused_element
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
    setState(() {
      _missions = updated;
      _profile = updatedProfile;
    });
  }

  void _openLeaderboardPopup() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return FractionallySizedBox(
          heightFactor: 0.94,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: LeaderboardTab(
              profile: _profile,
              missions: _missions,
              onClose: () => Navigator.of(sheetCtx).pop(),
            ),
          ),
        );
      },
    );
  }

  void _openStorePopup() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.62),
      builder: (dialogCtx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return ShopPopupDialog(
              profile: _profile,
              onBuyCharacter: (option) async {
                await _handleBuyCharacter(option);
                if (context.mounted) setDialogState(() {});
              },
              onEquipCharacter: (id) async {
                await _handleEquipCharacter(id);
                if (context.mounted) setDialogState(() {});
              },
            );
          },
        );
      },
    );
  }

  Future<void> _handleResetProgress() async {
    final reset = await _storage.resetMissions(profession: _profile.profession);
    if (!mounted) return;
    setState(() => _missions = reset);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Progres misi direset ke Misi 1 (Level 1).'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _handleLogout() async {
    await _storage.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF152542),
        body: Center(
          child: CircularProgressIndicator(color: GamePalette.goldBright),
        ),
      );
    }

    final completedMissionsCount = _missions
        .where((m) => m.status == MissionStatus.completed)
        .length;

    final allScenarios = ChallengeData.scenariosFor(_profile.profession);
    final allMistakes = ChallengeData.findMistakesFor(_profile.profession);
    final pendingChallenges =
        allScenarios
            .where(
              (s) =>
                  completedMissionsCount >= s.requiredCompletedMissions &&
                  !_profile.isChallengeCompleted(s.id),
            )
            .length +
        allMistakes
            .where(
              (f) =>
                  completedMissionsCount >= f.requiredCompletedMissions &&
                  !_profile.isChallengeCompleted(f.id),
            )
            .length;

    final achievements = buildAchievementsList(
      profile: _profile,
      missions: _missions,
    );
    final claimableRewards = achievements
        .where((a) => a.unlocked && !_profile.isAchievementClaimed(a.id))
        .length;

    final tabs = [
      MissionsTab(
        profile: _profile,
        missions: _missions,
        pendingChallengesCount: pendingChallenges,
        claimableRewardsCount: claimableRewards,
        onCompleteLearningMission: _handleCompleteLearningMission,
        onResetProgress: _handleResetProgress,
        onEditProfile: _openEditProfile,
        onOpenStore: _openStorePopup,
        onOpenLeaderboard: _openLeaderboardPopup,
        onSwitchCareer: _openCareerSwitcher,
        onOpenChallenges: () => setState(() => _currentIndex = 1),
        onOpenRewards: () => setState(() => _currentIndex = 2),
        onLogout: _handleLogout,
      ),
      CaseStudiesTab(
        profile: _profile,
        missions: _missions,
        onCompleteChallenge: _handleCompleteChallenge,
      ),
      AchievementsTab(
        profile: _profile,
        missions: _missions,
        onClaimReward: _handleClaimReward,
        onOpenCharacters: _openStorePopup,
      ),
      ProfileTab(
        profile: _profile,
        missions: _missions,
        onOpenStore: _openStorePopup,
        onEditProfile: _openEditProfile,
        onSwitchCareer: _openCareerSwitcher,
        onResetProgress: _handleResetProgress,
        onLogout: _handleLogout,
      ),
    ];

    final safeIndex = _currentIndex.clamp(0, tabs.length - 1);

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
          key: ValueKey<int>(safeIndex),
          child: tabs[safeIndex],
        ),
      ),
      bottomNavigationBar: PlayfulBottomNav(
        currentIndex: safeIndex,
        onTap: (idx) => setState(() => _currentIndex = idx),
        items: [
          const PlayfulNavItem(
            icon: Icons.map_outlined,
            activeIcon: Icons.map_rounded,
            label: 'Misi',
            activeColor: GamePalette.goldBright,
            imageAsset: 'assets/images/nav/nav_misi.png',
          ),
          const PlayfulNavItem(
            icon: Icons.psychology_outlined,
            activeIcon: Icons.psychology_rounded,
            label: 'Challenge',
            activeColor: GamePalette.eventPurpleTop,
            imageAsset: 'assets/images/nav/nav_challenges.png',
          ),
          const PlayfulNavItem(
            icon: Icons.emoji_events_outlined,
            activeIcon: Icons.emoji_events_rounded,
            label: 'Reward',
            activeColor: GamePalette.newOrangeTop,
            imageAsset: 'assets/images/nav/nav_achievement.png',
          ),
          PlayfulNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profil',
            activeColor: GamePalette.tealTop,
            customIcon: IllustratedCharacter(
              characterId: _profile.characterId,
              size: 48,
            ),
          ),
        ],
      ),
    );
  }
}