import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/playful_bottom_nav.dart';
import 'achievements_tab.dart';
import 'case_studies_tab.dart';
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

    setState(() => _profile = updatedProfile);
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
    setState(() => _profile = updatedProfile);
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
    final updatedProfile = bonusCoins > 0
        ? _profile.copyWith(coins: _profile.coins + bonusCoins)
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

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          bonusCoins > 0
              ? 'Studi Kasus "${mission.title}" dikumpulkan! +$bonusCoins koin bonus.'
              : 'Studi Kasus "${mission.title}" berhasil diperbarui di Portofolio!',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
        onOpenStore: () => setState(() => _currentIndex = 3),
      ),
      AchievementsTab(
        profile: _profile,
        missions: _missions,
      ),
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
      body: IndexedStack(index: _currentIndex, children: tabs),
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
