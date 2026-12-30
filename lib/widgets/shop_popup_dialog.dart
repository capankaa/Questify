import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/initial_data.dart';
import '../models/user_profile.dart';
import 'game_ui.dart';
import 'illustrated_character.dart';

/// Polished gold-trimmed "TOKO HERO" popup dialog with striped scalloped awning,
/// live hero preview spotlight, and 3-column hero collection grid.
class ShopPopupDialog extends StatefulWidget {
  final UserProfile profile;
  final Future<void> Function(CharacterOption option) onBuyCharacter;
  final Future<void> Function(int characterId) onEquipCharacter;

  const ShopPopupDialog({
    super.key,
    required this.profile,
    required this.onBuyCharacter,
    required this.onEquipCharacter,
  });

  @override
  State<ShopPopupDialog> createState() => _ShopPopupDialogState();
}

class _ShopPopupDialogState extends State<ShopPopupDialog> {
  late int _previewHeroId;

  @override
  void initState() {
    super.initState();
    _previewHeroId = widget.profile.characterId;
  }

  CharacterOption get _previewOption {
    return InitialData.characterOptions.firstWhere(
      (c) => c.id == _previewHeroId,
      orElse: () => InitialData.characterOptions.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final ownedCount = profile.unlockedCharacterIds.length;
    final totalCount = InitialData.characterOptions.length;
    final preview = _previewOption;
    final previewOwned = profile.isCharacterUnlocked(preview.id);
    final previewEquipped = profile.characterId == preview.id;
    final previewCanAfford = profile.coins >= preview.price;

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        // Main full-height bottom sheet frame matching Leaderboard popup style
        Container(
          margin: const EdgeInsets.only(top: 26),
          decoration: const BoxDecoration(
            color: Color(0xFFFFF8E7),
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            border: Border(
              top: BorderSide(color: Color(0xFF6941E2), width: 4.5),
              left: BorderSide(color: Color(0xFF6941E2), width: 4.5),
              right: BorderSide(color: Color(0xFF6941E2), width: 4.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Color(0x66000000),
                offset: Offset(0, -6),
                blurRadius: 24,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            child: Column(
              children: [
                // Gold-trimmed blue & cream striped scalloped awning
                const _ShopAwning(height: 62),

                // Scrollable contents
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      0,
                      14,
                      0,
                      MediaQuery.paddingOf(context).bottom + 24,
                    ),
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Live Hero Preview Spotlight Stage
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: _LiveHeroPreviewStage(
                            option: preview,
                            isOwned: previewOwned,
                            isEquipped: previewEquipped,
                            canAfford: previewCanAfford,
                            onAction: () async {
                              if (previewEquipped) return;
                              if (previewOwned) {
                                await widget.onEquipCharacter(preview.id);
                              } else {
                                await widget.onBuyCharacter(preview);
                              }
                            },
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Ribbon: Koleksi Hero (X/9)
                        _RibbonBanner(
                          label: 'Koleksi Hero ($ownedCount/$totalCount)',
                          gradientColors: const [
                            Color(0xFFFFED59),
                            Color(0xFFFFC019),
                          ],
                          textColor: const Color(0xFF6B3600),
                        ),
                        const SizedBox(height: 12),

                        // 3-column Hero Grid (tap selects & previews instantly!)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 9,
                                  childAspectRatio: 0.68,
                                ),
                            itemCount: InitialData.characterOptions.length,
                            itemBuilder: (context, index) {
                              final option =
                                  InitialData.characterOptions[index];
                              final isOwned = profile.isCharacterUnlocked(
                                option.id,
                              );
                              final isEquipped =
                                  profile.characterId == option.id;
                              final isSelected = _previewHeroId == option.id;
                              return _ShopHeroTile(
                                option: option,
                                isOwned: isOwned,
                                isEquipped: isEquipped,
                                isSelected: isSelected,
                                canAfford: profile.coins >= option.price,
                                onTap: () =>
                                    setState(() => _previewHeroId = option.id),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Gold glossy 3D "TOKO HERO" signboard overlapping top of awning
        Positioned(
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFED59), Color(0xFFFFC019)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFFFF8D6), width: 2.8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xFF995900),
                  offset: Offset(0, 4.5),
                  blurRadius: 0,
                ),
                BoxShadow(
                  color: Color(0x44000000),
                  offset: Offset(0, 8),
                  blurRadius: 12,
                ),
              ],
            ),
            child: const GameStrokeText(
              'TOKO HERO',
              fontSize: 22,
              fillColor: Color(0xFFFFFBEB),
              strokeColor: Color(0xFF78350F),
              strokeWidth: 4.5,
              letterSpacing: 1.0,
            ),
          ),
        ),

        // Glossy chunky red close button at top-right corner
        Positioned(
          top: 10,
          right: 10,
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFFF7A9A), Color(0xFFE11D48)],
                ),
                border: Border.all(color: Colors.white, width: 2.6),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF881337),
                    offset: Offset(0, 3.5),
                    blurRadius: 0,
                  ),
                ],
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ShopAwning extends StatelessWidget {
  final double height;

  const _ShopAwning({required this.height});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _AwningPainter()),
    );
  }
}

class _AwningPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const stripeCount = 8;
    final sw = size.width / stripeCount;
    final bodyH = size.height - 15;

    for (var i = 0; i < stripeCount; i++) {
      final isBlue = i.isEven;
      final fillPaint = Paint()
        ..color = isBlue ? const Color(0xFF366BE5) : const Color(0xFFFFF8E7);
      final goldBorder = Paint()
        ..color = const Color(0xFFD99018)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6;
      final lipPaint = Paint()..color = const Color(0xFFB4690E);
      final x = i * sw;

      final shadowRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(x, 0, sw + 0.5, bodyH + 15),
        bottomLeft: Radius.circular(sw * 0.5),
        bottomRight: Radius.circular(sw * 0.5),
      );
      canvas.drawRRect(shadowRect, lipPaint);

      final stripeRect = RRect.fromRectAndCorners(
        Rect.fromLTWH(x, 0, sw + 0.5, bodyH + 10),
        bottomLeft: Radius.circular(sw * 0.5),
        bottomRight: Radius.circular(sw * 0.5),
      );
      canvas.drawRRect(stripeRect, fillPaint);
      canvas.drawRRect(stripeRect, goldBorder);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RibbonBanner extends StatelessWidget {
  final String label;
  final List<Color> gradientColors;
  final Color textColor;

  const _RibbonBanner({
    required this.label,
    required this.gradientColors,
    this.textColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SizedBox(
        height: 34,
        child: CustomPaint(
          painter: _RibbonPainter(colors: gradientColors),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 28, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1.0,
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  final List<Color> colors;

  _RibbonPainter({required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - 12, size.height / 2)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.2), 4, false);
    final paint = Paint()
      ..shader = LinearGradient(
        colors: colors,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RibbonPainter oldDelegate) =>
      oldDelegate.colors != colors;
}

class _LiveHeroPreviewStage extends StatelessWidget {
  final CharacterOption option;
  final bool isOwned;
  final bool isEquipped;
  final bool canAfford;
  final VoidCallback onAction;

  const _LiveHeroPreviewStage({
    required this.option,
    required this.isOwned,
    required this.isEquipped,
    required this.canAfford,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final btnLabel = isEquipped
        ? 'SEDANG DIPAKAI ✓'
        : isOwned
        ? 'PAKAI HERO'
        : 'BELI • ${option.price} KOIN';

    final btnColors = isEquipped
        ? const [Color(0xFF04D6D3), Color(0xFF04B8B5)]
        : isOwned
        ? const [Color(0xFF6941E2), Color(0xFF366BE5)]
        : canAfford
        ? const [Color(0xFFFFEE58), Color(0xFFF5B700)]
        : const [Color(0xFF94A3B8), Color(0xFF64748B)];

    final btnLip = isEquipped
        ? const Color(0xFF027876)
        : isOwned
        ? const Color(0xFF3B1FA6)
        : canAfford
        ? const Color(0xFFB4690E)
        : const Color(0xFF475569);

    final btnTextColor = (!isEquipped && !isOwned && canAfford)
        ? const Color(0xFF4B2500)
        : Colors.white;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF281D5E), Color(0xFF3C2B8B)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF5B700), width: 2.8),
        boxShadow: const [
          BoxShadow(
            color: Color(0xFFB4690E),
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFFEE58), width: 2.4),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: IllustratedCharacter(
                key: ValueKey<int>(option.id),
                characterId: option.id,
                size: 76,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  option.name,
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  option.trait,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: onAction,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: btnColors),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 1.6),
                      boxShadow: [
                        BoxShadow(
                          color: btnLip,
                          offset: const Offset(0, 3),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      btnLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: btnTextColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopHeroTile extends StatelessWidget {
  final CharacterOption option;
  final bool isOwned;
  final bool isEquipped;
  final bool isSelected;
  final bool canAfford;
  final VoidCallback onTap;

  const _ShopHeroTile({
    required this.option,
    required this.isOwned,
    required this.isEquipped,
    required this.isSelected,
    required this.canAfford,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pillColors = isEquipped
        ? const [Color(0xFF04D6D3), Color(0xFF04B8B5)]
        : isOwned
        ? const [Color(0xFF6941E2), Color(0xFF366BE5)]
        : canAfford
        ? const [Color(0xFFFFEE58), Color(0xFFF5B700)]
        : const [Color(0xFFCBD5E1), Color(0xFF94A3B8)];

    final pillLip = isEquipped
        ? const Color(0xFF027876)
        : isOwned
        ? const Color(0xFF3B1FA6)
        : canAfford
        ? const Color(0xFFB4690E)
        : const Color(0xFF64748B);

    final pillText = isEquipped
        ? 'DIPAKAI ✓'
        : isOwned
        ? 'PAKAI'
        : '${option.price} KOIN';

    final textColor = (!isEquipped && !isOwned && canAfford)
        ? const Color(0xFF4B2500)
        : Colors.white;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedScale(
        scale: isSelected ? 1.04 : 1.0,
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeOutBack,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(6, 7, 6, 7),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFF1F2), Color(0xFFFFE4E6)],
                      )
                    : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFFF43F5E)
                      : isEquipped
                      ? const Color(0xFF04D6D3)
                      : const Color(0xFFE5D2A8),
                  width: isSelected ? 3.0 : 1.8,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? const Color(0xFFBE123C)
                        : const Color(0xFFD9C398),
                    offset: const Offset(0, 3),
                    blurRadius: 0,
                  ),
                  if (isSelected)
                    BoxShadow(
                      color: const Color(0xFFF43F5E).withValues(alpha: 0.35),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    children: [
                      Text(
                        option.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: isSelected
                              ? const Color(0xFF881337)
                              : const Color(0xFF4B2500),
                        ),
                      ),
                      Text(
                        option.trait,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: 8.3,
                          color: isSelected
                              ? const Color(0xFF9F1239)
                              : const Color(0xFF78512A),
                        ),
                      ),
                    ],
                  ),
                  Opacity(
                    opacity: isOwned ? 1.0 : 0.78,
                    child: IllustratedCharacter(
                      characterId: option.id,
                      size: 52,
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: pillColors),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: pillLip,
                          offset: const Offset(0, 2.5),
                          blurRadius: 0,
                        ),
                      ],
                    ),
                    child: Text(
                      pillText,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 8.8,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Corner ribbon badge on selected/equipped hero matching reference
            if (isSelected || isEquipped)
              Positioned(
                top: -5,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isEquipped
                          ? const [Color(0xFF04D6D3), Color(0xFF04B8B5)]
                          : const [Color(0xFFFB7185), Color(0xFFE11D48)],
                    ),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: Colors.white, width: 1.5),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x44000000),
                        offset: Offset(0, 2),
                        blurRadius: 3,
                      ),
                    ],
                  ),
                  child: Text(
                    isEquipped ? 'AKTIF' : 'PILIH',
                    style: GoogleFonts.poppins(
                      fontSize: 7.5,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
