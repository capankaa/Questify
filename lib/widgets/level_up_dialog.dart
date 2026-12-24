import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/initial_data.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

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
      backgroundColor: Colors.transparent,
      child: GameChunkyCard(
        color: const Color(0xFFFFFDF7),
        borderColor: GamePalette.goldBright,
        lipColor: GamePalette.goldLip,
        borderWidth: 3.2,
        radius: 28,
        padding: const EdgeInsets.all(22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [GamePalette.goldBright, GamePalette.goldFace],
                ),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: GamePalette.goldLip,
                    offset: Offset(0, 3),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: Text(
                'HEBAT! +$xpEarned KOIN 🪙',
                style: GoogleFonts.poppins(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF6B3100),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        GamePalette.goldBright.withValues(alpha: 0.48),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                IllustratedCharacter(
                  characterId: characterId,
                  level: newLevel,
                  size: 102,
                ),
              ],
            ),
            const SizedBox(height: 12),
            GameStrokeText(
              'LV.${levelInfo.level} • ${levelInfo.title.toUpperCase()}',
              fontSize: 18,
              fillColor: GamePalette.tealTop,
              strokeColor: GamePalette.navyDeep,
              strokeWidth: 3.2,
            ),
            const SizedBox(height: 6),
            Text(
              completedCount >= 45
                  ? 'Selamat! Seluruh 45 misi di 5 level tema adventure telah selesai!'
                  : 'Misi berhasil diselesaikan! Misi berikutnya di peta telah terbuka.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13.2,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF475569),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            GameGlossyButton(
              label: 'LANJUT PETUALANGAN!',
              icon: Icons.play_arrow_rounded,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
