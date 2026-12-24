import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/initial_data.dart';
import '../models/mission.dart';
import '../models/user_profile.dart';
import '../widgets/game_ui.dart';
import '../widgets/illustrated_character.dart';

/// Profile + Character Collection/Unlock Screen (combines profile info,
/// bouncing hero stage, and coin-powered character unlocks in one fun game tab).
class ProfileTab extends StatelessWidget {
  final UserProfile profile;
  final List<Mission> missions;
  final Future<void> Function(CharacterOption option) onBuyCharacter;
  final Future<void> Function(int characterId) onEquipCharacter;
  final VoidCallback onEditProfile;
  final VoidCallback onSwitchCareer;
  final Future<void> Function() onResetProgress;
  final VoidCallback onLogout;

  const ProfileTab({
    super.key,
    required this.profile,
    required this.missions,
    required this.onBuyCharacter,
    required this.onEquipCharacter,
    required this.onEditProfile,
    required this.onSwitchCareer,
    required this.onResetProgress,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final completedCount = missions
        .where((m) => m.status == MissionStatus.completed)
        .length;
    final totalStars = missions.fold<int>(0, (s, m) => s + m.stars);
    final levelInfo = InitialData.getLevelInfo(completedCount);
    final ownedCount = profile.unlockedCharacterIds.length;
    final totalHeroes = InitialData.characterOptions.length;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF7C3AED),
              Color(0xFF9F7AEA),
              Color(0xFFF3E8FF),
              Color(0xFFFAF5FF),
            ],
            stops: [0.0, 0.28, 0.52, 1.0],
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
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 118),
                  children: [
                    // Cute Hero Showcase Stage
                    GameChunkyCard(
                      color: const Color(0xFF1A2546),
                      borderColor: GamePalette.goldBright,
                      lipColor: GamePalette.navyOutline,
                      borderWidth: 3,
                      radius: 26,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      GamePalette.tealTop,
                                      GamePalette.tealFace,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 1.6,
                                  ),
                                ),
                                child: Text(
                                  'LV.${levelInfo.level} • ${profile.profession.badgeLabel}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: onEditProfile,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white12,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: Colors.white38,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.edit_rounded,
                                        color: Colors.white,
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Ubah',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11.5,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          // Glowing Pedestal behind active character
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 118,
                                height: 118,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      GamePalette.goldBright.withValues(
                                        alpha: 0.45,
                                      ),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                              IllustratedCharacter(
                                characterId: profile.characterId,
                                level: levelInfo.level,
                                size: 104,
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          GameStrokeText(
                            profile.name,
                            fontSize: 22,
                            fillColor: Colors.white,
                            strokeColor: GamePalette.navyOutline,
                          ),
                          Text(
                            '${profile.profession.title} • ${levelInfo.title}',
                            style: GoogleFonts.poppins(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFFFFF59D),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: _StatTile(
                                  label: 'MISI',
                                  value: '$completedCount/${missions.length}',
                                  icon: Icons.flag_rounded,
                                  iconColor: GamePalette.tealTop,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StatTile(
                                  label: 'BINTANG',
                                  value: '$totalStars',
                                  icon: Icons.star_rounded,
                                  iconColor: GamePalette.goldBright,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _StatTile(
                                  label: 'HERO',
                                  value: '$ownedCount/$totalHeroes',
                                  icon: Icons.groups_rounded,
                                  iconColor: const Color(0xFFFF9EC7),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GameGlossyButton.purple(
                      label: 'Mampir / Ganti Karier Lain',
                      icon: Icons.swap_horiz_rounded,
                      fontSize: 13.5,
                      onPressed: onSwitchCareer,
                    ),
                    const SizedBox(height: 12),

                    // Character Collection & Unlock Grid
                    const Center(
                      child: GameStrokeText(
                        'KOLEKSI KARAKTER',
                        fontSize: 19,
                        fillColor: GamePalette.goldBright,
                        strokeColor: GamePalette.navyDeep,
                        strokeWidth: 3.5,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Pakai koin hasil misi & reward untuk membuka semua hero!',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF4C1D95),
                      ),
                    ),
                    const SizedBox(height: 12),

                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.78,
                          ),
                      itemCount: InitialData.characterOptions.length,
                      itemBuilder: (context, index) {
                        final option = InitialData.characterOptions[index];
                        final isUnlocked = profile.isCharacterUnlocked(
                          option.id,
                        );
                        final isEquipped = profile.characterId == option.id;
                        final canAfford = profile.coins >= option.price;

                        return GameChunkyCard(
                          color: isEquipped
                              ? const Color(0xFFF0FDF4)
                              : Colors.white,
                          borderColor: isEquipped
                              ? GamePalette.greenFace
                              : isUnlocked
                              ? GamePalette.eventPurpleTop
                              : const Color(0xFFCBD5E1),
                          lipColor: isEquipped
                              ? GamePalette.greenLip
                              : isUnlocked
                              ? GamePalette.eventPurpleBot
                              : const Color(0xFF94A3B8),
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            children: [
                              Align(
                                alignment: Alignment.topRight,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isEquipped
                                        ? const Color(0xFFDCFCE7)
                                        : isUnlocked
                                        ? const Color(0xFFEDE9FE)
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    isEquipped
                                        ? 'AKTIF'
                                        : isUnlocked
                                        ? 'PUNYA'
                                        : 'TERKUNCI',
                                    style: GoogleFonts.poppins(
                                      fontSize: 8.8,
                                      fontWeight: FontWeight.w700,
                                      color: isEquipped
                                          ? GamePalette.greenLip
                                          : isUnlocked
                                          ? GamePalette.eventPurpleBot
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Center(
                                  child: Opacity(
                                    opacity: isUnlocked ? 1.0 : 0.6,
                                    child: IllustratedCharacter(
                                      characterId: option.id,
                                      size: 76,
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                option.name,
                                style: GoogleFonts.poppins(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: GamePalette.navyDeep,
                                ),
                              ),
                              Text(
                                option.trait,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              if (isEquipped)
                                GameGlossyButton(
                                  label: 'DIPAKAI ✓',
                                  fontSize: 11.5,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 7,
                                  ),
                                  borderRadius: 12,
                                  onPressed: null,
                                )
                              else if (isUnlocked)
                                GameGlossyButton.purple(
                                  label: 'PAKAI HERO',
                                  fontSize: 11.5,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 7,
                                  ),
                                  borderRadius: 12,
                                  onPressed: () => onEquipCharacter(option.id),
                                )
                              else
                                GameGlossyButton.gold(
                                  label: '${option.price} KOIN',
                                  icon: Icons.lock_open_rounded,
                                  fontSize: 11.5,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 7,
                                  ),
                                  borderRadius: 12,
                                  onPressed: canAfford
                                      ? () => onBuyCharacter(option)
                                      : () => onBuyCharacter(option),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),

                    // Profile Actions
                    Row(
                      children: [
                        Expanded(
                          child: GameGlossyButton.purple(
                            label: 'Reset Demo',
                            icon: Icons.restart_alt_rounded,
                            fontSize: 13,
                            onPressed: onResetProgress,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GameGlossyButton.coral(
                            label: 'Keluar Akun',
                            icon: Icons.logout_rounded,
                            fontSize: 13,
                            onPressed: onLogout,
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
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 19),
          const SizedBox(height: 2),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w700,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}
