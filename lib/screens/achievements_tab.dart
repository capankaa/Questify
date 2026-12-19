import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';
import '../widgets/illustrated_character.dart';

class _AchievementSpec {
  final String title;
  final String description;
  final IconData icon;
  final int current;
  final int target;
  final int rewardCoins;

  const _AchievementSpec({
    required this.title,
    required this.description,
    required this.icon,
    required this.current,
    required this.target,
    required this.rewardCoins,
  });

  bool get unlocked => current >= target;
  double get progress => target == 0 ? 1.0 : (current / target).clamp(0.0, 1.0);
}

class AchievementsTab extends StatelessWidget {
  final UserProfile profile;
  final List<Mission> missions;

  const AchievementsTab({
    super.key,
    required this.profile,
    required this.missions,
  });

  List<_AchievementSpec> _buildAchievements() {
    final completedMissions = missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final submittedChallenges = missions
        .where((m) => m.partOrder == 1 && m.isCaseStudySubmitted)
        .length;
    final ownedHeroes = profile.unlockedCharacterIds.length;
    final totalHeroes = InitialData.characterOptions.length;

    return [
      _AchievementSpec(
        title: 'Langkah Pertama',
        description: 'Selesaikan 1 misi pertama',
        icon: Icons.flag_rounded,
        current: completedMissions,
        target: 1,
        rewardCoins: 50,
      ),
      _AchievementSpec(
        title: 'Penjelajah Muda',
        description: 'Selesaikan 3 misi di peta',
        icon: Icons.explore_rounded,
        current: completedMissions,
        target: 3,
        rewardCoins: 75,
      ),
      _AchievementSpec(
        title: 'Penakluk Arena',
        description: 'Selesaikan 8 misi di peta',
        icon: Icons.shield_rounded,
        current: completedMissions,
        target: 8,
        rewardCoins: 120,
      ),
      _AchievementSpec(
        title: 'Master Questify',
        description: 'Tamatkan semua ${missions.length} misi',
        icon: Icons.workspace_premium_rounded,
        current: completedMissions,
        target: missions.isEmpty ? 15 : missions.length,
        rewardCoins: 250,
      ),
      _AchievementSpec(
        title: 'Problem Solver',
        description: 'Kumpulkan 1 challenge',
        icon: Icons.emoji_events_rounded,
        current: submittedChallenges,
        target: 1,
        rewardCoins: 80,
      ),
      _AchievementSpec(
        title: 'Kolektor Hero',
        description: 'Buka minimal 2 karakter',
        icon: Icons.groups_rounded,
        current: ownedHeroes,
        target: 2,
        rewardCoins: 100,
      ),
      _AchievementSpec(
        title: 'Skuad Lengkap',
        description: 'Buka semua $totalHeroes karakter',
        icon: Icons.auto_awesome_rounded,
        current: ownedHeroes,
        target: totalHeroes,
        rewardCoins: 300,
      ),
      _AchievementSpec(
        title: 'Sultan Koin',
        description: 'Kumpulkan 200+ koin',
        icon: Icons.monetization_on_rounded,
        current: profile.coins,
        target: 200,
        rewardCoins: 60,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final achievements = _buildAchievements();
    final unlockedCount = achievements.where((a) => a.unlocked).length;
    final ratio = unlockedCount / achievements.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 114),
          children: [
            // Hero Header Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppColors.skyGradient,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.65),
                  width: 2,
                ),
                boxShadow: [
                  const BoxShadow(
                    color: Color(0xFF3A1E9B),
                    offset: Offset(0, 5),
                    blurRadius: 0,
                  ),
                  BoxShadow(
                    color: AppColors.violet.withValues(alpha: 0.24),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: IllustratedCharacter(
                          characterId: profile.characterId,
                          size: 52,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Achievements',
                              style: GoogleFonts.fredoka(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.24),
                                    offset: const Offset(0, 2),
                                    blurRadius: 0,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$unlockedCount/${achievements.length} Lencana Terbuka',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFCD21D),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2.2),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0xFFB45309),
                              offset: Offset(0, 3),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.military_tech_rounded,
                          size: 26,
                          color: Color(0xFF78350F),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 10,
                      backgroundColor: Colors.white.withValues(alpha: 0.28),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFFFF566),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.90,
              ),
              itemCount: achievements.length,
              itemBuilder: (context, index) =>
                  _AchievementCard(spec: achievements[index]),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final _AchievementSpec spec;

  const _AchievementCard({required this.spec});

  @override
  Widget build(BuildContext context) {
    final unlocked = spec.unlocked;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: AppTheme.clayCard(
        color: unlocked ? const Color(0xFFFFFBEB) : AppColors.card,
        borderColor: unlocked ? const Color(0xFFF59E0B) : AppColors.border,
        lipColor: unlocked ? const Color(0xFFD97706) : const Color(0xFFC5D5F5),
        radius: 20,
        borderWidth: unlocked ? 2.2 : 1.5,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: unlocked
                    ? const [Color(0xFFFFF566), Color(0xFFF59E0B)]
                    : const [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
              ),
              border: Border.all(
                color: unlocked ? Colors.white : const Color(0xFF94A3B8),
                width: 2.5,
              ),
              boxShadow: unlocked
                  ? const [
                      BoxShadow(
                        color: Color(0xFFB45309),
                        offset: Offset(0, 3),
                        blurRadius: 0,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              spec.icon,
              size: 26,
              color: unlocked
                  ? const Color(0xFF78350F)
                  : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            spec.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.outfit(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: unlocked ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            spec.description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textSecondary,
              height: 1.25,
            ),
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: spec.progress,
              minHeight: 7,
              backgroundColor: const Color(0xFFE2E8F0),
              valueColor: AlwaysStoppedAnimation<Color>(
                unlocked ? const Color(0xFF16A34A) : AppColors.violet,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            unlocked
                ? 'Terbuka ✓'
                : '${spec.current.clamp(0, spec.target)}/${spec.target}',
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              color: unlocked ? AppColors.greenText : AppColors.violet,
            ),
          ),
        ],
      ),
    );
  }
}
