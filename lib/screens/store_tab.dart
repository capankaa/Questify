import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/initial_data.dart';
import '../models/user_profile.dart';
import '../theme/app_colors.dart';
import '../widgets/illustrated_character.dart';

class StoreTab extends StatelessWidget {
  final UserProfile profile;
  final Future<void> Function(CharacterOption option) onBuyCharacter;
  final Future<void> Function(int characterId) onEquipCharacter;

  const StoreTab({
    super.key,
    required this.profile,
    required this.onBuyCharacter,
    required this.onEquipCharacter,
  });

  @override
  Widget build(BuildContext context) {
    final ownedCount = profile.unlockedCharacterIds.length;
    final totalCount = InitialData.characterOptions.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
          children: [
            // Game-style Store Header Banner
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
              child: Row(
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
                      size: 56,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Toko Karakter',
                          style: GoogleFonts.poppins(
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
                          'Koleksi: $ownedCount/$totalCount hero terbuka',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white.withValues(alpha: 0.92),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2F1B7A),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: const Color(0xFFFFF59D),
                              width: 1.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.monetization_on_rounded,
                                size: 17,
                                color: Color(0xFFFDE047),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${profile.coins} Koin',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFFFFF59D),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: AppColors.goldSoft,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.lightbulb_rounded,
                    size: 18,
                    color: Color(0xFFB45309),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Selesaikan misi di peta untuk dapat koin & buka semua hero Questify!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF92400E),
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
                mainAxisSpacing: 14,
                crossAxisSpacing: 12,
                childAspectRatio: 0.78,
              ),
              itemCount: InitialData.characterOptions.length,
              itemBuilder: (context, index) {
                final option = InitialData.characterOptions[index];
                final isUnlocked = profile.isCharacterUnlocked(option.id);
                final isEquipped = profile.characterId == option.id;
                final canAfford = profile.coins >= option.price;

                return _StoreHeroCard(
                  option: option,
                  isUnlocked: isUnlocked,
                  isEquipped: isEquipped,
                  canAfford: canAfford,
                  onBuy: () => onBuyCharacter(option),
                  onEquip: () => onEquipCharacter(option.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreHeroCard extends StatelessWidget {
  final CharacterOption option;
  final bool isUnlocked;
  final bool isEquipped;
  final bool canAfford;
  final VoidCallback onBuy;
  final VoidCallback onEquip;

  const _StoreHeroCard({
    required this.option,
    required this.isUnlocked,
    required this.isEquipped,
    required this.canAfford,
    required this.onBuy,
    required this.onEquip,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = isEquipped
        ? const Color(0xFF16A34A)
        : (isUnlocked ? AppColors.violet : AppColors.border);
    final lipColor = isEquipped
        ? const Color(0xFF15803D)
        : (isUnlocked ? const Color(0xFF4C2BBF) : const Color(0xFFC5D5F5));

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      decoration: AppTheme.clayCard(
        color: AppColors.card,
        borderColor: borderColor,
        lipColor: lipColor,
        radius: 20,
        borderWidth: isEquipped ? 2.5 : 1.6,
      ),
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
              decoration: BoxDecoration(
                color: isEquipped
                    ? AppColors.greenSoft
                    : (isUnlocked
                          ? AppColors.indigoSoft
                          : const Color(0xFFF1F5F9)),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                isEquipped
                    ? 'DIPAKAI'
                    : (isUnlocked ? 'DIMILIKI' : 'TERKUNCI'),
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: isEquipped
                      ? AppColors.greenText
                      : (isUnlocked
                            ? AppColors.violet
                            : AppColors.textSecondary),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: isUnlocked ? 1.0 : 0.72,
                    child: IllustratedCharacter(
                      characterId: option.id,
                      size: 86,
                    ),
                  ),
                  if (!isUnlocked)
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F1B7A),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.8),
                        ),
                        child: const Icon(
                          Icons.lock_rounded,
                          size: 13,
                          color: Color(0xFFFDE047),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Text(
            option.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            option.trait,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: MouseRegion(
              cursor: isEquipped
                  ? SystemMouseCursors.basic
                  : SystemMouseCursors.click,
              child: GestureDetector(
                onTap: isEquipped
                    ? null
                    : (isUnlocked ? onEquip : onBuy),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: isEquipped
                          ? const [Color(0xFFDCFCE7), Color(0xFFBBF7D0)]
                          : (isUnlocked
                                ? const [AppColors.violet, AppColors.blue]
                                : (canAfford
                                      ? const [
                                          Color(0xFFFFF566),
                                          Color(0xFFF59E0B),
                                        ]
                                      : const [
                                          Color(0xFFE2E8F0),
                                          Color(0xFFCBD5E1),
                                        ])),
                    ),
                    boxShadow: isEquipped
                        ? null
                        : [
                            BoxShadow(
                              color: isUnlocked
                                  ? const Color(0xFF3A1E9B)
                                  : (canAfford
                                        ? const Color(0xFF9F1239)
                                        : const Color(0xFF94A3B8)),
                              offset: const Offset(0, 3),
                              blurRadius: 0,
                            ),
                          ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (!isUnlocked) ...[
                        Icon(
                          Icons.monetization_on_rounded,
                          size: 15,
                          color: canAfford
                              ? const Color(0xFF881337)
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        isEquipped
                            ? 'Aktif'
                            : (isUnlocked ? 'Pakai' : '${option.price}'),
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isEquipped
                              ? AppColors.greenText
                              : (isUnlocked
                                    ? Colors.white
                                    : (canAfford
                                          ? const Color(0xFF881337)
                                          : AppColors.textSecondary)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
