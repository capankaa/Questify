import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/postmortem_item.dart';
import '../models/user_profile.dart';
import '../services/storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/level_up_dialog.dart';
import '../widgets/playful_bottom_nav.dart';
import 'case_studies_tab.dart';
import 'evaluation_tab.dart';
import 'mission_detail_sheet.dart';
import 'missions_tab.dart';
import 'onboarding_screen.dart';
import 'portfolio_tab.dart';
import 'profile_edit_sheet.dart';

class HomeScreen extends StatefulWidget {
  final UserProfile initialProfile;

  const HomeScreen({super.key, required this.initialProfile});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();

  int _currentIndex = 0;
  bool _isLoading = true;
  late UserProfile _profile;
  List<Mission> _missions = [];
  List<PostmortemItem> _postmortems = [];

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
    final postmortems = await _storage.loadPostmortems();
    if (!mounted) return;
    setState(() {
      _missions = missions;
      _postmortems = postmortems;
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

    await _storage.saveMissions(updated, profession: _profile.profession);
    if (!mounted) return;

    final completedCount = updated
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final newLevel = InitialData.getLevelInfo(completedCount).level;

    setState(() {
      _missions = updated;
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

  Future<void> _handleSubmitCaseStudy(
    Mission mission,
    MissionSubmissionResult result,
  ) async {
    final updated = List<Mission>.from(_missions);
    final idx = updated.indexWhere((m) => m.id == mission.id);
    if (idx == -1) return;

    updated[idx] = updated[idx].copyWith(
      checkedRequirements: result.checkedRequirements,
      submissionUrl: result.submissionUrl,
      processNotes: result.processNotes,
      completedAt: DateTime.now(),
    );

    await _storage.saveMissions(updated, profession: _profile.profession);
    if (!mounted) return;

    setState(() {
      _missions = updated;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Studi Kasus "${mission.title}" berhasil dikumpulkan ke Portofolio!',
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

  Future<void> _handleLogout() async {
    await _storage.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    );
  }

  Future<void> _handleAddPostmortem(PostmortemItem item) async {
    final updated = [item, ..._postmortems];
    await _storage.savePostmortems(updated);
    if (!mounted) return;
    setState(() {
      _postmortems = updated;
    });
  }

  Future<void> _handleToggleUpvote(String id) async {
    final updated = _postmortems.map((item) {
      if (item.id != id) return item;
      final nextUpvoted = !item.isUpvoted;
      return item.copyWith(
        isUpvoted: nextUpvoted,
        upvotes: nextUpvoted
            ? item.upvotes + 1
            : (item.upvotes - 1).clamp(0, 999999),
      );
    }).toList();

    await _storage.savePostmortems(updated);
    if (!mounted) return;
    setState(() {
      _postmortems = updated;
    });
  }

  Future<void> _handleToggleBookmark(String id) async {
    final updated = _postmortems.map((item) {
      if (item.id != id) return item;
      return item.copyWith(isBookmarked: !item.isBookmarked);
    }).toList();

    await _storage.savePostmortems(updated);
    if (!mounted) return;
    setState(() {
      _postmortems = updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.indigo)),
      );
    }

    final tabs = [
      MissionsTab(
        profile: _profile,
        missions: _missions,
        onCompleteLearningMission: _handleCompleteLearningMission,
        onResetProgress: _handleResetProgress,
        onEditProfile: _openEditProfile,
      ),
      CaseStudiesTab(
        profile: _profile,
        missions: _missions,
        onCompleteMission: _handleSubmitCaseStudy,
      ),
      EvaluationTab(
        items: _postmortems,
        onAddPostmortem: _handleAddPostmortem,
        onToggleUpvote: _handleToggleUpvote,
        onToggleBookmark: _handleToggleBookmark,
      ),
      PortfolioTab(
        profile: _profile,
        missions: _missions,
        postmortems: _postmortems,
        onGoToMissions: () => setState(() => _currentIndex = 0),
        onEditProfile: _openEditProfile,
        onLogout: _handleLogout,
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

    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _currentIndex, children: tabs),
      bottomNavigationBar: PlayfulBottomNav(
        currentIndex: _currentIndex,
        onTap: (idx) => setState(() => _currentIndex = idx),
        items: [
          const PlayfulNavItem(
            icon: Icons.map_outlined,
            activeIcon: Icons.map_rounded,
            label: 'Misi',
            activeColor: Color(0xFF16A34A),
          ),
          PlayfulNavItem(
            icon: Icons.assignment_outlined,
            activeIcon: Icons.assignment_rounded,
            label: 'Studi Kasus',
            activeColor: AppColors.indigo,
            badgeCount: pendingCaseStudies,
          ),
          const PlayfulNavItem(
            icon: Icons.fact_check_outlined,
            activeIcon: Icons.fact_check_rounded,
            label: 'Evaluasi',
            activeColor: Color(0xFFEA580C),
          ),
          const PlayfulNavItem(
            icon: Icons.work_outline_rounded,
            activeIcon: Icons.work_rounded,
            label: 'Portofolio',
            activeColor: Color(0xFFD97706),
          ),
        ],
      ),
    );
  }
}
