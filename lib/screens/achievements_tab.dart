import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/certificate_dialog.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

class AchievementSpec {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int current;
  final int target;
  final int rewardCoins;

  const AchievementSpec({
    required this.id,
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

List<AchievementSpec> buildAchievementsList({
  required UserProfile profile,
  required List<Mission> missions,
}) {
  final completedMissions = missions
      .where((m) => m.status == MissionStatus.completed)
      .length;
  final totalStars = missions.fold<int>(0, (s, m) => s + m.stars);
  final completedChallenges = profile.completedChallengeIds.length;
  final ownedHeroes = profile.unlockedCharacterIds.length;
  final totalHeroes = InitialData.characterOptions.length;

  return [
    AchievementSpec(
      id: 'ach_starter',
      title: 'Petualang Baru',
      description: 'Mulai petualangan & masuk ke Arena!',
      icon: Icons.rocket_launch_rounded,
      current: 1,
      target: 1,
      rewardCoins: 60,
    ),
    AchievementSpec(
      id: 'ach_first_mission',
      title: 'Langkah Pertama',
      description: 'Selesaikan 1 misi pertama',
      icon: Icons.flag_rounded,
      current: completedMissions,
      target: 1,
      rewardCoins: 80,
    ),
    AchievementSpec(
      id: 'ach_lv1',
      title: 'Juara Lembah',
      description: 'Tamatkan 5 misi Level 1',
      icon: Icons.park_rounded,
      current: completedMissions,
      target: 5,
      rewardCoins: 150,
    ),
    AchievementSpec(
      id: 'ach_stars',
      title: 'Pemburu Bintang',
      description: 'Kumpulkan 15 bintang misi',
      icon: Icons.star_rounded,
      current: totalStars,
      target: 15,
      rewardCoins: 120,
    ),
    AchievementSpec(
      id: 'ach_challenge',
      title: 'Detektif Kasus',
      description: 'Selesaikan 1 Challenge',
      icon: Icons.psychology_rounded,
      current: completedChallenges,
      target: 1,
      rewardCoins: 100,
    ),
    AchievementSpec(
      id: 'ach_collector',
      title: 'Kolektor Hero',
      description: 'Buka minimal 2 karakter',
      icon: Icons.groups_rounded,
      current: ownedHeroes,
      target: 2,
      rewardCoins: 120,
    ),
    AchievementSpec(
      id: 'ach_squad',
      title: 'Skuad Lengkap',
      description: 'Buka semua $totalHeroes karakter',
      icon: Icons.auto_awesome_rounded,
      current: ownedHeroes,
      target: totalHeroes,
      rewardCoins: 350,
    ),
    AchievementSpec(
      id: 'ach_master',
      title: 'Master Questify',
      description: 'Tamatkan seluruh ${missions.length} misi',
      icon: Icons.workspace_premium_rounded,
      current: completedMissions,
      target: missions.isEmpty ? 45 : missions.length,
      rewardCoins: 500,
    ),
  ];
}

/// Reward Hub: badges, achievements, claimable coins (for unlocking characters),
/// and shareable certificates!
class AchievementsTab extends StatelessWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final Future<void> Function(String achievementId, int coins) onClaimReward;
  final VoidCallback onOpenCharacters;

  const AchievementsTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.onClaimReward,
    required this.onOpenCharacters,
  });

  void _openCertificate(BuildContext context, AchievementSpec spec) {
    final completedMissions = missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final totalStars = missions.fold<int>(0, (s, m) => s + m.stars);

    showDialog<void>(
      context: context,
      builder: (_) => CertificateDialog(
        profile: profile,
        badgeTitle: spec.title,
        badgeDescription: spec.description,
        badgeIcon: spec.icon,
        totalMissionsDone: completedMissions,
        totalStars: totalStars,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final achievements = buildAchievementsList(
      profile: profile,
      missions: missions,
    );
    final unlockedCount = achievements.where((a) => a.unlocked).length;
    final claimableCount = achievements
        .where((a) => a.unlocked && !profile.isAchievementClaimed(a.id))
        .length;
    final ratio = achievements.isEmpty
        ? 0.0
        : unlockedCount / achievements.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFFFA000),
              Color(0xFFFFC107),
              Color(0xFFFFF3C4),
              Color(0xFFFFFBF0),
            ],
            stops: [0.0, 0.20, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              GameTopHudBar(
                energy: profile.energy,
                maxEnergy: UserProfile.maxEnergy,
                gems: profile.gems,
                coins: profile.coins,
                onTapCoins: onOpenCharacters,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 118),
                  children: [
                    // Treasure Header Banner
                    GameChunkyCard(
                      color: const Color(0xFF152542),
                      borderColor: GamePalette.goldBright,
                      lipColor: GamePalette.navyOutline,
                      borderWidth: 2.8,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              IllustratedCharacter(
                                characterId: profile.characterId,
                                size: 58,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const GameStrokeText(
                                      'REWARD & BADGE!',
                                      fontSize: 18.5,
                                      fillColor: GamePalette.goldBright,
                                      strokeColor: GamePalette.navyOutline,
                                      textAlign: TextAlign.left,
                                    ),
                                    Text(
                                      '$unlockedCount/${achievements.length} terbuka • $claimableCount hadiah siap diklaim!',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white.withValues(
                                          alpha: 0.9,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 11,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                GamePalette.goldBright,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          GameGlossyButton.gold(
                            label: 'Tukar Koin → Unlock Karakter',
                            icon: Icons.storefront_rounded,
                            fontSize: 13,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            onPressed: onOpenCharacters,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.72,
                          ),
                      itemCount: achievements.length,
                      itemBuilder: (context, index) {
                        final spec = achievements[index];
                        final claimed = profile.isAchievementClaimed(spec.id);
                        return _RewardBadgeCard(
                          spec: spec,
                          claimed: claimed,
                          onClaim: () =>
                              onClaimReward(spec.id, spec.rewardCoins),
                          onCertificate: () => _openCertificate(context, spec),
                        );
                      },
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

class _RewardBadgeCard extends StatelessWidget {
  final AchievementSpec spec;
  final bool claimed;
  final VoidCallback onClaim;
  final VoidCallback onCertificate;

  const _RewardBadgeCard({
    required this.spec,
    required this.claimed,
    required this.onClaim,
    required this.onCertificate,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = spec.unlocked;

    return GameChunkyCard(
      color: unlocked ? const Color(0xFFFFFEF5) : Colors.white,
      borderColor: unlocked
          ? (claimed ? GamePalette.greenFace : GamePalette.goldFace)
          : const Color(0xFFCBD5E1),
      lipColor: unlocked
          ? (claimed ? GamePalette.greenLip : GamePalette.goldLip)
          : const Color(0xFF94A3B8),
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: unlocked
                    ? const [GamePalette.goldBright, GamePalette.goldFace]
                    : const [Color(0xFFE2E8F0), Color(0xFFCBD5E1)],
              ),
              border: Border.all(
                color: unlocked ? Colors.white : const Color(0xFF94A3B8),
                width: 2.5,
              ),
              boxShadow: unlocked
                  ? const [
                      BoxShadow(
                        color: GamePalette.goldLip,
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
                  ? const Color(0xFF6B3100)
                  : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            spec.title,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: unlocked ? GamePalette.navyDeep : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            spec.description,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF475569),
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
                unlocked ? GamePalette.greenFace : GamePalette.skyPlusFace,
              ),
            ),
          ),
          const SizedBox(height: 6),
          if (unlocked && !claimed)
            GameGlossyButton(
              label: 'KLAIM +${spec.rewardCoins}',
              icon: Icons.monetization_on_rounded,
              fontSize: 11.2,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
              borderRadius: 12,
              onPressed: onClaim,
            )
          else if (unlocked && claimed)
            GameGlossyButton.purple(
              label: 'Sertifikat',
              icon: Icons.workspace_premium_rounded,
              fontSize: 11.2,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
              borderRadius: 12,
              onPressed: onCertificate,
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                '${spec.current.clamp(0, spec.target)}/${spec.target} • +${spec.rewardCoins} 🪙',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
