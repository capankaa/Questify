import 'package:flutter/material.dart';

import '../models/mission.dart';
import '../theme/app_colors.dart';

class MissionNodeCard extends StatelessWidget {
  final Mission mission;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  const MissionNodeCard({
    super.key,
    required this.mission,
    required this.isFirst,
    required this.isLast,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isLocked = mission.status == MissionStatus.locked;
    final isActive = mission.status == MissionStatus.active;
    final isCompleted = mission.status == MissionStatus.completed;

    final borderColor = isActive
        ? AppColors.indigo
        : isCompleted
        ? AppColors.gold.withValues(alpha: 0.6)
        : AppColors.border;

    final cardBg = isLocked ? const Color(0xFFF1F5F9) : AppColors.card;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline connector + node indicator
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Expanded(
                  child: isFirst
                      ? const SizedBox.shrink()
                      : CustomPaint(
                          size: const Size(2, double.infinity),
                          painter: _DashedLinePainter(
                            color: isLocked
                                ? AppColors.border
                                : AppColors.indigo.withValues(alpha: 0.45),
                          ),
                        ),
                ),
                _buildNodeCircle(isActive, isCompleted),
                Expanded(
                  child: isLast
                      ? const SizedBox.shrink()
                      : CustomPaint(
                          size: const Size(2, double.infinity),
                          painter: _DashedLinePainter(
                            color: isCompleted
                                ? AppColors.indigo.withValues(alpha: 0.45)
                                : AppColors.border,
                          ),
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          // Mission Card
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Material(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: isLocked ? null : onTap,
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: borderColor,
                        width: isActive ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isActive
                                    ? AppColors.indigoSoft
                                    : isCompleted
                                    ? AppColors.goldSoft
                                    : AppColors.border.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'MISI ${mission.order}',
                                style: AppTheme.spaceGrotesk(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? AppColors.indigo
                                      : isCompleted
                                      ? const Color(0xFFB45309)
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.schedule_rounded,
                              size: 14,
                              color: isLocked
                                  ? AppColors.textMuted
                                  : AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                mission.estimatedDuration,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: isLocked
                                      ? AppColors.textMuted
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '+${mission.xpReward} XP',
                              style: AppTheme.spaceGrotesk(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: isCompleted
                                    ? const Color(0xFFD97706)
                                    : isActive
                                    ? AppColors.indigo
                                    : AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          mission.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: isLocked
                                ? AppColors.textMuted
                                : AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              isCompleted
                                  ? Icons.verified_rounded
                                  : isActive
                                  ? Icons.play_circle_fill_rounded
                                  : Icons.lock_outline_rounded,
                              size: 16,
                              color: isCompleted
                                  ? AppColors.gold
                                  : isActive
                                  ? AppColors.indigo
                                  : AppColors.textMuted,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                isCompleted
                                    ? 'Selesai • Ketuk untuk lihat detail'
                                    : isActive
                                    ? 'Aktif • Ketuk untuk kerjakan misi'
                                    : 'Terkunci • Selesaikan misi sebelumnya',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted
                                      ? const Color(0xFFB45309)
                                      : isActive
                                      ? AppColors.indigo
                                      : AppColors.textMuted,
                                ),
                              ),
                            ),
                            if (!isLocked)
                              Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: isActive
                                    ? AppColors.indigo
                                    : AppColors.textSecondary,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNodeCircle(bool isActive, bool isCompleted) {
    if (isCompleted) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.gold,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.goldSoft, width: 3),
        ),
        child: const Icon(Icons.check_rounded, size: 16, color: Colors.white),
      );
    }

    if (isActive) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: AppColors.indigoSoft,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.indigo, width: 2.5),
        ),
        child: Center(
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: AppColors.indigo,
              shape: BoxShape.circle,
            ),
          ),
        ),
      );
    }

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: const Icon(
        Icons.lock_rounded,
        size: 14,
        color: AppColors.textMuted,
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    const dashHeight = 5.0;
    const dashSpace = 4.0;
    double startY = 0;
    final x = size.width / 2;

    while (startY < size.height) {
      final endY = (startY + dashHeight).clamp(0.0, size.height);
      canvas.drawLine(Offset(x, startY), Offset(x, endY), paint);
      startY += dashHeight + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
