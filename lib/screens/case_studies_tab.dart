import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/arena_themes.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';
import '../widgets/profession_illustration.dart';
import '../widgets/tactile_card.dart';
import 'mission_detail_sheet.dart';

class CaseStudiesTab extends StatelessWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final Future<void> Function(Mission mission, MissionSubmissionResult result)
  onCompleteMission;

  const CaseStudiesTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.onCompleteMission,
  });

  Future<void> _openSubmissionSheet(
    BuildContext context,
    Mission mission,
  ) async {
    final result = await showModalBottomSheet<MissionSubmissionResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MissionDetailSheet(mission: mission),
    );

    if (result != null && !mission.isCaseStudySubmitted) {
      await onCompleteMission(mission, result);
    }
  }

  Future<void> _copyLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link pengumpulan disalin ke clipboard!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final caseStudies = missions.where((m) => m.partOrder == 1).toList();
    final submittedCount = caseStudies
        .where((m) => m.isCaseStudySubmitted)
        .length;
    final progress = caseStudies.isEmpty
        ? 0.0
        : submittedCount / caseStudies.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Studi Kasus & Pengumpulan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 104),
        children: [
          // Claymorphic Hero Progress Banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.clayCard(
              color: AppColors.indigo,
              borderColor: const Color(0xFF4338CA),
              lipColor: const Color(0xFF312E81),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    ProfessionIllustration(
                      profession: profile.profession,
                      size: 52,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PROYEK ${profile.profession.title.toUpperCase()}',
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.spaceGrotesk(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFFEF08A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '$submittedCount/${caseStudies.length} Karya Terkumpul',
                            style: AppTheme.displayHeading(
                              fontSize: 19,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            'Kumpulkan link karyamu agar masuk ke Portofolio!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.85),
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
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFFDE047),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Visual Illustrated Case Study Cards
          ...caseStudies.map((mission) {
            final arena = ArenaThemes.forProfession(
              profile.profession,
              mission.arenaIndex,
            );
            final isLocked = mission.status == MissionStatus.locked;
            final isSubmitted = mission.isCaseStudySubmitted;
            final canSubmit = !isLocked && !isSubmitted;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TactileCard(
                padding: EdgeInsets.zero,
                color: isLocked ? const Color(0xFFF8FAFC) : AppColors.card,
                borderColor: canSubmit
                    ? arena.accentColor
                    : isSubmitted
                    ? AppColors.gold
                    : AppColors.borderSubtle,
                lipColor: canSubmit
                    ? arena.hillDarkColor
                    : isSubmitted
                    ? const Color(0xFFD97706)
                    : const Color(0xFFCBD5E1),
                onTap: canSubmit
                    ? () => _openSubmissionSheet(context, mission)
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Illustrated Arena Header Strip
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(18),
                      ),
                      child: SizedBox(
                        height: 84,
                        width: double.infinity,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColorFiltered(
                              colorFilter: isLocked
                                  ? const ColorFilter.mode(
                                      Color(0xFF64748B),
                                      BlendMode.saturation,
                                    )
                                  : const ColorFilter.mode(
                                      Colors.transparent,
                                      BlendMode.multiply,
                                    ),
                              child: Image.asset(
                                arena.imageAsset,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    Container(color: arena.groundColor),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.black.withValues(alpha: 0.25),
                                    Colors.black.withValues(alpha: 0.65),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 9,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSubmitted
                                              ? AppColors.gold
                                              : canSubmit
                                              ? arena.accentColor
                                              : const Color(0xFF475569),
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                          border: Border.all(
                                            color: Colors.white.withValues(
                                              alpha: 0.7,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              isSubmitted
                                                  ? Icons.verified_rounded
                                                  : canSubmit
                                                  ? Icons.bolt_rounded
                                                  : Icons.lock_rounded,
                                              size: 12,
                                              color: Colors.white,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              isSubmitted
                                                  ? 'TERKUMPUL'
                                                  : canSubmit
                                                  ? 'SIAP DIKERJAKAN'
                                                  : 'TERKUNCI',
                                              style: AppTheme.spaceGrotesk(
                                                fontSize: 9.5,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Flexible(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 3,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.black.withValues(
                                              alpha: 0.45,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                          child: Text(
                                            '${mission.estimatedDuration} • +${mission.xpReward} XP',
                                            overflow: TextOverflow.ellipsis,
                                            style: AppTheme.spaceGrotesk(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFFFDE047),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        arena.icon,
                                        size: 14,
                                        color: const Color(0xFFFDE047),
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          '${arena.name} • Proyek #${mission.groupOrder}',
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTheme.spaceGrotesk(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Clean, Scannable Body (no text wall!)
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mission.title,
                            style: AppTheme.displayHeading(
                              fontSize: 17,
                              color: isLocked
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            mission.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              height: 1.4,
                              color: isLocked
                                  ? AppColors.textMuted
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Visual Requirement Pill + Action
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.borderSubtle,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.checklist_rounded,
                                      size: 14,
                                      color: isLocked
                                          ? AppColors.textMuted
                                          : arena.accentColor,
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      '${mission.requirements.length} Syarat',
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (isLocked)
                                Expanded(
                                  child: Text(
                                    'Buka Arena ${mission.groupOrder} di tab Misi',
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (isSubmitted && mission.submissionUrl != null) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.greenSoft,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.greenText.withValues(
                                    alpha: 0.35,
                                  ),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.link_rounded,
                                    size: 16,
                                    color: AppColors.greenText,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      mission.submissionUrl!,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.greenText,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _copyLink(
                                      context,
                                      mission.submissionUrl!,
                                    ),
                                    icon: const Icon(
                                      Icons.copy_rounded,
                                      size: 16,
                                      color: AppColors.greenText,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ],
                              ),
                            ),
                          ] else if (canSubmit) ...[
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () =>
                                    _openSubmissionSheet(context, mission),
                                icon: const Icon(
                                  Icons.upload_file_rounded,
                                  size: 18,
                                ),
                                label: const Text(
                                  'Kerjakan & Kumpulkan Link',
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: arena.accentColor,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
