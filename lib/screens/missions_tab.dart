import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';
import '../widgets/illustrated_character.dart';
import '../widgets/skill_map_path.dart';
import 'mission_arena_screen.dart';

class MissionsTab extends StatelessWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final Future<void> Function(Mission mission) onCompleteLearningMission;
  final Future<void> Function() onResetProgress;
  final VoidCallback onEditProfile;
  final VoidCallback onOpenStore;

  const MissionsTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.onCompleteLearningMission,
    required this.onResetProgress,
    required this.onEditProfile,
    required this.onOpenStore,
  });

  Future<void> _openMissionDetail(
    BuildContext context,
    Mission mission,
    int currentLevel,
  ) async {
    final completedQuiz = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => MissionArenaScreen(
          profession: profile.profession,
          mission: mission,
          characterId: profile.characterId,
          currentLevel: currentLevel,
        ),
      ),
    );

    if (completedQuiz == true && mission.status == MissionStatus.active) {
      await onCompleteLearningMission(mission);
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Reset Progres Misi?',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
        content: const Text(
          'Semua misi pada profesi ini akan dikembalikan ke status awal (Lv. 1) untuk keperluan demo.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.indigo),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await onResetProgress();
    }
  }

  @override
  Widget build(BuildContext context) {
    final completedCount = missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final levelInfo = InitialData.getLevelInfo(completedCount);
    final progress = missions.isEmpty ? 0.0 : completedCount / missions.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
          children: [
            // Game-style Top HUD Bar: Avatar • Progress • Coins (+) • Reset
            Row(
              children: [
                MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: GestureDetector(
                    onTap: onEditProfile,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6941E2), Color(0xFF366BE5)],
                        ),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0xFF3A1E9B),
                            offset: Offset(0, 3),
                            blurRadius: 0,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: IllustratedCharacter(
                              characterId: profile.characterId,
                              level: levelInfo.level,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            profile.profession.badgeLabel,
                            style: AppTheme.spaceGrotesk(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _HudPill(
                        icon: Icons.star_rounded,
                        iconColor: const Color(0xFFF59E0B),
                        label: '$completedCount/${missions.length}',
                      ),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: onOpenStore,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(7, 4, 4, 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4C2BBF),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: Colors.white, width: 2),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0xFF2D1678),
                                  offset: Offset(0, 3),
                                  blurRadius: 0,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.monetization_on_rounded,
                                  size: 16,
                                  color: Color(0xFFFDE047),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${profile.coins}',
                                  style: AppTheme.spaceGrotesk(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF22C55E),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.add_rounded,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _confirmReset(context),
                  tooltip: 'Reset Progress (Demo)',
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(
                    minWidth: 34,
                    minHeight: 34,
                  ),
                  icon: const Icon(
                    Icons.restart_alt_rounded,
                    size: 20,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Vibrant Green Duolingo-style 3D Unit Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF22C55E),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFF16A34A), width: 1.5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF15803D),
                    offset: Offset(0, 5),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'JALUR ${profile.profession.title.toUpperCase()}',
                              overflow: TextOverflow.ellipsis,
                              style: AppTheme.spaceGrotesk(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Halo, ${profile.name}!',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'LV. ${levelInfo.level} • ${levelInfo.title}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.92),
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: onEditProfile,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.edit_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Ubah',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.28),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFFFDE047),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Full-Illustrated Adventure Map (unique model per profession)
            SkillMapPath(
              profession: profile.profession,
              missions: missions,
              currentLevel: levelInfo.level,
              characterId: profile.characterId,
              onTapMission: (mission) =>
                  _openMissionDetail(context, mission, levelInfo.level),
            ),
          ],
        ),
      ),
    );
  }
}

class _HudPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const _HudPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.spaceGrotesk(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
