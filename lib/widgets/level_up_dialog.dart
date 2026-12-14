import 'package:flutter/material.dart';

import '../data/initial_data.dart';
import '../theme/app_colors.dart';
import 'illustrated_character.dart';

class LevelUpDialog extends StatelessWidget {
  final int newLevel;
  final int characterId;
  final int xpEarned;
  final int completedCount;

  const LevelUpDialog({
    super.key,
    required this.newLevel,
    this.characterId = 0,
    required this.xpEarned,
    required this.completedCount,
  });

  @override
  Widget build(BuildContext context) {
    final levelInfo = InitialData.getLevelInfo(completedCount);

    return Dialog(
      backgroundColor: AppColors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
              ),
              child: Text(
                'LEVEL UP! +$xpEarned XP',
                style: AppTheme.spaceGrotesk(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFB45309),
                ),
              ),
            ),
            const SizedBox(height: 18),
            IllustratedCharacter(
              characterId: characterId,
              level: newLevel,
              size: 112,
            ),
            const SizedBox(height: 16),
            Text(
              'LV. ${levelInfo.level} • ${levelInfo.title}',
              textAlign: TextAlign.center,
              style: AppTheme.spaceGrotesk(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.indigo,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              completedCount >= 15
                  ? 'Selamat! Semua 15 tahap misi & 5 arena telah selesai. Kamu siap melamar kerja!'
                  : 'Misi berhasil diselesaikan! Tahap berikutnya di peta telah terbuka.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.indigo,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Lanjutkan Perjalanan',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
